import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mahalli/src/device/uptime.dart';
import 'package:material_ui/material_ui.dart' show SnackBar;

import 'support/device.dart';

/// What the screens do, apart from how they look.
void main() {
  setUpAll(loadFonts);

  testScreen('after a while in the background nobody is signed in, and what was typed is still there', Screen.phone, (app) async {
    await app.startWithShop();
    await app.signIn();
    await app.openEntries();
    await app.tapText(strings.newEntry);
    await app.type('entryDescription', 'شاحن سريع');
    await app.type('entryAmount', '1260');

    app.tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.paused);
    app.uptime += const Duration(minutes: 5);
    app.tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await app.settle();
    expect(find.text(strings.whoIsWorking), findsOneWidget);
    expect(find.text('شاحن سريع'), findsNothing);

    await app.signIn();
    await app.openEntries();
    await app.tapText(strings.newEntry);
    expect(find.text('شاحن سريع'), findsOneWidget);
    expect(find.text('1260'), findsOneWidget);
  });

  testScreen('a form that nobody touches draws nothing, so that it does not empty the battery of the phone', Screen.phone, (app) async {
    await app.startWithShop();
    await app.signIn();
    await app.openEntries();
    await app.tapText(strings.newEntry);
    expect(app.tester.binding.transientCallbackCount, 0);
  });

  testScreen('the main button is never covered: not by the keyboard, and not by the message about the last entry', Screen.phone, (
    app,
  ) async {
    await app.startWithShop();
    await app.signIn();
    await app.openEntries();
    for (final number in ['A-000001', 'A-000002']) {
      await app.tapText(strings.newEntry);
      app.tester.view.viewInsets = const FakeViewPadding(bottom: 600);
      await app.type('entryDescription', 'شاحن');
      await app.type('entryAmount', '1260');
      final keyboardTop = (app.tester.view.physicalSize.height - 600) / app.tester.view.devicePixelRatio;
      expect(app.tester.getBottomLeft(find.text(strings.saveEntry)).dy, lessThan(keyboardTop));
      await app.tapText(strings.saveEntry);
      app.tester.view.resetViewInsets();
      await app.settle();
      expect(find.textContaining(number), findsWidgets);
    }
  });

  testScreen('the amount saved is the amount typed, also when Enter follows before the screen is drawn again', Screen.desktop, (app) async {
    await app.startWithShop();
    await app.signIn();
    await app.openEntries();
    await app.tapText(strings.newEntry);
    await app.type('entryDescription', 'شاحن');
    await app.type('entryAmount', '126');
    final amount = find.descendant(of: find.byKey(const ValueKey('entryAmount')), matching: find.byType(EditableText));
    await app.tester.enterText(amount, '1260');
    await app.tester.testTextInput.receiveAction(TextInputAction.done);
    await app.settle();
    expect(find.textContaining('1,260'), findsOneWidget);
  });

  testScreen('entries saved one right after another: the message names the last one', Screen.phone, (app) async {
    await app.startWithShop();
    await app.signIn();
    await app.openEntries();

    /// Taps, then waits only until the form is open or closed.
    Future<void> tapUntil(String button, {required bool formIsOpen}) async {
      await app.tester.tap(find.text(button).last);
      for (var i = 0; i < 100 && find.text(strings.saveEntry).evaluate().isNotEmpty != formIsOpen; i += 1) {
        await app.tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await app.tester.pump(const Duration(milliseconds: 50));
      }
      await app.tester.pump(const Duration(milliseconds: 500));
    }

    for (var i = 0; i < 3; i += 1) {
      await tapUntil(strings.newEntry, formIsOpen: true);
      for (final (field, text) in [('entryDescription', 'شاحن'), ('entryAmount', '1260')]) {
        await app.tester.enterText(find.descendant(of: find.byKey(ValueKey(field)), matching: find.byType(EditableText)), text);
      }
      await tapUntil(strings.saveEntry, formIsOpen: false);
    }
    final message = find.descendant(of: find.byType(SnackBar), matching: find.byType(Text));
    expect(app.tester.widget<Text>(message).data, contains('A-000003'));
    await app.forgetMessages();
    expect(find.byType(SnackBar), findsNothing);
  });

  testScreen('touching and typing keep somebody signed in; doing nothing does not', Screen.phone, (app) async {
    await app.startWithShop();
    await app.signIn();
    await app.openEntries();
    await app.tapText(strings.newEntry);
    for (final letters in ['ش', 'شا', 'شاح']) {
      app.uptime += const Duration(minutes: 4);
      await app.type('entryDescription', letters);
    }
    expect(find.text(strings.saveEntry), findsOneWidget);
    app.uptime += const Duration(minutes: 5);
    await app.tester.pump(const Duration(seconds: 6));
    await app.settle();
    expect(find.text(strings.whoIsWorking), findsOneWidget);
  });

  testScreen('every start asks for the PIN, and the keys of a keyboard type it', Screen.desktop, (app) async {
    await app.startWithShop();
    await app.signIn();
    expect(find.text(strings.waitingToday), findsOneWidget);
    await app.open();
    expect(find.text(strings.whoIsWorking), findsOneWidget);
    for (final key in [
      LogicalKeyboardKey.digit4,
      LogicalKeyboardKey.digit8,
      LogicalKeyboardKey.digit2,
      LogicalKeyboardKey.digit7,
      LogicalKeyboardKey.digit0,
      LogicalKeyboardKey.backspace,
      LogicalKeyboardKey.digit5,
      LogicalKeyboardKey.digit1,
    ]) {
      await app.tester.sendKeyEvent(key, character: key == LogicalKeyboardKey.backspace ? null : key.keyLabel);
    }
    await app.settle();
    expect(find.text(strings.waitingToday), findsOneWidget);
  });

  testScreen('two quick presses save one entry', Screen.phone, (app) async {
    await app.startWithShop();
    await app.signIn();
    await app.openEntries();
    await app.tapText(strings.newEntry);
    await app.type('entryDescription', 'شاحن');
    await app.type('entryAmount', '٧٥٠');
    await app.tester.tap(find.text(strings.saveEntry));
    await app.tester.tap(find.text(strings.saveEntry));
    await app.settle();
    expect(find.text('شاحن'), findsOneWidget);
    expect(find.textContaining('A-000001'), findsWidgets);
    expect(find.textContaining('A-000002'), findsNothing);
  });

  testScreen('a removed work device locks, hands over, erases, and can start again', Screen.phone, (app) async {
    await app.startWithShop();
    await app.signIn();
    await app.connect();
    app.server.isRemoved = true;
    await app.tapText(strings.newEntry);
    await app.type('entryDescription', 'شاحن');
    await app.type('entryAmount', '750');
    await app.tapText(strings.saveEntry);
    await app.settle();
    expect(find.text(strings.removedTitle), findsOneWidget);
    expect(find.text(strings.removedErased), findsOneWidget);
    expect(app.secrets.values.keys, ['removed']);
    await app.open();
    expect(find.text(strings.removedErased), findsOneWidget);
    await app.tapText(strings.startAfresh);
    expect(find.text(strings.createShop), findsOneWidget);
  });

  test('the uptime of this computer only grows', () {
    final before = uptime();
    expect(before, greaterThan(Duration.zero));
    expect(uptime(), greaterThanOrEqualTo(before));
  }, testOn: 'windows');
}
