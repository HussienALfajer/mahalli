import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mahalli/src/design/rows.dart';
import 'package:mahalli/src/design/values.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:material_ui/material_ui.dart';

import 'support/currency.dart';
import 'support/device.dart';

/// What the settings of the currency and the form in old pounds do, the keyboard, and a long history (spec S-002).
void main() {
  setUpAll(loadFonts);

  testScreen('AC-11, AC-12: the rate in use is changed after a question', Screen.desktop, (app) async {
    final owner = await app.startYesterday(market: 15750);
    Future<void> openRateInUse() async {
      await app.openSettings(strings.currency);
      await app.tapText(strings.rateInUse);
    }

    await app.signIn();
    await openRateInUse();
    expect(find.text(strings.recordRateFirst), findsOneWidget);
    await app.tapText(strings.officialRate);
    expect(find.text(strings.putInUse), findsNothing);

    await app.inShop((shop) => shop.recordRates(owner, official: 13450));
    for (final answer in [strings.back, strings.putInUse]) {
      await app.tapText(strings.officialRate);
      expect(find.text(strings.putInUseQuestion(strings.officialRate)), findsOneWidget);
      expect(find.text(strings.putInUseBody(hundredDollars, syp(1345000), syp(1575000))), findsOneWidget);
      await app.tapText(answer);
      final isInUse = answer == strings.putInUse;
      await app.openPlace(strings.placeHome);
      await app.tapText(strings.exchangeRate);
      expect(app.largeNumber, isInUse ? 13450 : 15750);
      await openRateInUse();
    }
  });

  testScreen('a rate in use that is older than today brings the line back', Screen.desktop, (app) async {
    final owner = await app.startYesterday(market: 15750, official: 13450);
    await app.inShop((shop) => shop.recordRates(owner, market: 15800));
    await app.signIn();
    expect(find.text(strings.nothingWaits), findsOneWidget);
    expect(find.text(strings.rateNotToday), findsNothing);
    await app.openSettings(strings.currency);
    await app.tapText(strings.rateInUse);
    await app.tapText(strings.officialRate);
    await app.tapText(strings.putInUse);
    await app.openPlace(strings.placeHome);
    expect(find.text(strings.rateNotToday), findsOneWidget);
    expect(find.textContaining(syp(13450, decimals: true)), findsOneWidget);
  });

  testScreen('AC-11: a rate that arrives while the question stands makes it ask again, with the new price', Screen.desktop, (app) async {
    final owner = await app.startYesterday(market: 15750, official: 13450);
    await app.signIn();
    await app.openSettings(strings.currency);
    await app.tapText(strings.rateInUse);
    await app.tapText(strings.officialRate);
    await app.inShop((shop) => shop.recordRates(owner, official: 14000));
    await app.tapText(strings.putInUse);
    expect(find.text(strings.putInUseBody(hundredDollars, syp(1400000), syp(1575000))), findsOneWidget);
    expect((await app.inShop((shop) => shop.currency.watch().first)).inUse, RateKind.market);
    await app.tapText(strings.putInUse);
    expect((await app.inShop((shop) => shop.currency.watch().first)).inUse, RateKind.official);
  });

  for (final (name, pin, records) in [('أحمد', ownerPin, true), ('سامر', staffPin, false)]) {
    testScreen('rates that cannot be read take nothing else away from the home of $name', Screen.phone, (app) async {
      await app.startYesterday(
        market: 15750,
        fill: (shop, owner) async {
          await shop.addStaff(owner, 'سامر');
          final mona = await shop.addStaff(owner, 'منى', role: Role.branchManager);
          final layth = await shop.addStaff(owner, 'ليث', role: Role.technician);
          await shop.people.change(by: owner, employee: layth.id, switches: {Permission.refund: true});
          await shop.people.change(by: mona, employee: layth.id, switches: {Permission.refund: false});
          await shop.forgetOrder(layth);
        },
      );
      await app.signInAs(name, pin);
      await app.tester.runAsync(() async {
        final database = app.shop.database;
        await database.customStatement('ALTER TABLE exchange_rates RENAME TO out_of_reach');
        database.markTablesUpdated({database.exchangeRates});
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await app.settle();
      expect(find.text(strings.homeFailedTitle), records ? findsOneWidget : findsNothing);
      expect(find.text(strings.staffDifferences), records ? findsOneWidget : findsNothing);
      expect(find.text(strings.nothingWaits), records ? findsNothing : findsOneWidget);
    });
  }

  testScreen('AC-14: the example follows every choice, and the choice is there after a restart', Screen.phone, (app) async {
    await app.startWithShop();
    await app.signIn();
    Future<void> openRounding() async {
      await app.openSettings(strings.currency);
      await app.tapText(strings.cashRounding);
    }

    Finder example(int paid, int difference) =>
        find.text(strings.roundingExample(syp(2106564), syp(paid), writer.amount(Money(difference, Currency.syp), signed: true)));
    await openRounding();
    for (final (step, nearest, up, down) in [
      (10, (2107000, 436), (2107000, 436), (2106000, -564)),
      (25, (2107500, 936), (2107500, 936), (2105000, -1564)),
      (50, (2105000, -1564), (2110000, 3436), (2105000, -1564)),
      (100, (2110000, 3436), (2110000, 3436), (2100000, -6564)),
    ]) {
      await app.tapText(count(step));
      for (final (direction, (paid, difference)) in [(strings.roundNearest, nearest), (strings.roundUp, up), (strings.roundDown, down)]) {
        await app.tapText(direction);
        expect(example(paid, difference), findsOneWidget, reason: '$direction $step');
      }
    }
    await app.tapText(strings.roundOff);
    expect(find.text(strings.roundingExampleOff(syp(2106564))), findsOneWidget);
    expect(find.text(count(100)), findsNothing);
    await app.open();
    await app.signIn();
    await openRounding();
    expect(find.text(strings.roundingExampleOff(syp(2106564))), findsOneWidget);
    await app.tapText(strings.roundUp);
    expect(example(2110000, 3436), findsOneWidget, reason: 'the step is what it was');
  });

  testScreen('AC-15: customers see pounds only until the owner has read the warning', Screen.phone, (app) async {
    await app.startYesterday(market: 15750);
    await app.signIn();
    await app.openSettings(strings.currency);
    expect(find.text(strings.poundsOnly), findsOneWidget);
    await app.tapText(strings.customerSees);
    Future<CustomerSees> now() => app.inShop((shop) async => (await shop.currency.watch().first).customerSees.values.single);
    expect(find.text(syp(1575000)), findsOneWidget);
    await app.tapText(strings.poundsAndUsd);
    expect(find.text(strings.showUsdBody(writer.longDate(const BusinessDate(2026, 12, 16)))), findsOneWidget);
    await app.tapText(strings.back);
    expect(await now(), CustomerSees.poundsOnly);
    await app.tapText(strings.poundsAndUsd);
    await app.tapText(strings.showUsd);
    expect(await now(), CustomerSees.withUsd);
    await app.tapText(strings.poundsOnly);
    expect(find.text(strings.showUsdQuestion), findsNothing);
    expect(await now(), CustomerSees.poundsOnly);
  });

  testScreen('AC-16: old pounds stand below the large number only, and only when the owner wants them', Screen.phone, (app) async {
    final owner = await app.startYesterday(market: 15750, official: 13450);
    await app.signIn();
    await app.inShop((shop) => shop.entries.issue(by: owner, description: 'شاحن', amount: const Money(126000, Currency.syp)));
    final old = find.textContaining(strings.inOldPounds('').trim());
    Future<void> expectOld(Matcher onRate) async {
      await app.openPlace(strings.placeHome);
      expect(old, findsNothing);
      await app.tapText(strings.exchangeRate);
      expect(old, onRate);
      await app.openEntries();
      expect(old, findsNothing);
      await app.openSettings(strings.currency);
      await app.tapText(strings.customerSees);
      expect(old, findsNothing);
      await app.tap(find.byTooltip(strings.back));
    }

    await expectOld(findsNothing);
    await app.tapText(strings.showOldPounds);
    expect(find.text(strings.saved), findsOneWidget);
    await expectOld(findsOneWidget);
    await app.openPlace(strings.placeHome);
    await app.tapText(strings.exchangeRate);
    expect(find.text(strings.inOldPounds(count(15750))), findsOneWidget);
  });

  testScreen('AC-17: an amount from a ledger in old pounds', Screen.desktop, (app) async {
    await app.startWithShop();
    await app.signIn();
    await app.openEntries();
    Future<List<int>> amounts() => app.inShop((shop) async => [for (final entry in await shop.entries.watch().first) entry.amount.minor]);
    bool isOn() => app.tester.widget<SwitchRow>(find.byType(SwitchRow)).value;

    await app.tapText(strings.newEntry);
    expect(isOn(), isFalse);
    await app.type('entryDescription', 'دين قديم');
    await app.type('entryAmount', '2550050');
    await app.tapText(strings.amountIsInOldPounds);
    expect(find.text('2550050'), findsOneWidget, reason: 'what was typed stays, and is read the new way');
    expect(find.text(strings.entryAmountOldPounds), findsOneWidget);
    expect(find.text(strings.willBeSavedAs(syp(2550050))), findsOneWidget);
    await app.type('entryAmount', '255.5');
    await app.tapText(strings.saveEntry);
    expect(find.text(strings.oldPoundsWithDecimals(writer.count(2551000, grouped: false))), findsOneWidget);
    expect(await amounts(), isEmpty);
    await app.type('entryAmount', '2550050');

    // Left and found again, as it was.
    await app.tap(find.byTooltip(strings.back));
    await app.tapText(strings.newEntry);
    expect(isOn(), isTrue);
    expect(find.text(strings.willBeSavedAs(syp(2550050))), findsOneWidget);
    await app.tapText(strings.saveEntry);
    expect(await amounts(), [2550050]);

    await app.tapText(strings.newEntry);
    expect(isOn(), isFalse);
    await app.type('entryDescription', 'دين جديد');
    await app.type('entryAmount', '2550050');
    await app.tapText(strings.saveEntry);
    expect((await amounts())..sort(), [2550050, 255005000]);
  });

  testScreen('AC-21: a rate is recorded with the keyboard alone', Screen.desktop, (app) async {
    await app.startYesterday(market: 15750);
    await app.signIn();
    Future<void> press(LogicalKeyboardKey key) async {
      await app.tester.sendKeyEvent(key);
      await app.settle();
    }

    await app.tabTo(strings.exchangeRate);
    await press(LogicalKeyboardKey.enter);
    await press(LogicalKeyboardKey.f3);
    app.tester.testTextInput.enterText('300');
    await app.settle();
    await press(LogicalKeyboardKey.escape);
    expect(find.text(strings.leaveUnsavedBody), findsOneWidget);
    await press(LogicalKeyboardKey.escape);
    expect(find.text(strings.leaveUnsavedBody), findsNothing);
    expect(find.text('300'), findsOneWidget);
    await app.tabTo(strings.saveRate);
    await press(LogicalKeyboardKey.enter);
    expect(find.text(strings.rateDoubtful), findsOneWidget);
    await app.tabTo(strings.saveRate);
    await press(LogicalKeyboardKey.enter);
    expect(app.largeNumber, 30000);
    await press(LogicalKeyboardKey.escape);
    expect(find.text(strings.waitingToday), findsOneWidget);
  });

  testScreen('AC-21: leaving the form with something typed asks first', Screen.phone, (app) async {
    await app.startYesterday(market: 15750);
    await app.signIn();
    await app.tapText(strings.exchangeRate);
    await app.tapText(strings.newRate);
    await app.type('rate-official', '134');
    await app.tester.binding.handlePopRoute();
    await app.settle();
    expect(find.text(strings.leaveUnsavedBody), findsOneWidget);
    await app.tapText(strings.keepWriting);
    expect(find.text('134'), findsOneWidget);
    await app.type('rate-official', '');
    await app.tester.binding.handlePopRoute();
    await app.settle();
    expect(find.text(strings.newRate), findsOneWidget, reason: 'nothing is typed, so nothing is asked');
    expect(await app.history(), hasLength(1));
  }, platform: TargetPlatform.android);

  for (final screen in [Screen.phone, Screen.desktop, Screen.window]) {
    testScreen('AC-22: 2,000 rates, down to the oldest, none missing and none twice', screen, (app) async {
      await app.startYesterday(market: 10000);
      await app.signIn();
      await app.inShop(
        (shop) => shop.database.customInsert(
          'WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n WHERE i < 1999) '
          'INSERT INTO exchange_rates SELECT randomblob(16), branch, device, operation, made + i, made_at + i * 1000000, kind, currency, '
          'millionths + i * 10000, recorded_by FROM exchange_rates, n',
          updates: {shop.database.exchangeRates},
        ),
      );
      await app.tapText(strings.exchangeRate);
      expect(app.largeNumber, 11999);

      final list = app.tester.state<ScrollableState>(find.ancestor(of: find.byType(ListHead), matching: find.byType(Scrollable)).first);
      final seen = <int>[];
      // Each step shows the next part of the list and overlaps the one before it.
      while (true) {
        final shown = [
          for (final row in app.tester.widgetList(find.byType(ListRow, skipOffstage: false)))
            app.tester
                .widget<Amount>(
                  find.descendant(
                    of: find.byWidget(row, skipOffstage: false),
                    matching: find.byType(Amount, skipOffstage: false),
                    skipOffstage: false,
                  ),
                )
                .money
                .minor,
        ];
        expect(shown, [for (var i = 0; i < shown.length; i += 1) shown.first - i], reason: 'none is missing or stands twice');
        seen.addAll(shown.where((minor) => seen.isEmpty || minor < seen.last));
        if (list.position.pixels >= list.position.maxScrollExtent) break;
        list.position.jumpTo(min(list.position.pixels + list.position.viewportDimension, list.position.maxScrollExtent));
        await app.tester.pump();
      }
      expect(seen, [for (var minor = 11999; minor >= 10000; minor -= 1) minor]);
    });
  }
}
