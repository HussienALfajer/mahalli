import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mahalli/src/design/dialog.dart';
import 'package:mahalli/src/design/places.dart';
import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_rules/mahalli_rules.dart';

import 'support/device.dart';

/// PINs, signing in and out, and changes that arrive from elsewhere (spec S-001). The rules themselves are tested in packages/rules and packages/data.
void main() {
  setUpAll(loadFonts);

  testScreen('AC-9: after a temporary PIN nothing opens before the own one is chosen', Screen.desktop, (app) async {
    late String temporary;
    late Employee owner;
    await app.startWithShop(
      fill: (shop, by) async {
        owner = by;
        temporary = await shop.people.add(by: by, name: 'سامر', role: Role.seller);
      },
    );
    await app.signInAs('سامر', temporary);
    expect(find.text(strings.chooseOwnPin), findsOneWidget);
    await app.tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await app.settle();
    await app.tester.binding.handlePopRoute();
    await app.settle();
    expect(find.text(strings.waitingToday), findsNothing);
    expect(find.byType(SideMenu), findsNothing);
    await app.open();
    expect(find.text(strings.whoIsWorking), findsOneWidget);
    await app.signInAs('سامر', temporary);

    Future<void> choose(String pin, String again) async {
      await app.type('newPin', pin);
      await app.type('newPinAgain', again);
      await app.tapText(strings.savePinAndEnter);
    }

    for (final (pin, again, message) in [
      (temporary, temporary, strings.pinIsTemporary),
      ('1111', '1111', strings.pinTooEasy),
      ('482', '482', strings.pinWrongLength(count(4))),
      ('4826', '4827', strings.pinsDiffer),
    ]) {
      await choose(pin, again);
      expect(find.text(message), findsOneWidget);
      expect(find.text(strings.chooseOwnPin), findsOneWidget);
    }
    final own = temporary == staffPin ? '7305' : staffPin;
    await choose(own, own);
    expect(find.text(strings.waitingToday), findsOneWidget);

    // Another one, given while they work, is asked for the next time.
    final another = await app.behind((people) async => people.giveTemporaryPin(by: owner, employee: (await people.watch().first).last.id));
    expect(find.text(strings.waitingToday), findsOneWidget);
    await app.tap(find.byTooltip(strings.signOut));
    await app.signInAs('سامر', own == another ? '9999' : own);
    expect(find.text(strings.whoIsWorking), findsOneWidget);
    await app.signIn(another);
    expect(find.text(strings.chooseOwnPin), findsOneWidget);
  });

  testScreen('AC-11: the own PIN is changed after the present one, and wrong ones count together', Screen.phone, (app) async {
    await app.startWithShop(
      fill: (shop, owner) async {
        await shop.addStaff(owner, 'سامر');
        await shop.addStaff(owner, 'منى', role: Role.branchManager);
      },
    );
    Future<void> openChange() async {
      await app.openPlace(strings.more);
      await app.tapText(strings.account);
      await app.tapText(strings.changePin);
    }

    Future<void> change(String present, String pin) async {
      await app.type('presentPin', present);
      await app.type('newPin', pin);
      await app.type('newPinAgain', pin);
      await app.tapText(strings.savePin);
    }

    await app.signInAs('سامر');
    await openChange();
    await change(staffPin, '7305');
    expect(find.text(strings.pinChanged), findsOneWidget);
    await app.openPlace(strings.more);
    await app.tapText(strings.signOut);
    await app.forgetMessages();
    await app.signInAs('سامر');
    await app.signIn('0000');
    await app.signIn('7305');
    expect(find.text(strings.waitingToday), findsOneWidget, reason: 'a right one starts the count again');
    // Two wrong ones at work and three at the sign-in are five, and the fifth brings the wait of 30 seconds.
    await openChange();
    await change('0000', '9153');
    await change('0000', '9153');
    expect(find.text(strings.presentPinWrong), findsOneWidget);
    await app.tap(find.byTooltip(strings.back));
    await app.tapText(strings.leaveUnsaved);
    await app.openPlace(strings.more);
    await app.tapText(strings.signOut);
    await app.signInAs('سامر', '0000');
    await app.signIn('0000');
    expect(find.textContaining('0:'), findsNothing);
    await app.signIn('0000');
    expect(find.textContaining('0:'), findsWidgets);
  });

  testScreen('AC-11: the tenth wrong one in the form stops the PIN, and the home of the owner says so', Screen.phone, (app) async {
    await app.startWithShop(
      fill: (shop, owner) async {
        await shop.addStaff(owner, 'بشار', role: Role.branchManager);
        await shop.addStaff(owner, 'سامر');
        await shop.addStaff(owner, 'منى', role: Role.branchManager);
        await shop.recordRates(owner, market: 15750);
      },
    );
    for (final name in ['سامر', 'منى']) {
      await app.signInAs(name);
      await app.openPlace(strings.more);
      await app.tapText(strings.account);
      await app.tapText(strings.changePin);
      for (var i = 1; i <= 10; i += 1) {
        await app.type('presentPin', '0000');
        await app.type('newPin', '7305');
        await app.type('newPinAgain', '7305');
        await app.tapText(strings.savePin);
        if (i == 4) expect(find.text(strings.presentPinWrong), findsOneWidget);
        if (i == 5) expect(find.textContaining('0:'), findsOneWidget, reason: 'the wait is counted down');
        if (i == 10) break;
        // The person keeps touching the screen, so they stay signed in while the waits pass.
        for (var minutes = 0; minutes < 20; minutes += 4) {
          app.uptime += const Duration(minutes: 4);
          app.now = app.now.add(const Duration(minutes: 4));
          await app.type('newPin', '730$minutes'.substring(0, 4));
        }
        await app.tap(find.byTooltip(strings.back));
        await app.tapText(strings.leaveUnsaved);
        await app.tapText(strings.changePin);
      }
      expect(find.text(strings.whoIsWorking), findsOneWidget);
      expect(find.text(strings.pinStopped), findsOneWidget);
      await app.forgetMessages();
    }

    await app.signInAs('بشار');
    expect(find.text(strings.stoppedPins), findsOneWidget);
    expect(find.text('سامر'), findsOneWidget, reason: 'the stopped manager is not theirs to see');
    await app.openPlace(strings.more);
    await app.tapText(strings.signOut);
    await app.signInAs('أحمد', ownerPin);
    expect(find.textContaining('وغيره'), findsOneWidget);
    await app.tapText(strings.stoppedPins);
    expect(find.text(strings.chipPinStopped), findsNWidgets(2));
    double top(String name) => app.tester.getTopLeft(find.text(name)).dy;
    expect(top('سامر'), lessThan(top('أحمد')));
    expect(top('منى'), lessThan(top('أحمد')));
    for (final name in ['سامر', 'منى']) {
      await app.tapText(name);
      await app.tapText(strings.giveTemporaryPin);
      await app.tapText(strings.giveTemporaryPin);
      expect(app.shownPin, hasLength(4));
      await app.tapText(strings.done);
    }
    expect(find.text(strings.chipPinStopped), findsNothing);
    await app.openPlace(strings.placeHome);
    expect(find.text(strings.nothingWaits), findsOneWidget);
  });

  testScreen('AC-12: the time of automatic sign-out is set, holds at once, and after a restart', Screen.phone, (app) async {
    await app.startWithShop();
    await app.signIn();
    await app.openSettings(strings.signOutAfter);
    await app.tapText(strings.oneMinute);
    expect(find.text(strings.saved), findsOneWidget);
    Future<void> wait(Duration time) async {
      app.uptime += time;
      await app.tester.pump(const Duration(seconds: 6));
      await app.settle();
    }

    await wait(const Duration(seconds: 50));
    expect(find.text(strings.whoIsWorking), findsNothing);
    await wait(const Duration(seconds: 15));
    expect(find.text(strings.whoIsWorking), findsOneWidget);
    await app.open();
    await app.signIn();
    await wait(const Duration(seconds: 50));
    expect(find.text(strings.whoIsWorking), findsNothing);
    await wait(const Duration(seconds: 15));
    expect(find.text(strings.whoIsWorking), findsOneWidget);
  });

  testScreen('AC-23: a suspension that arrives ends the work, and says why', Screen.phone, (app) async {
    late Employee owner;
    late Employee samer;
    await app.startWithShop(
      fill: (shop, by) async {
        owner = by;
        samer = await shop.addStaff(by, 'سامر');
      },
    );
    await app.signInAs('سامر');
    await app.behind((people) => people.suspend(by: owner, employee: samer.id));
    expect(find.text(strings.whoIsWorking), findsOneWidget);
    expect(find.text(strings.suspendedWhileWorking('\u2068سامر\u2069')), findsOneWidget);
  });

  testScreen('AC-23: a role that is taken away empties the page that is open', Screen.phone, (app) async {
    late Employee owner;
    late Employee mona;
    await app.startWithShop(
      fill: (shop, by) async {
        owner = by;
        await shop.addStaff(by, 'سامر');
        mona = await shop.addStaff(by, 'منى', role: Role.branchManager);
      },
    );
    await app.signInAs('منى');
    await app.openSettings(strings.staff);
    await app.tapText('سامر');
    await app.tapText(strings.suspendEmployee);
    expect(find.text(strings.suspendQuestion('\u2068سامر\u2069')), findsOneWidget);
    await app.behind((people) => people.change(by: owner, employee: mona.id, role: Role.seller));
    expect(find.byType(QuestionDialog), findsNothing);
    expect(find.text(strings.noPermissionTitle), findsOneWidget);
    for (final name in ['سامر', 'أحمد', 'منى']) {
      expect(find.text(name, skipOffstage: false), findsNothing);
    }
    await app.tapText(strings.toHome);
    expect(find.text(strings.waitingToday), findsOneWidget);
    expect(find.text(strings.placeSettings), findsNothing);
  });

  testScreen('AC-24: two who changed the same thing: the owner is told, looks, and the line goes', Screen.phone, (app) async {
    await app.startWithShop(
      fill: (shop, owner) async {
        final mona = await shop.addStaff(owner, 'منى', role: Role.branchManager);
        final samer = await shop.addStaff(owner, 'سامر');
        await shop.people.change(by: owner, employee: samer.id, switches: {Permission.refund: true});
        app.now = app.now.add(const Duration(minutes: 1));
        await shop.people.change(by: mona, employee: samer.id, switches: {Permission.refund: false});
        await shop.forgetOrder(samer);
        await shop.recordRates(owner, market: 15750);
      },
    );
    await app.signInAs('منى');
    expect(find.text(strings.staffDifferences), findsNothing, reason: 'only the owner is told');
    await app.openPlace(strings.more);
    await app.tapText(strings.signOut);
    await app.signInAs('أحمد', ownerPin);
    await app.tapText(strings.staffDifferences);
    expect(find.text(strings.chipLookAtPermissions), findsOneWidget);
    await app.tapText('سامر');
    final line = strings.differenceLine(
      strings.permissionRefund,
      strings.yes,
      '\u2068أحمد\u2069',
      strings.no,
      '\u2068منى\u2069',
      strings.no,
    );
    expect(find.text(line), findsOneWidget);
    await app.tapText(strings.lookedAt);
    expect(find.text(line), findsNothing);
    await app.openPlace(strings.placeHome);
    expect(find.text(strings.nothingWaits), findsOneWidget);
  });

  testScreen('BR-16: whoever was signed in when they got a temporary PIN cannot keep it as their own', Screen.phone, (app) async {
    late Employee owner;
    late Employee samer;
    await app.startWithShop(
      fill: (shop, by) async {
        owner = by;
        samer = await shop.addStaff(by, 'سامر');
      },
    );
    await app.signInAs('سامر');
    final temporary = await app.behind((people) => people.giveTemporaryPin(by: owner, employee: samer.id));
    await app.openPlace(strings.more);
    await app.tapText(strings.account);
    await app.tapText(strings.changePin);
    for (final field in ['presentPin', 'newPin', 'newPinAgain']) {
      await app.type(field, temporary);
    }
    await app.tapText(strings.savePin);
    expect(find.text(strings.pinIsTemporary), findsOneWidget);
    expect(find.text(strings.pinChanged), findsNothing);
  });
}
