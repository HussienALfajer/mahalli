import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:mahalli_sync/mahalli_sync.dart';

/// What the frame, the home and the staff screens show, kept up to date while the shop is open.
final class ShopFacts extends ChangeNotifier {
  ShopFacts(Shop shop) {
    _watch(shop.watchName(), (name) => shopName = name);
    _watch(shop.people.watch(), (people) => _people = people);
    _watch(shop.people.watchDifferences(), (differences) => _differences = differences);
    _watch(shop.watchFeatures(), (features) => this.features = features);
    _watch(shop.watchSignOutAfter(), (minutes) => signOutAfter = minutes);
  }

  final _watching = <StreamSubscription<void>>[];

  String? shopName;
  ShopFeatures features = ShopFeatures.all;

  /// In minutes; null until the database has answered.
  int? signOutAfter;

  List<Employee>? _people;
  List<StaffDifference>? _differences;

  /// The database did not answer. Nothing is lost by that.
  bool hasFailed = false;
  bool get isLoaded => _people != null && _differences != null;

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

  void _watch<T>(Stream<T> stream, void Function(T value) take) => _watching.add(
    stream.listen(
      (value) {
        take(value);
        notifyListeners();
      },
      onError: (_) {
        hasFailed = true;
        notifyListeners();
      },
    ),
  );

  @override
  void dispose() {
    for (final subscription in _watching) {
      unawaited(subscription.cancel());
    }
    super.dispose();
  }
}
