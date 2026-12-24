import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mahalli/src/design/controls.dart';
import 'package:mahalli/src/design/rows.dart';
import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_rules/mahalli_rules.dart';

import 'support/currency.dart';
import 'support/device.dart';

/// What the page of the rate, its form and its line on the home do (spec S-002). How they look is in `currency_screens`.
void main() {
  setUpAll(loadFonts);

  testScreen('AC-1: the first rates of both kinds, in one save', Screen.desktop, (app) async {
    await app.startWithShop();
    await app.signIn();
    expect(find.text(strings.noRateYet), findsOneWidget);
    await app.tapText(strings.exchangeRate);
    await app.tapText(strings.newRate);
    await app.type('rate-market', '157.50');
    await app.type('rate-official', '134.50');
    await app.tapText(strings.saveRate);
    expect(find.text(strings.rateDoubtful), findsOneWidget);
    expect(
      find.text(
        '${strings.rateFirstOfKind(strings.marketRate, rate(15750), count(15750))}\n'
        '${strings.rateFirstOfKind(strings.officialRate, rate(13450), count(13450))}',
      ),
      findsOneWidget,
    );
    await app.tapText(strings.saveRate);

    expect(find.text(strings.rateSaved), findsOneWidget);
    expect(app.largeNumber, 15750);
    expect(find.text(strings.rateInUseMark), findsOneWidget);
    expect(find.text(strings.perDollar(oneDollar)), findsOneWidget);
    expect(find.text(strings.basePriceBecomes(hundredDollars, syp(1575000))), findsOneWidget);
    for (final (kind, value) in [(strings.marketRate, 15750), (strings.officialRate, 13450)]) {
      final row = find.ancestor(of: find.text(rate(value)), matching: find.byType(ListRow));
      for (final cell in [kind, writer.date(const BusinessDate(2026, 12, 23)), '\u206610:42\u2069', 'أحمد']) {
        expect(
          find.descendant(of: row, matching: find.text(cell)),
          findsOneWidget,
          reason: '$kind: $cell',
        );
      }
    }
  });

  testScreen('AC-3: a rate near the latest is saved at once, one that is far asks', Screen.phone, (app) async {
    final owner = await app.startYesterday(market: 15750);
    await app.signIn();
    await app.tapText(strings.exchangeRate);
    for (final (typed, asks) in [('173.25', null), ('141.75', null), ('173.26', 10), ('141.74', -10), ('15750', 9900)]) {
      if ((await app.history()).first.rate.ofOneDollar.minor != 15750) await app.inShop((shop) => shop.recordRates(owner, market: 15750));
      final before = (await app.history()).length;
      await app.tapText(strings.newRate);
      await app.type('rate-market', typed);
      await app.tapText(strings.saveRate);
      if (asks == null) {
        expect(find.text(strings.rateDoubtful), findsNothing, reason: typed);
        expect(find.text(strings.rateSaved), findsOneWidget, reason: typed);
        expect(await app.history(), hasLength(before + 1));
        await app.forgetMessages();
        continue;
      }
      final entered = switch (readRate(typed, RateKind.market)) {
        RateRead(:final rate) => writer.rate(rate),
        RateRefused() => throw StateError(typed),
      };
      final sentence = (asks > 0 ? strings.rateHigher : strings.rateLower)(
        strings.marketRate,
        rate(15750),
        entered,
        writer.percent(asks.abs()),
      );
      expect(find.text(typed == '15750' ? '$sentence\n${strings.ratePerhapsOld(rate(15750))}' : sentence), findsOneWidget, reason: typed);
      await app.tapText(strings.editRate);
      expect(find.text(typed), findsOneWidget, reason: 'the form is as it was');
      expect(await app.history(), hasLength(before), reason: typed);
      await app.tap(find.byTooltip(strings.back));
      await app.tapText(strings.leaveUnsaved);
    }

    // Another device records one while the form is open.
    await app.inShop((shop) => shop.recordRates(owner, market: 15750));
    await app.tapText(strings.newRate);
    await app.type('rate-market', '157.50');
    await app.inShop((shop) => shop.recordRates(owner, market: 12000));
    expect(find.text(strings.rateFieldHelp(rate(12000))), findsOneWidget);
    expect(find.text('157.50'), findsOneWidget);
    await app.tapText(strings.saveRate);
    expect(find.text(strings.rateHigher(strings.marketRate, rate(12000), rate(15750), writer.percent(31))), findsOneWidget);
    // Another one arrives while the question stands: the answer was given to something else, so it asks again.
    await app.inShop((shop) => shop.recordRates(owner, market: 10000));
    await app.tapText(strings.saveRate);
    expect(find.text(strings.rateHigher(strings.marketRate, rate(10000), rate(15750), writer.percent(58))), findsOneWidget);
    await app.tapText(strings.saveRate);
    expect(app.largeNumber, 15750);
  });

  testScreen('AC-4: what is no rate is refused below its field', Screen.desktop, (app) async {
    await app.startYesterday(market: 15750);
    await app.signIn();
    await app.tapText(strings.exchangeRate);
    await app.tapText(strings.newRate);
    AppButton save() => app.tester.widget(find.widgetWithText(AppButton, strings.saveRate));
    expect(save().onPressed, isNull);
    expect(find.text(strings.rateMissing), findsOneWidget);
    final example = writer.amountDigits(const Money(15750, Currency.syp), decimals: true);
    for (final (typed, message) in [
      ('0', strings.rateZero),
      ('1,000,000.01', strings.rateTooLarge),
      ('157.5555', strings.rateTooManyDecimals(example)),
      ('157.555', strings.amountAmbiguous(example)),
      ('1.500', strings.amountAmbiguous(example)),
      ('1,5', strings.amountAmbiguous(example)),
      ('أبجد', strings.amountNotANumber(example)),
    ]) {
      await app.type('rate-market', typed);
      await app.tapText(strings.saveRate);
      expect(find.text(message), findsOneWidget, reason: typed);
      expect(await app.history(), hasLength(1), reason: typed);
    }
    // One that is right does not save the other that is not.
    await app.type('rate-official', '134.50');
    await app.tapText(strings.saveRate);
    expect(await app.history(), hasLength(1));
    await app.type('rate-official', '');
    await app.type('rate-market', '١٥٧٫٥٠');
    expect(find.text(strings.inOldPounds(count(15750))), findsOneWidget);
    await app.tapText(strings.saveRate);
    expect((await app.history()).first.rate.ofOneDollar.minor, 15750);
    expect(await app.history(), hasLength(2));
  });

  for (final screen in [Screen.phone, Screen.desktop]) {
    testScreen('AC-5: whoever may see the rates finds the way in, and nobody else', screen, (app) async {
      const names = {Role.branchManager: 'منى', Role.seller: 'سامر', Role.technician: 'ليث', Role.accountant: 'هدى'};
      await app.startYesterday(
        market: 15750,
        fill: (shop, owner) async {
          for (final MapEntry(key: role, value: name) in names.entries) {
            await shop.addStaff(owner, name, role: role);
          }
          await shop.addStaff(owner, 'رنا', switches: {Permission.changeExchangeRate: true});
        },
      );
      final isPhone = screen == Screen.phone;
      for (final (name, way, records) in [
        ('أحمد', 'home', true),
        ('منى', 'home', true),
        ('هدى', 'more', false),
        ('رنا', 'more', true),
        ('سامر', null, false),
        ('ليث', null, false),
      ]) {
        await app.signInAs(name, name == 'أحمد' ? ownerPin : staffPin);
        expect(find.text(strings.rateNotToday), records ? findsOneWidget : findsNothing, reason: name);
        final onHome = way == 'home' || way == 'more' && !isPhone;
        expect(find.text(strings.exchangeRate), onHome ? findsOneWidget : findsNothing, reason: name);
        if (isPhone) await app.openPlace(strings.more);
        if (isPhone) {
          expect(find.text(strings.otherJobs), way == 'more' ? findsOneWidget : findsNothing, reason: name);
          if (way == 'home') await app.openPlace(strings.placeHome);
        }
        if (way != null) {
          await app.tapText(strings.exchangeRate);
          expect(app.largeNumber, 15750, reason: name);
          expect(find.byType(AppButton), records ? findsNWidgets(2) : findsNothing, reason: name);
          await app.tester.sendKeyEvent(LogicalKeyboardKey.f3);
          await app.settle();
          expect(find.text(strings.saveRate), records ? findsOneWidget : findsNothing, reason: name);
          while (find.byTooltip(strings.back).evaluate().isNotEmpty) {
            await app.tap(find.byTooltip(strings.back));
          }
        }
        // The settings of the currency are the owner's.
        if (name == 'أحمد' || name == 'منى') {
          await app.openPlace(strings.placeSettings);
          expect(find.text(strings.currency), name == 'أحمد' ? findsOneWidget : findsNothing, reason: name);
        }
        await app.signOut();
      }
    });

    testScreen('AC-5: a permission that is taken away closes the form, its question too', screen, (app) async {
      late Employee seller;
      final owner = await app.startYesterday(
        market: 15750,
        fill: (shop, owner) async => seller = await shop.addStaff(owner, 'سامر', switches: {Permission.changeExchangeRate: true}),
      );
      await app.signInAs('سامر');
      if (screen == Screen.phone) await app.openPlace(strings.more);
      await app.tapText(strings.exchangeRate);
      await app.tapText(strings.newRate);
      await app.type('rate-market', '300');
      await app.tapText(strings.saveRate);
      expect(find.text(strings.rateDoubtful), findsOneWidget);
      await app.behind((people) => people.change(by: owner, employee: seller.id, switches: {Permission.changeExchangeRate: false}));
      expect(find.text(strings.rateDoubtful), findsNothing);
      expect(find.text(strings.noPermissionTitle), findsOneWidget);
      expect(find.text(strings.needsPermissionBody), findsOneWidget);
      expect(find.text(strings.saveRate), findsNothing);
      await app.tapText(strings.toHome);
      expect(find.text(strings.nothingWaits), findsOneWidget);
      expect(await app.history(), hasLength(1));
    });
  }

  for (final (name, pin, records) in [('أحمد', ownerPin, true), ('سامر', staffPin, false)]) {
    testScreen('AC-6: midnight a moment after signing in brings the line, to $name: $records', Screen.phone, (app) async {
      // 23:59:50 in Damascus.
      app.now = DateTime.utc(2026, 12, 23, 20, 59, 50);
      await app.startWithShop(
        fill: (shop, owner) async {
          await shop.recordRates(owner, market: 15750);
          await shop.addStaff(owner, 'سامر');
        },
      );
      await app.signInAs(name, pin);
      expect(find.text(strings.nothingWaits), findsOneWidget);
      app.now = app.now.add(const Duration(seconds: 15));
      await app.tester.pump(const Duration(seconds: 25));
      await app.settle();
      expect(find.text(strings.rateNotToday), records ? findsOneWidget : findsNothing);
      expect(
        find.text(strings.lastRate(syp(15750, decimals: true), writer.date(const BusinessDate(2026, 12, 23)))),
        records ? findsOneWidget : findsNothing,
      );
    });
  }

  testScreen('AC-6: one press answers the line once, and the other rate does not answer it', Screen.phone, (app) async {
    final owner = await app.startYesterday(market: 15750);
    await app.signIn();
    expect(find.text(strings.rateNotToday), findsOneWidget);

    // The other rate does not answer it.
    await app.inShop((shop) => shop.recordRates(owner, official: 13450));
    expect(find.text(strings.rateNotToday), findsOneWidget);

    final before = (await app.history()).length;
    await app.tester.tap(find.text(strings.rateUnchanged));
    await app.tester.tap(find.text(strings.rateUnchanged));
    await app.settle();
    expect(find.text(strings.rateUnchangedSaved), findsOneWidget);
    expect(find.text(strings.rateNotToday), findsNothing);
    final after = await app.history();
    expect(after, hasLength(before + 1));
    expect((after.first.rate.kind, after.first.rate.ofOneDollar.minor), (RateKind.market, 15750));
  });

  testScreen('AC-6: a press that comes after a rate for today records nothing', Screen.desktop, (app) async {
    final owner = await app.startYesterday(market: 15750);
    await app.signIn();
    // It is in the database, and the screen has not been drawn again yet.
    await app.tester.runAsync(() => app.shop.recordRates(owner, market: 15800));
    await app.tester.tap(find.text(strings.rateUnchanged));
    await app.settle();
    expect(find.text(strings.rateNotToday), findsNothing);
    expect(find.text(strings.rateUnchangedSaved), findsNothing);
    final rates = await app.history();
    expect([for (final recorded in rates) recorded.rate.ofOneDollar.minor], [15800, 15750]);
  });

  testScreen('AC-6: with the other rate only, the line names the one that is missing', Screen.desktop, (app) async {
    await app.startYesterday(official: 13450);
    await app.signIn();
    expect(find.text(strings.rateOfKindMissing(strings.marketRate)), findsOneWidget);
    expect(find.text(strings.rateIsFor), findsOneWidget);
    expect(find.text(strings.rateUnchanged), findsNothing);
    // The rest of the line opens the page.
    await app.tapText(strings.rateOfKindMissing(strings.marketRate));
    expect(find.text(strings.rateInUseMissing(strings.marketRate)), findsOneWidget);
    expect(app.largeNumber, isNull);
  });

  testScreen('AC-8: nothing is recorded with a wrong clock, and nothing typed is lost', Screen.phone, (app) async {
    await app.startYesterday(market: 15750);
    final right = app.now;
    app.now = right.subtract(const Duration(days: 40));
    await app.open();
    await app.signIn();
    final audited = await app.auditEntries();
    await app.tapText(strings.rateUnchanged);
    expect(find.text(strings.rateNotSavedTitle), findsOneWidget);
    expect(find.text(strings.setClock), findsOneWidget);
    expect(find.text(strings.rateNotToday), findsOneWidget);
    await app.tapText(strings.exchangeRate);
    await app.tapText(strings.rateUnchanged);
    expect(find.text(strings.rateNotSavedTitle), findsOneWidget);
    expect(find.text(strings.rateUnchanged), findsOneWidget);
    await app.tapText(strings.newRate);
    await app.type('rate-market', '158');
    await app.tapText(strings.saveRate);
    expect(find.text(strings.rateNotSavedTitle), findsOneWidget);
    expect(find.text('158'), findsOneWidget);
    expect(find.text(strings.saveRate), findsNothing);
    expect(await app.history(), hasLength(1));
    expect(await app.auditEntries(), audited);
    // The phone has the right time again, so what was typed is saved without the page of the clock.
    app.now = right;
    await app.tapText(strings.setClock);
    expect(find.text(strings.rateSaved), findsOneWidget);
    expect(app.largeNumber, 15800);
  });

  testScreen('AC-8: what was not saved is no longer said once a rate is recorded another way', Screen.desktop, (app) async {
    final owner = await app.startYesterday(market: 15750);
    await app.signIn();
    await app.fill();
    await app.tapText(strings.rateUnchanged);
    expect(find.text(strings.rateNotSavedTitle), findsOneWidget);
    await app.makeRoom();
    await app.tapText(strings.exchangeRate);
    await app.tapText(strings.newRate);
    await app.type('rate-market', '158');
    await app.tapText(strings.saveRate);
    expect(find.text(strings.rateSaved), findsOneWidget);
    await app.tap(find.byTooltip(strings.back));
    expect(find.text(strings.rateNotToday), findsNothing);
    expect(find.text(strings.rateNotSavedTitle), findsNothing);

    // The same on the page of the rate, when the next day's rate comes from another device.
    app.now = app.now.add(const Duration(days: 1));
    await app.tapText(strings.exchangeRate);
    await app.fill();
    await app.tapText(strings.rateUnchanged);
    expect(find.text(strings.rateNotSavedTitle), findsOneWidget);
    await app.makeRoom();
    await app.inShop((shop) => shop.recordRates(owner, market: 15900));
    expect(app.largeNumber, 15900);
    expect(find.text(strings.rateNotSavedTitle), findsNothing);
  });

  testScreen('AC-8: on a full disk every way says that the rate was not saved', Screen.desktop, (app) async {
    await app.startYesterday(market: 15750);
    await app.signIn();
    await app.fill();
    final failure = strings.notSaved(strings.thisComputer);
    await app.tapText(strings.rateUnchanged);
    expect(find.text(strings.rateNotSavedTitle), findsOneWidget);
    expect(find.text(failure), findsOneWidget);
    expect(find.text(strings.rateNotToday), findsOneWidget);
    await app.tapText(strings.exchangeRate);
    await app.tapText(strings.rateUnchanged);
    expect(find.text(failure), findsOneWidget);
    await app.tapText(strings.newRate);
    await app.type('rate-market', '158');
    await app.tapText(strings.saveRate);
    expect(find.text(failure), findsOneWidget);
    expect(find.text('158'), findsOneWidget);
    expect(await app.history(), hasLength(1));
  });
}
