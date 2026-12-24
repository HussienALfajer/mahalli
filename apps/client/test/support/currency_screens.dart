import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mahalli/src/app/facts.dart';
import 'package:mahalli/src/app/scope.dart';
import 'package:mahalli/src/design/tokens.g.dart';
import 'package:mahalli/src/screens/currency_screens.dart';
import 'package:mahalli/src/screens/frame.dart';
import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:material_ui/material_ui.dart';

import 'device.dart';

/// Approved images of the exchange rate and the settings of the currency, in every state of the sections 1 to 8 of spec
/// S-002 (AC-20).
void testCurrencyScreens(Screen screen) {
  setUpAll(loadFonts);
  final isPhone = screen.density == Density.touch;

  Future<void> openRate(TestApp app) => app.tapText(strings.exchangeRate);
  Future<void> openCurrency(TestApp app, [String? row]) async {
    await app.openSettings(strings.currency);
    if (row != null) await app.tapText(row);
  }

  /// Pressing something here scrolls to it first; the picture then begins where the page does.
  Future<void> backToTop(TestApp app) async {
    for (final scrollable in app.tester.stateList<ScrollableState>(find.byType(Scrollable))) {
      scrollable.position.jumpTo(0);
    }
    await app.settle();
  }

  /// Opens a shop with a few days of rates, the last ones of yesterday.
  Future<void> startWithRates(TestApp app, {Future<void> Function(Shop shop, Employee owner)? fill}) async {
    final now = app.now;
    app.now = now.subtract(const Duration(days: 4));
    await app.startWithShop(
      fill: (shop, owner) async {
        final manager = await shop.addStaff(owner, 'منى', role: Role.branchManager);
        await fill?.call(shop, owner);
        app.now = now.subtract(const Duration(days: 3, hours: 1));
        await shop.recordRates(owner, market: 15500, official: 13450);
        app.now = now.subtract(const Duration(days: 2, minutes: 25));
        await shop.recordRates(manager, market: 15680);
        app.now = now.subtract(const Duration(days: 1, minutes: 7));
        await shop.recordRates(owner, market: 15750);
        app.now = now;
      },
    );
  }

  testScreen('the line on the home, and the rate that has not changed', screen, (app) async {
    await startWithRates(app);
    await app.signInAs('أحمد', ownerPin);
    await app.matches('home-rate-old');
    await app.tapText(strings.rateUnchanged);
    await app.matches('home-rate-unchanged');
    await app.forgetMessages();
    await openRate(app);
    await app.matches('rate-today');
  });

  testScreen('only the rate in use is there', screen, (app) async {
    await app.startWithShop(fill: (shop, owner) => shop.recordRates(owner, market: 15750));
    await app.signIn();
    await openRate(app);
    await app.matches('rate-other-missing');
  });

  testScreen('the settings of the currency before the first rate', screen, (app) async {
    await app.startWithShop();
    await app.signIn();
    await openCurrency(app, strings.rateInUse);
    await app.matches('rate-in-use-no-rates');
    await app.tap(find.byTooltip(strings.back));
    await app.tapText(strings.customerSees);
    await app.matches('customer-sees-no-rate');
    await app.tap(find.byTooltip(strings.back));
    await app.tapText(strings.cashRounding);
    await app.tapText(strings.roundUp);
    await app.forgetMessages();
    await app.tap(find.byTooltip(strings.back));
    await app.matches('currency-rounding-up');
    await app.tapText(strings.cashRounding);
    await app.tapText(strings.roundDown);
    await app.forgetMessages();
    await app.tap(find.byTooltip(strings.back));
    await app.matches('currency-rounding-down');
  });

  testScreen('the line on the home while only the other rate is there', screen, (app) async {
    await app.startWithShop(fill: (shop, owner) => shop.recordRates(owner, official: 13450));
    await app.signIn();
    await app.matches('home-rate-of-kind-missing');
    await openRate(app);
    await app.matches('rate-of-kind-missing');
    await openCurrency(app, strings.rateInUse);
    await app.matches('rate-in-use-market-missing');
    await app.tapText(strings.officialRate);
    await app.matches('rate-in-use-first-question');
  });

  testScreen('the page of the rate, the form and its questions', screen, (app) async {
    await startWithRates(app);
    await app.signInAs('أحمد', ownerPin);
    await openRate(app);
    await app.matches('rate');
    await app.tapText(strings.newRate);
    await app.matches('new-rate');
    await app.type('rate-market', '15750');
    await app.matches('new-rate-typed');
    await app.tapText(strings.saveRate);
    await app.matches('new-rate-question-old-pounds');
    await app.tapText(strings.editRate);
    await app.type('rate-market', '141.74');
    await app.type('rate-official', '157.5555');
    await app.tapText(strings.saveRate);
    await app.matches('new-rate-refused');
    await app.type('rate-official', '150');
    await app.tapText(strings.saveRate);
    await app.matches('new-rate-question-both');
    await app.tapText(strings.editRate);
    await app.tap(find.byTooltip(strings.back));
    await app.matches('new-rate-leave');
    await app.tapText(strings.keepWriting);
    await app.type('rate-market', '158');
    await app.type('rate-official', '');
    await app.tapText(strings.saveRate);
    await app.matches('rate-saved');
  });

  testScreen('no rate yet, and the first ones', screen, (app) async {
    await app.startWithShop(
      fill: (shop, owner) async {
        await shop.addStaff(owner, 'هدى', role: Role.accountant);
      },
    );
    await app.signInAs('أحمد', ownerPin);
    await openRate(app);
    await app.matches('rate-none');
    await app.tapText(strings.newRate);
    await app.type('rate-market', '157.50');
    await app.type('rate-official', '134.50');
    await app.matches('new-rate-first');
    await app.tapText(strings.saveRate);
    await app.matches('new-rate-question-first');
    await app.tapText(strings.editRate);
    await app.tap(find.byTooltip(strings.back));
    await app.tapText(strings.leaveUnsaved);
    if (isPhone) {
      await app.openPlace(strings.more);
      await app.tapText(strings.signOut);
    } else {
      await app.tap(find.byTooltip(strings.signOut));
    }
    await app.signInAs('هدى');
    if (isPhone) await app.openPlace(strings.more);
    await openRate(app);
    await app.matches('rate-none-only-looking');
  });

  testScreen('only looking, and a permission that is taken away', screen, (app) async {
    late Employee owner;
    late Employee seller;
    await startWithRates(
      app,
      fill: (shop, by) async {
        owner = by;
        seller = await shop.addStaff(owner, 'سامر', switches: {Permission.changeExchangeRate: true});
        await shop.addStaff(owner, 'هدى', role: Role.accountant);
      },
    );
    await app.signInAs('هدى');
    if (isPhone) await app.openPlace(strings.more);
    await openRate(app);
    await app.matches('rate-only-looking');
    if (isPhone) {
      await app.openPlace(strings.more);
      await app.tapText(strings.signOut);
    } else {
      await app.tap(find.byTooltip(strings.signOut));
    }
    await app.signInAs('سامر');
    if (isPhone) {
      await app.openPlace(strings.more);
      await app.matches('more-with-rate');
    }
    await openRate(app);
    await app.tapText(strings.newRate);
    await app.type('rate-market', '158');
    await app.behind((people) => people.change(by: owner, employee: seller.id, switches: {Permission.changeExchangeRate: false}));
    await app.matches('rate-no-permission');
  });

  testScreen('a wrong clock', screen, (app) async {
    await startWithRates(app);
    app.now = app.now.subtract(const Duration(days: 40));
    await app.open();
    await app.signInAs('أحمد', ownerPin);
    await app.tapText(strings.rateUnchanged);
    await app.matches('home-rate-clock');
    await openRate(app);
    await app.tapText(strings.rateUnchanged);
    await backToTop(app);
    await app.matches('rate-clock');
    await app.tapText(strings.newRate);
    await app.type('rate-market', '158');
    await app.tapText(strings.saveRate);
    await app.matches('new-rate-clock');
  });

  testScreen('nothing can be saved', screen, (app) async {
    await startWithRates(app);
    await app.signInAs('أحمد', ownerPin);
    await app.fill();
    await app.tapText(strings.rateUnchanged);
    await app.matches('home-rate-failed');
    await openRate(app);
    await app.tapText(strings.rateUnchanged);
    await backToTop(app);
    await app.matches('rate-failed');
    await app.tapText(strings.newRate);
    await app.type('rate-market', '158');
    await app.tapText(strings.saveRate);
    await app.matches('new-rate-failed');
    await app.tap(find.byTooltip(strings.back));
    await app.tapText(strings.leaveUnsaved);
    await openCurrency(app);
    await app.tapText(strings.showOldPounds);
    await app.matches('currency-failed');
    await app.tapText(strings.cashRounding);
    await app.tapText(strings.roundUp);
    await app.matches('cash-rounding-failed');
  });

  testScreen('the settings of the currency', screen, (app) async {
    await startWithRates(app);
    await app.signInAs('أحمد', ownerPin);
    await openCurrency(app);
    await app.matches('currency');
    await app.tapText(strings.rateInUse);
    await app.matches('rate-in-use');
    await app.tapText(strings.officialRate);
    await app.matches('rate-in-use-question');
    await app.tapText(strings.putInUse);
    await app.matches('rate-in-use-official');
    await app.forgetMessages();
    await app.tap(find.byTooltip(strings.back));
    await app.tapText(strings.customerSees);
    await app.matches('customer-sees');
    await app.tapText(strings.poundsAndUsd);
    await app.matches('customer-sees-question');
    await app.tapText(strings.showUsd);
    await app.matches('customer-sees-usd');
    await app.forgetMessages();
    await app.tap(find.byTooltip(strings.back));
    await app.tapText(strings.cashRounding);
    await app.matches('cash-rounding');
    await app.tapText(strings.roundDown);
    await app.tapText(count(25));
    await app.matches('cash-rounding-down-25');
    await app.tapText(strings.roundOff);
    await app.matches('cash-rounding-off');
    await app.forgetMessages();
    await app.tap(find.byTooltip(strings.back));
    await app.tapText(strings.showOldPounds);
    await app.matches('currency-changed');
    await app.forgetMessages();
    await app.openPlace(strings.placeHome);
    await openRate(app);
    await app.matches('rate-official-with-old-pounds');
  });

  testScreen('an amount in old pounds', screen, (app) async {
    await app.startWithShop();
    await app.signIn();
    await app.openEntries();
    await app.tapText(strings.newEntry);
    await app.tapText(strings.amountIsInOldPounds);
    await app.matches('entry-form-old-pounds');
    await app.type('entryDescription', 'دين قديم من الدفتر');
    await app.type('entryAmount', '2550050');
    await app.matches('entry-form-old-pounds-typed');
    await app.type('entryAmount', '255.5');
    await app.tapText(strings.saveEntry);
    await app.matches('entry-form-old-pounds-refused');
  });

  testScreen('data that is slow, and data that does not come', screen, (app) async {
    await startWithRates(app);
    await app.signInAs('أحمد', ownerPin);
    final database = app.shop.database;
    final scope = ShopScope.of(app.tester.element(find.byType(Navigator).first));

    // Something else holds the database, so what is asked now waits.
    final release = Completer<void>();
    final again = (await app.tester.runAsync(app.store.open))! as ShopReady;
    await app.tester.runAsync(() async {
      unawaited(again.shop.database.transaction(() => release.future));
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
    final facts = (await app.tester.runAsync(() async => ShopFacts(again.shop)))!;
    final navigator = app.tester.state<NavigatorState>(find.byType(Navigator).first);
    Future<void> show(String image, Widget page) async {
      unawaited(
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => ShopScope(shop: again.shop, session: scope.session, facts: facts, child: page),
          ),
        ),
      );
      await app.settle();
      if (page is Frame) await openRate(app);
      await app.matches(image);
      navigator.pop();
      await app.settle();
    }

    await show('rate-loading', const Frame());
    await show('currency-loading', const CurrencyScreen());
    await show('rate-in-use-loading', const RateInUseScreen());
    await show('customer-sees-loading', const CustomerSeesScreen());
    await show('cash-rounding-loading', const CashRoundingScreen());
    await app.tester.runAsync(() async {
      release.complete();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      facts.dispose();
      await again.shop.close();
    });
    await app.settle();

    await app.tester.runAsync(() async {
      await database.customStatement('ALTER TABLE exchange_rates RENAME TO out_of_reach');
      database.markTablesUpdated({database.exchangeRates});
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await app.settle();
    await openRate(app);
    await app.matches('rate-not-read');
    await openCurrency(app);
    await app.matches('currency-not-read');
    for (final (image, page) in [
      ('rate-in-use-not-read', const RateInUseScreen()),
      ('customer-sees-not-read', const CustomerSeesScreen()),
      ('cash-rounding-not-read', const CashRoundingScreen()),
    ]) {
      unawaited(app.tester.state<NavigatorState>(find.byType(Navigator).last).push(MaterialPageRoute<void>(builder: (_) => page)));
      await app.settle();
      await app.matches(image);
      await app.tap(find.byTooltip(strings.back));
    }
  });

  testScreen('Arabic-Indic digits', screen, (app) async {
    await startWithRates(app);
    await app.signInAs('أحمد', ownerPin);
    await app.matches('home-rate-old-arabic-digits');
    await openRate(app);
    await app.matches('rate-arabic-digits');
    await app.tapText(strings.newRate);
    await app.type('rate-market', '١٥٧٥٠');
    await app.tapText(strings.saveRate);
    await app.matches('new-rate-question-arabic-digits');
    await app.tapText(strings.editRate);
    await app.tap(find.byTooltip(strings.back));
    await app.tapText(strings.leaveUnsaved);
    await openCurrency(app, strings.cashRounding);
    await app.matches('cash-rounding-arabic-digits');
    await app.tap(find.byTooltip(strings.back));
    await app.tapText(strings.customerSees);
    await app.matches('customer-sees-arabic-digits');
  }, digits: DigitSet.arabicIndic);
}
