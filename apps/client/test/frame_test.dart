import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mahalli/src/design/controls.dart';
import 'package:mahalli/src/design/places.dart';
import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:material_ui/material_ui.dart';

import 'support/device.dart';

/// The menu, the bar, going back and the keys (spec S-001, decision 0016).
void main() {
  setUpAll(loadFonts);

  List<String> placesShown(TestApp app) => switch (app.screen.density) {
    _ when find.byType(SideMenu).evaluate().isNotEmpty => [
      for (final entry in app.tester.widget<SideMenu>(find.byType(SideMenu)).entries) entry.label,
    ],
    _ => [for (final entry in app.tester.widget<PlaceBar>(find.byType(PlaceBar)).entries) entry.label],
  };

  for (final screen in [Screen.phone, Screen.desktop]) {
    testScreen('AC-16: each role finds the places that exist, and nothing that does nothing', screen, (app) async {
      const names = {Role.branchManager: 'منى', Role.seller: 'سامر', Role.technician: 'ليث', Role.accountant: 'هدى'};
      await app.startWithShop(
        fill: (shop, owner) async {
          for (final MapEntry(key: role, value: name) in names.entries) {
            await shop.addStaff(owner, name, role: role);
          }
        },
      );
      for (final role in Role.values) {
        await app.signInAs(names[role] ?? 'أحمد', role == Role.owner ? ownerPin : staffPin);
        final manages = role == Role.owner || role == Role.branchManager;
        final isPhone = screen == Screen.phone;
        expect(placesShown(app), [strings.placeHome, if (manages) strings.placeSettings, if (isPhone) strings.more], reason: role.key);
        expect(find.byType(EditableText), findsNothing, reason: 'no search yet');
        expect(find.byType(AppButton), findsNothing, reason: 'no job yet');
        for (final key in [LogicalKeyboardKey.f2, LogicalKeyboardKey.f3, LogicalKeyboardKey.f6, LogicalKeyboardKey.f9]) {
          await app.tester.sendKeyEvent(key);
        }
        await app.settle();
        expect(find.text(strings.waitingToday), findsOneWidget);
        if (isPhone) {
          await app.openPlace(strings.more);
          expect(find.text(strings.otherPlaces), findsNothing);
          await app.tapText(strings.signOut);
        } else {
          await app.tap(find.byTooltip(strings.signOut));
        }
      }
    });
  }

  for (final screen in [Screen.phone, Screen.desktop]) {
    testScreen('AC-18: back goes one step, and asks before it loses something', screen, (app) async {
      var left = 0;
      app.tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'SystemNavigator.pop') left += 1;
        return null;
      });
      await app.startWithShop(fill: (shop, owner) => shop.addStaff(owner, 'سامر'));
      final isPhone = screen == Screen.phone;
      Future<void> back() async {
        if (isPhone) {
          await app.tester.binding.handlePopRoute();
        } else {
          await app.tester.sendKeyEvent(LogicalKeyboardKey.escape);
        }
        await app.settle();
      }

      await app.signInAs('أحمد', ownerPin);
      await app.openSettings(strings.staff);
      await app.tapText('سامر');
      await app.tapText(strings.permissionRefund);

      // With something unsaved, every way out asks.
      for (final leave in [back, if (!isPhone) () => app.openPlace(strings.placeHome), () => app.tap(find.byTooltip(strings.back))]) {
        await leave();
        expect(find.text(strings.leaveUnsavedBody), findsOneWidget);
        await app.tapText(strings.keepWriting);
        expect(find.text(strings.saveChanges), findsOneWidget);
      }
      // Escape and back answer the question with no.
      await back();
      await back();
      expect(find.text(strings.leaveUnsavedBody), findsNothing);
      expect(find.text(strings.saveChanges), findsOneWidget);
      await back();
      await app.tapText(strings.leaveUnsaved);
      expect(find.text(strings.addEmployee), findsOneWidget);

      await app.tapText('سامر');
      await back();
      expect(find.text(strings.addEmployee), findsOneWidget);
      await back();
      expect(find.text(strings.licences), findsOneWidget);
      await back();
      expect(find.text(strings.waitingToday), findsOneWidget);
      expect(left, 0);
      await back();
      expect(left, isPhone ? 1 : 0);
      expect(find.text(strings.waitingToday), findsOneWidget);
      app.tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null);
    }, platform: screen == Screen.phone ? TargetPlatform.android : TargetPlatform.windows);
  }

  testScreen('AC-19: an employee is added with the keyboard alone', Screen.desktop, (app) async {
    await app.startWithShop();
    final keys = {
      for (final key in [
        LogicalKeyboardKey.digit4,
        LogicalKeyboardKey.digit8,
        LogicalKeyboardKey.digit2,
        LogicalKeyboardKey.digit7,
        LogicalKeyboardKey.digit5,
        LogicalKeyboardKey.digit1,
      ])
        key.keyLabel: key,
    };
    for (final digit in ownerPin.split('')) {
      await app.tester.sendKeyEvent(keys[digit]!, character: digit);
    }
    await app.settle();
    expect(find.text(strings.waitingToday), findsOneWidget);

    /// Goes on with Tab until the focus stands inside something that shows [text].
    Future<void> tabTo(String text) async {
      for (var i = 0; i < 60; i += 1) {
        await app.tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await app.tester.pump();
        final focused = FocusManager.instance.primaryFocus?.context;
        if (focused == null) continue;
        final shown = find.descendant(of: find.byElementPredicate((element) => element == focused), matching: find.text(text));
        if (shown.evaluate().length == 1 &&
            find.descendant(of: find.byElementPredicate((element) => element == focused), matching: find.byType(Text)).evaluate().length <=
                3) {
          return;
        }
      }
      fail('Tab never reached "$text"');
    }

    Future<void> press(LogicalKeyboardKey key) async {
      await app.tester.sendKeyEvent(key);
      await app.settle();
    }

    await tabTo(strings.placeSettings);
    await press(LogicalKeyboardKey.enter);
    await tabTo(strings.staff);
    await press(LogicalKeyboardKey.enter);
    await press(LogicalKeyboardKey.f3);
    expect(find.text(strings.employeeName), findsOneWidget);
    // The field has the focus already.
    app.tester.testTextInput.enterText('سامر');
    await app.settle();
    await tabTo(strings.roleSeller);
    await press(LogicalKeyboardKey.enter);
    await tabTo(strings.permissionRefund);
    await press(LogicalKeyboardKey.enter);
    await tabTo(strings.addTheEmployee);
    await press(LogicalKeyboardKey.enter);
    expect(find.text(strings.temporaryPin), findsOneWidget);
    final added = await app.behind((people) async => (await people.watch().first).last);
    expect((added.name, added.may(Permission.refund)), ('سامر', true));
    await press(LogicalKeyboardKey.escape);
    expect(find.text('سامر'), findsOneWidget);
    expect(find.text(strings.addEmployee), findsOneWidget);
  });

  testScreen('AC-20: while repair is off, its permission is nowhere, and it is there again as it was', Screen.phone, (app) async {
    await app.startWithShop(fill: (shop, owner) => shop.addStaff(owner, 'ليث', role: Role.technician));
    await app.signInAs('أحمد', ownerPin);
    await app.openSettings(strings.staff);
    await app.tapText('ليث');
    expect(find.text(strings.permissionSeePasscodes), findsOneWidget);
    Future<void> repair(int value) async {
      await app.tester.runAsync(
        () => app.shop.database.customUpdate('UPDATE shops SET repair = $value', updates: {app.shop.database.shops}),
      );
      await app.settle();
    }

    await repair(0);
    expect(find.text(strings.permissionSeePasscodes), findsNothing);
    await app.tap(find.byTooltip(strings.back));
    await app.tapText(strings.addEmployee);
    await app.tapText(strings.roleTechnician);
    expect(find.text(strings.permissionSeePasscodes), findsNothing);
    await app.tap(find.byTooltip(strings.back));
    await app.tapText(strings.leaveUnsaved);
    await repair(1);
    await app.tapText('ليث');
    expect(find.text(strings.permissionSeePasscodes), findsOneWidget);
    expect(await app.behind((people) async => (await people.watch().first).last.may(Permission.seePasscodes)), isTrue);
  });

  testScreen('a place that is drawn again under an open page has no arrow back afterwards', Screen.phone, (app) async {
    late Employee owner;
    await app.startWithShop(fill: (shop, by) async => owner = by);
    await app.signIn();
    await app.openSettings(strings.signOutAfter);
    await app.behind((people) => people.add(by: owner, name: 'سامر', role: Role.seller));
    await app.tap(find.byTooltip(strings.back));
    expect(find.text(strings.staffCount('\u20662\u2069')), findsOneWidget);
    expect(find.byTooltip(strings.back), findsNothing);
  });
}
