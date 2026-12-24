import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:mahalli_sync/mahalli_sync.dart';

/// What the frame, the home, the staff screens and those of the currency show, kept up to date while the shop is open.
final class ShopFacts extends ChangeNotifier {
  ShopFacts(this._shop) : _today = _shop.zone.dateOf(_shop.clock.now()) {
    void onFailure() => hasFailed = true;
    _watch(_shop.watchName(), (name) => shopName = name, onFailure);
    _watch(_shop.people.watch(), (people) => _people = people, onFailure);
    _watch(_shop.people.watchDifferences(), (differences) => _differences = differences, onFailure);
    _watch(_shop.watchFeatures(), (features) => this.features = features, onFailure);
    _watch(_shop.watchSignOutAfter(), (minutes) => signOutAfter = minutes, onFailure);
    _watch(_shop.currency.watch(), (currency) {
      this.currency = currency;
      hasCurrencyFailed = false;
    }, () => hasCurrencyFailed = true);
    _dayWatch = Timer.periodic(const Duration(seconds: 20), (_) => _lookAtDay());
  }

  final Shop _shop;
  final _watching = <StreamSubscription<void>>[];
  late final Timer _dayWatch;

  String? shopName;
  ShopFeatures features = ShopFeatures.all;

  /// In minutes; null until the database has answered.
  int? signOutAfter;

  List<Employee>? _people;
  List<StaffDifference>? _differences;

  /// The rates that count and the settings of the currency; null until the database has answered.
  ShopCurrency? currency;

  /// The database did not answer. Nothing is lost by that.
  bool hasFailed = false;
  bool hasCurrencyFailed = false;
  bool get isLoaded => _people != null && _differences != null;

  /// Whether the rate that prices goods was recorded today, or confirmed.
  bool get isRateOfToday => currency?.rateInUse?.isOfToday(_shop.clock.now(), _shop.zone) ?? false;

  /// The day that was drawn last.
  BusinessDate _today;

  /// Midnight passes without anything happening in the shop, and what waits today is then something else.
  void _lookAtDay() {
    final day = _shop.zone.dateOf(_shop.clock.now());
    if (day == _today) return;
    _today = day;
    notifyListeners();
  }

  /// Everybody, the suspended too.
  List<Employee> get people => _people ?? const [];
  Iterable<Employee> get working => people.where((person) => !person.isSuspended);
  Employee? personOf(RecordId id) => people.where((person) => person.id == id).firstOrNull;

  /// The role first, because the permissions follow from it.
  List<StaffDifference> differencesOf(RecordId employee) => [
    for (final difference in _differences ?? const <StaffDifference>[])
      if (difference.employee == employee && isShown(difference.what)) difference,
  ]..sort((a, b) => _order(a.what) - _order(b.what));

  static int _order(StaffField what) => switch (what) {
    RoleField() => -2,
    SuspensionField() => -1,
    PermissionField(:final permission) => permission.index,
  };

  /// What belongs to a group that is switched off is absent.
  bool isShown(StaffField what) => switch (what) {
    PermissionField(:final permission) => shows(permission),
    _ => true,
  };
  bool shows(Permission permission) => permission != Permission.seePasscodes || features.has(FeatureSwitch.repair);

  void _watch<T>(Stream<T> stream, void Function(T value) take, void Function() onFailure) => _watching.add(
    stream.listen(
      (value) {
        take(value);
        notifyListeners();
      },
      onError: (_) {
        onFailure();
        notifyListeners();
      },
    ),
  );

  @override
  void dispose() {
    _dayWatch.cancel();
    for (final subscription in _watching) {
      unawaited(subscription.cancel());
    }
    super.dispose();
  }
}
