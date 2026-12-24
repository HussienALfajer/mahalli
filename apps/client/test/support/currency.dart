import 'package:flutter_test/flutter_test.dart';
import 'package:mahalli/src/design/tokens.g.dart';
import 'package:mahalli/src/design/values.dart';
import 'package:mahalli/src/design/writing.dart';
import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_rules/mahalli_rules.dart';

import 'device.dart';

/// What the tests of the exchange rate and of the currency (spec S-002) share.
final writer = writerFrom(strings);

String rate(int piastres) => writer.amountDigits(Money(piastres, Currency.syp), decimals: true);
String syp(int piastres, {bool? decimals}) => writer.amount(Money(piastres, Currency.syp), decimals: decimals);
final hundredDollars = writer.amount(const Money(10000, Currency.usd));
final oneDollar = writer.amount(const Money(100, Currency.usd));

extension CurrencyForTests on TestApp {
  Future<List<RecordedRate>> history() => inShop((shop) => shop.currency.watchHistory().first);
  Future<int> auditEntries() =>
      inShop((shop) async => (await shop.database.customSelect('SELECT count(*) AS n FROM audit_log').getSingle()).read<int>('n'));

  /// The one number the page is about.
  int? get largeNumber => tester.widgetList<Amount>(find.byType(Amount)).where((amount) => amount.isTotal).singleOrNull?.money.minor;

  Future<void> signOut() async {
    if (screen.density == Density.desk) return tap(find.byTooltip(strings.signOut));
    await openPlace(strings.more);
    await tapText(strings.signOut);
  }

  /// Opens a shop that began yesterday, with the rates of that day.
  Future<Employee> startYesterday({int? market, int? official, Future<void> Function(Shop shop, Employee owner)? fill}) async {
    late Employee owner;
    final today = now;
    now = today.subtract(const Duration(days: 1));
    await startWithShop(
      fill: (shop, by) async {
        owner = by;
        if (market != null || official != null) await shop.recordRates(owner, market: market, official: official);
        await fill?.call(shop, owner);
        now = today;
      },
    );
    return owner;
  }
}
