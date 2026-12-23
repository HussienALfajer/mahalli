import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mahalli/src/design/tokens.g.dart';
import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:mahalli_sync/mahalli_sync.dart';
import 'package:material_ui/material_ui.dart';

import 'device.dart';

Future<void> _fill(Shop shop, Employee owner) async {
  for (final (description, amount) in const [
    ('شاحن سريع 25W', 126000),
    ('Samsung Galaxy A15 128GB', 2425500),
    ('واقي شاشة زجاجي مع تركيب، وكفر سيليكون شفاف للزبون نفسه', 29926),
    ('تغيير بطارية iPhone 11', 540000),
  ]) {
    await shop.entries.issue(by: owner, description: description, amount: Money(amount, Currency.syp));
  }
}

/// Approved images: every screen in every state it has (decision 0004, layer 2). Each size has a test file of its own,
/// so that the two run at the same time.
void testScreens(Screen screen) {
  setUpAll(loadFonts);

  testScreen('start, and creating a shop', screen, (app) async {
    await app.start();
    await app.matches('start');
    if (screen.density == Density.desk) {
      await app.tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await app.settle();
      await app.matches('start-keyboard');
    }
    await app.tapText(strings.createShop);
    await app.matches('create-shop');
    await app.type('ownerPin', '123456');
    await app.tapText(strings.createShop);
    await app.matches('create-shop-errors');
  });

  testScreen('joining, refused', screen, (app) async {
    await app.start();
    await app.tapText(strings.joinShop);
    app.server.isDown = true;
    await app.type('serverAddress', 'sync.example.com');
    await app.type('joiningCode', 'k7qm-4xrd');
    await app.tapText(strings.join);
    await app.matches('join-unreachable');
  });

  testScreen('signing in, and the wait after wrong attempts', screen, (app) async {
    await app.startWithShop(
      fill: (shop, owner) async {
        for (final name in ['سامر', 'ليث', 'عبد الرحمن', 'هبة']) {
          await shop.people.add(by: owner, name: name, pinOwner: PinOwner.staff, pin: '4826');
        }
      },
    );
    await app.tapText('سامر');
    await app.tester.tap(find.text('4'));
    await app.tester.tap(find.text('8'));
    await app.settle();
    await app.matches('sign-in');
    await app.tapText('أحمد');
    await app.signIn('000000');
    await app.matches('sign-in-wrong');
    for (var i = 0; i < 4; i += 1) {
      await app.signIn('000000');
    }
    await app.matches('sign-in-wait');
  });

  testScreen('an empty list, then a refused form', screen, (app) async {
    await app.startWithShop();
    await app.signIn();
    await app.matches('entries-empty');
    await app.tapText(strings.newEntry);
    await app.type('entryDescription', 'شاحن سريع 25W');
    await app.type('entryAmount', '1,5');
    await app.tapText(strings.saveEntry);
    await app.matches('entry-form-error');
  });

  testScreen('a filled list, and a new entry on top of it', screen, (app) async {
    await app.startWithShop(fill: _fill);
    await app.signIn();
    await app.matches('entries-local');
    await app.tapText(strings.newEntry);
    await app.type('entryDescription', 'شاحن سريع 25W');
    await app.type('entryAmount', '1260');
    await app.matches('entry-form');
    await app.tapText(strings.saveEntry);
    await app.matches('entries-saved');
  });

  testScreen('connecting, adding a work device, losing the connection', screen, (app) async {
    await app.startWithShop(fill: _fill);
    await app.signIn();
    await app.tap(find.byTooltip(strings.menu));
    await app.matches('menu');
    await app.tapText(strings.connectShop);
    await app.type('serverAddress', 'sync.example.com');
    await app.type('joiningCode', 'K7QM4XRD');
    await app.matches('connect');
    await app.tapText(strings.connect);
    await app.forgetMessages();
    await app.matches('entries-connected');
    await app.tap(find.byTooltip(strings.menu));
    await app.tapText(strings.addWorkDevice);
    await app.matches('joining-code');
  });

  testScreen('offline, and a clock that no longer agrees with the server', screen, (app) async {
    await app.startWithShop(fill: _fill);
    await app.signIn();
    await app.connect();
    app.server.isDown = true;
    await app.tapText(strings.newEntry);
    await app.type('entryDescription', 'شاحن سريع 25W');
    await app.type('entryAmount', '1260');
    await app.tapText(strings.saveEntry);
    await app.tester.pump(const Duration(seconds: 5));
    await app.settle();
    await app.matches('entries-offline');

    app.now = app.now.subtract(const Duration(days: 30));
    await app.tapText(strings.newEntry);
    await app.type('entryDescription', 'كفر');
    await app.type('entryAmount', '400');
    await app.tapText(strings.saveEntry);
    await app.matches('entry-form-clock');
    await app.tapText(strings.setClock);
    await app.matches('clock');
    await app.tap(find.byIcon(Icons.calendar_today_outlined));
    await app.matches('clock-date');
    await app.tapText(strings.choose);
    await app.tap(find.byIcon(Icons.schedule_outlined));
    await app.matches('clock-time');
    await app.tapText(strings.choose);
    await app.matches('clock-chosen');
    // What was typed in the form behind is saved as soon as the time is right.
    await app.tapText(strings.useServerTime);
    expect(find.textContaining('A-000006'), findsWidgets);
  });

  testScreen('a clock behind the shop\'s own records', screen, (app) async {
    await app.startWithShop(fill: _fill);
    await app.signIn();
    // An empty battery: the clock starts again years ago, before the first date the picker offers.
    app.now = DateTime.utc(2020, 1, 1, 0, 3);
    await app.tapText(strings.newEntry);
    await app.type('entryDescription', 'كفر');
    await app.type('entryAmount', '400');
    await app.tapText(strings.saveEntry);
    await app.matches('entry-form-clock-behind');
    await app.tapText(strings.setClock);
    await app.matches('clock-local');
    // Nothing is chosen yet, so nothing can be saved.
    await app.tapText(strings.saveClock);
    expect(find.text(strings.chooseDate), findsOneWidget);
    await app.tap(find.byIcon(Icons.calendar_today_outlined));
    await app.matches('clock-local-date');
    await app.tapText('1');
    await app.tapText(strings.choose);
    await app.tap(find.byIcon(Icons.schedule_outlined));
    await app.tapText(strings.choose);
    await app.matches('clock-doubt');
    await app.tap(find.byIcon(Icons.calendar_today_outlined));
    await app.tapText('23');
    await app.tapText(strings.choose);
    // The pickers opened at the last thing recorded, so there is no doubt about pressing twice.
    expect(find.text(strings.chosenDoubtful), findsNothing);
    // What was typed is saved as soon as the time is right.
    await app.tapText(strings.saveClock);
    expect(find.textContaining('A-000005'), findsWidgets);

    // The network tells the phone the time.
    app.now = DateTime.utc(2026, 12, 23, 9);
    await app.tapText(strings.newEntry);
    await app.type('entryDescription', 'كفر');
    await app.type('entryAmount', '400');
    await app.tapText(strings.saveEntry);
    await app.matches('entry-form-clock-changed');
    await app.tapText(strings.setClock);
    await app.matches('clock-changed');
    await app.tapText(strings.shownIsRight);
    expect(find.textContaining('A-000006'), findsWidgets);
  });

  testScreen('a copy of this work device', screen, (app) async {
    await app.startWithShop(fill: _fill);
    await app.signIn();
    app.server.exchangeRefusal = ExchangeRefusal.copiedDevice;
    await app.connect();
    await app.matches('entries-sync-stopped');
  });

  testScreen('joining, and waiting for the names', screen, (app) async {
    await app.start();
    await app.tapText(strings.joinShop);
    await app.type('serverAddress', 'sync.example.com');
    await app.type('joiningCode', 'k7qm-4xrd');
    await app.tapText(strings.join);
    await app.matches('fetching-shop');
    app.server.isForgetful = true;
    await app.open();
    await app.matches('fetching-shop-stopped');
    await app.tester.tap(find.text(strings.tryAgain));
    await app.tester.pump(const Duration(milliseconds: 100));
    app.server
      ..isForgetful = false
      ..isDown = true;
    await app.open();
    await app.matches('fetching-shop-failed');
  });

  testScreen('no joining code without a connection', screen, (app) async {
    await app.startWithShop();
    await app.signIn();
    await app.connect();
    app.server.isDown = true;
    await app.tap(find.byTooltip(strings.menu));
    await app.tapText(strings.addWorkDevice);
    await app.matches('joining-code-failed');
    app.server.isDown = false;
    await app.tapText(strings.tryAgain);
    for (var minutes = 0; minutes < 16; minutes += 4) {
      app.uptime += const Duration(minutes: 4);
      await app.tapText(strings.addWorkDevice);
    }
    await app.tester.pump(const Duration(seconds: 1));
    await app.matches('joining-code-expired');
  });

  testScreen('a PIN that stopped', screen, (app) async {
    await app.startWithShop(
      fill: (shop, owner) async {
        await shop.people.add(by: owner, name: 'سامر', pinOwner: PinOwner.staff, pin: '4826');
        final staff = (await shop.people.watch().first).last;
        for (var i = 0; i < 9; i += 1) {
          await shop.people.signIn(staff.id, '0000');
          app.now = app.now.add(const Duration(hours: 1));
        }
      },
    );
    await app.tapText('سامر');
    await app.signIn('0000');
    await app.matches('sign-in-stopped');
  });

  testScreen('data that does not open', screen, (app) async {
    await app.startWithShop();
    app.secrets.isBroken = true;
    await app.open();
    await app.matches('opening-failed');
    app.secrets.isBroken = false;
    await app.tapText(strings.tryAgain);
    expect(find.text(strings.whoIsWorking), findsOneWidget);
  });

  testScreen('a key that is gone, and a removed work device', screen, (app) async {
    await app.startWithShop();
    final key = app.secrets.values.remove('database_key')!;
    await app.open();
    await app.matches('key-missing');
    await app.tapText(strings.startAfresh);
    await app.matches('key-missing-question');
    // Starting afresh fails, so the person sees what is the matter now, not a button that does nothing.
    app.secrets.isBroken = true;
    await app.tapText(strings.yesStartAfresh);
    expect(find.text(strings.openingFailedTitle), findsOneWidget);
    app.secrets.isBroken = false;
    await app.tapText(strings.tryAgain);
    expect(find.text(strings.keyMissingTitle), findsOneWidget);
    app.secrets.values['database_key'] = key;
    await app.open();
    await app.signIn();
    await app.connect();
    app.server.isDown = true;
    await app.tapText(strings.newEntry);
    await app.type('entryDescription', 'شاحن');
    await app.type('entryAmount', '750');
    await app.tapText(strings.saveEntry);
    app.server
      ..isDown = false
      ..isRemoved = true
      ..isDownAfterNext = true;
    await app.tester.pump(const Duration(seconds: 70));
    await app.settle();
    await app.matches('removed-offline');
    app.server.isDown = false;
    await app.tester.pump(const Duration(seconds: 70));
    await app.settle();
    await app.matches('removed');
  });
}
