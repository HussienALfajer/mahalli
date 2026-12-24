import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mahalli/src/app/facts.dart';
import 'package:mahalli/src/app/scope.dart';
import 'package:mahalli/src/design/status.dart';
import 'package:mahalli/src/design/tokens.g.dart';
import 'package:mahalli/src/screens/frame.dart';
import 'package:mahalli/src/screens/home_screen.dart';
import 'package:mahalli/src/screens/staff_screen.dart';
import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:material_ui/material_ui.dart';

import 'device.dart';

const _names = {Role.owner: 'أحمد', Role.branchManager: 'منى', Role.seller: 'سامر', Role.technician: 'ليث', Role.accountant: 'هدى'};

/// The home as it was drawn for decision 0016, with what later milestones bring.
FrameContent _later(Role role) {
  HomeLine line(IconData icon, StatusKind kind, String title, {String? about, int? count}) =>
      HomeLine(icon: icon, kind: kind, title: title, about: about, count: count, onTap: () {});
  HomeJob job(String label, IconData icon, {bool isMain = false}) => HomeJob(label: label, icon: icon, onTap: () {}, isMain: isMain);
  final box = line(Icons.error_outline, StatusKind.bad, 'صندوق لم يُقفل أمس', about: 'الصندوق الرئيسي');
  final late = line(Icons.error_outline, StatusKind.bad, 'تذاكر متأخرة', about: 'أقدمها منذ يومين', count: 2);
  final ready = line(Icons.check, StatusKind.done, 'جاهزة للتسليم', about: 'زبونان لم يُبلَّغا بعد', count: 6);
  final promised = line(Icons.schedule_outlined, StatusKind.waiting, 'وعدوا بالدفع اليوم', count: 3);
  final missing = line(Icons.inventory_2_outlined, StatusKind.waiting, 'قائمة النواقص', about: 'أصناف قاربت النفاد', count: 5);
  final suppliers = line(Icons.schedule_outlined, StatusKind.waiting, 'مستحق لموردين هذا الأسبوع', count: 2);
  final sale = job('بيع جديد', Icons.receipt_long_outlined, isMain: true);
  final repair = job('استلام صيانة', Icons.build_outlined, isMain: role == Role.technician);
  final figures = job('أرقام اليوم', Icons.bar_chart_outlined);
  final payment = job('قبض دفعة', Icons.payments_outlined);
  final (lines, jobs) = switch (role) {
    Role.owner || Role.branchManager => ([box, late, ready, promised, missing], [sale, figures, repair]),
    Role.seller => ([late, ready, promised], [sale, repair, job('شحن رصيد', Icons.sim_card_outlined), payment]),
    Role.technician => ([late, ready], [repair]),
    Role.accountant => (
      [box, suppliers, promised],
      [
        job('الإقفال اليومي', Icons.account_balance_wallet_outlined, isMain: true),
        payment,
        job('مصروف', Icons.account_balance_wallet_outlined),
        figures,
      ],
    ),
  };
  return FrameContent(built: Place.values.toSet(), lines: lines, jobs: jobs);
}

Future<Map<Role, Employee>> _everyRole(Shop shop, Employee owner) async => {
  Role.owner: owner,
  for (final MapEntry(key: role, value: name) in _names.entries)
    if (role != Role.owner) role: await shop.addStaff(owner, name, role: role),
};

/// Approved images of the frame and the staff, in every state of the sections 1 to 10 of spec S-001.
void testStaffScreens(Screen screen) {
  setUpAll(loadFonts);
  final isPhone = screen.density == Density.touch;

  Future<void> signOut(TestApp app) async {
    if (isPhone) {
      await app.openPlace(strings.more);
      await app.tapText(strings.signOut);
    } else {
      await app.tap(find.byTooltip(strings.signOut));
    }
  }

  Future<void> signInWithRole(TestApp app, Role role) => app.signInAs(_names[role]!, role == Role.owner ? ownerPin : staffPin);

  testScreen('the home and «more» of each role, as delivered', screen, (app) async {
    await app.startWithShop(fill: _everyRole);
    for (final role in Role.values) {
      await signInWithRole(app, role);
      await app.matches('home-${role.name}');
      if (isPhone) {
        await app.openPlace(strings.more);
        await app.matches('more-${role.name}');
      }
      await signOut(app);
    }
  });

  testScreen('the home and «more» of each role, with every place built', screen, (app) async {
    app.content = _later(Role.owner);
    await app.startWithShop(fill: _everyRole);
    for (final role in Role.values) {
      app.content = _later(role);
      await app.open();
      await signInWithRole(app, role);
      await app.matches('home-later-${role.name}');
      if (isPhone) {
        await app.openPlace(strings.more);
        await app.matches('more-later-${role.name}');
      }
    }
  });

  testScreen('an owner alone', screen, (app) async {
    await app.startWithShop();
    await app.signIn();
    await app.matches('home-alone');
    await app.openPlace(strings.placeSettings);
    await app.matches('settings');
    await app.tapText(strings.staff);
    await app.matches('staff-alone');
    await app.openSettings(strings.signOutAfter);
    await app.matches('sign-out-time');
    await app.tapText(strings.signOutAfter);
    await app.tapText(strings.oneHour);
    await app.matches('sign-out-time-saved');
  });

  testScreen('what waits, the list, and an employee whom two people changed', screen, (app) async {
    await app.startWithShop(
      fill: (shop, owner) async {
        final people = await _everyRole(shop, owner);
        final samer = people[Role.seller]!;
        await shop.people.change(by: owner, employee: samer.id, switches: {Permission.refund: true, Permission.exportData: true});
        app.now = app.now.add(const Duration(minutes: 1));
        await shop.people.change(by: people[Role.branchManager]!, employee: samer.id, role: Role.accountant);
        await shop.people.change(by: owner, employee: samer.id, role: Role.seller);
        await shop.forgetOrder(samer);
        await shop.stopPin(samer, (time) => app.now = app.now.add(time));
        await shop.stopPin(people[Role.technician]!, (time) => app.now = app.now.add(time));
        await shop.addStaff(owner, 'هبة', isNew: true);
        final gone = await shop.addStaff(owner, 'عبد الرحمن الخطيب');
        await shop.people.suspend(by: owner, employee: gone.id);
      },
    );
    await app.signInAs('أحمد', ownerPin);
    await app.matches('home-waiting');
    await app.tapText(strings.stoppedPins);
    await app.matches('staff');
    await app.tapText('سامر');
    await app.matches('employee-bands');
    await app.tap(find.byTooltip(strings.back));
    await app.tapText('عبد الرحمن الخطيب');
    await app.matches('employee-suspended');
    await app.tap(find.byTooltip(strings.back));
    await app.tapText('أحمد');
    await app.matches('employee-owner');
  });

  testScreen('adding an employee, and the PIN that is shown once', screen, (app) async {
    await app.startWithShop(fill: (shop, owner) => shop.addStaff(owner, 'سامر'));
    await app.signInAs('أحمد', ownerPin);
    await app.openSettings(strings.staff);
    await app.tapText(strings.addEmployee);
    await app.matches('new-employee');
    await app.type('employeeName', 'ا' * 41);
    await app.matches('new-employee-long-name');
    await app.type('employeeName', 'سامر');
    await app.tapText(strings.roleSeller);
    await app.matches('new-employee-taken');
    await app.tester.ensureVisible(find.text(strings.permissionExportData));
    await app.settle();
    await app.matches('new-employee-end');
    // The PIN of a real one is random, so the page is opened with a chosen one.
    unawaited(app.tester.state<NavigatorState>(find.byType(Navigator).last).push(temporaryPinRoute(name: 'ليث', pin: '7305')));
    await app.settle();
    await app.matches('temporary-pin');
  });

  testScreen('changing an employee, and the questions', screen, (app) async {
    await app.startWithShop(fill: (shop, owner) => shop.addStaff(owner, 'سامر'));
    await app.signInAs('أحمد', ownerPin);
    await app.openSettings(strings.staff);
    await app.tapText('سامر');
    await app.matches('employee');
    await app.tapText(strings.roleTechnician);
    await app.matches('employee-other-role');
    await app.tap(find.byTooltip(strings.back));
    await app.matches('employee-leave-question');
    await app.tapText(strings.keepWriting);
    await app.tapText(strings.saveChanges);
    await app.matches('employee-saved');
    await app.forgetMessages();
    await app.tapText(strings.giveTemporaryPin);
    await app.matches('employee-pin-question');
    await app.tapText(strings.back);
    await app.tapText(strings.suspendEmployee);
    await app.matches('employee-suspend-question');
  });

  testScreen('what a branch manager sees', screen, (app) async {
    await app.startWithShop(fill: _everyRole);
    await app.signInAs('منى');
    await app.openPlace(strings.placeSettings);
    await app.matches('settings-manager');
    await app.tapText(strings.staff);
    await app.tapText(strings.addEmployee);
    await app.type('employeeName', 'بشار');
    await app.tapText(strings.roleTechnician);
    await app.matches('new-employee-manager');
    await app.tester.ensureVisible(find.text(strings.onlyOwnerGrants).first);
    await app.settle();
    await app.matches('new-employee-manager-end');
    await app.tap(find.byTooltip(strings.back));
    await app.tapText(strings.leaveUnsaved);
    await app.tapText('أحمد');
    await app.matches('employee-not-theirs');
  });

  testScreen('one\'s own PIN', screen, (app) async {
    late String temporary;
    await app.startWithShop(
      fill: (shop, owner) async => temporary = await shop.people.add(by: owner, name: 'سامر', role: Role.seller),
    );
    await app.signInAs('سامر', temporary);
    await app.matches('choose-pin');
    for (final field in ['newPin', 'newPinAgain']) {
      await app.type(field, temporary);
    }
    await app.tapText(strings.savePinAndEnter);
    await app.matches('choose-pin-temporary');
    final own = temporary == staffPin ? '7305' : staffPin;
    await app.type('newPin', own);
    await app.type('newPinAgain', '9153');
    await app.tapText(strings.savePinAndEnter);
    await app.matches('choose-pin-differ');
    await app.type('newPinAgain', own);
    await app.tapText(strings.savePinAndEnter);

    if (isPhone) {
      await app.openPlace(strings.more);
      await app.tapText(strings.account);
    } else {
      await app.tapText('سامر');
    }
    await app.matches('account');
    await app.tapText(strings.changePin);
    await app.matches('change-pin');
    await app.type('newPin', '7391');
    await app.type('newPinAgain', '7391');
    await app.type('presentPin', '0000');
    await app.tapText(strings.savePin);
    await app.matches('change-pin-wrong');
    for (var i = 0; i < 4; i += 1) {
      await app.type('presentPin', '0000');
      await app.tapText(strings.savePin);
    }
    await app.matches('change-pin-wait');
  });

  testScreen('changes from elsewhere while somebody works', screen, (app) async {
    late Map<Role, Employee> people;
    await app.startWithShop(fill: (shop, owner) async => people = await _everyRole(shop, owner));
    await app.signInAs('منى');
    await app.openSettings(strings.staff);
    final owner = people[Role.owner]!;
    await app.behind((all) => all.change(by: owner, employee: people[Role.branchManager]!.id, role: Role.seller));
    await app.matches('no-permission');
    await app.behind((all) => all.suspend(by: owner, employee: people[Role.branchManager]!.id));
    await app.matches('sign-in-suspended');
  });

  testScreen('data that is slow, and data that does not come', screen, (app) async {
    await app.startWithShop();
    await app.signIn();
    final database = app.shop.database;
    final shop = ShopScope.of(app.tester.element(find.byType(Navigator).first));

    // Something else holds the database, so what is asked now waits. Opened once more, because the answers to the first
    // are known already.
    final release = Completer<void>();
    final again = (await app.tester.runAsync(app.store.open))! as ShopReady;
    await app.tester.runAsync(() async {
      unawaited(again.shop.database.transaction(() => release.future));
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
    final facts = (await app.tester.runAsync(() async => ShopFacts(again.shop)))!;
    Future<void> show(String image, {Future<void> Function()? then}) async {
      final navigator = app.tester.state<NavigatorState>(find.byType(Navigator).first);
      final route = MaterialPageRoute<void>(
        builder: (_) => ShopScope(shop: shop.shop, session: shop.session, facts: facts, child: const Frame()),
      );
      unawaited(navigator.push(route));
      await app.settle();
      await then?.call();
      await app.matches(image);
      navigator.pop();
      await app.settle();
    }

    await show('home-loading');
    await show('staff-loading', then: () => app.openSettings(strings.staff));
    await app.tester.runAsync(() async {
      release.complete();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      facts.dispose();
      await again.shop.close();
    });
    await app.settle();

    await app.tester.runAsync(() async {
      await database.customStatement('ALTER TABLE settled_changes RENAME TO out_of_reach');
      database.markTablesUpdated({database.fieldChanges});
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await app.settle();
    await app.matches('home-failed');
    await app.openSettings(strings.staff);
    await app.matches('staff-failed');
  });

  testScreen('nothing can be saved', screen, (app) async {
    await app.startWithShop(fill: (shop, owner) => shop.addStaff(owner, 'سامر'));
    await app.signInAs('أحمد', ownerPin);
    await app.fill();
    await app.openSettings(strings.staff);
    await app.tapText('سامر');
    await app.tapText(strings.permissionRefund);
    await app.tapText(strings.saveChanges);
    expect(find.text(strings.notSavedYet), findsOneWidget);
    await app.matches('employee-failed');
    await app.tap(find.byTooltip(strings.back));
    await app.tapText(strings.leaveUnsaved);
    await app.tapText(strings.addEmployee);
    await app.type('employeeName', 'ليث');
    await app.tapText(strings.roleTechnician);
    await app.tester.ensureVisible(find.text(strings.permissionExportData));
    await app.tapText(strings.addTheEmployee);
    expect(find.text(strings.employeeNotAdded).hitTestable(), findsOneWidget, reason: 'the form was at its end');
    await app.matches('new-employee-failed');
    await app.tap(find.byTooltip(strings.back));
    await app.tapText(strings.leaveUnsaved);
    if (isPhone) {
      await app.openPlace(strings.more);
      await app.tapText(strings.account);
    } else {
      // Under the places of the side menu; the list of the staff has the same name.
      await app.tap(find.descendant(of: app.places, matching: find.text('أحمد')));
    }
    await app.tapText(strings.changePin);
    await app.type('presentPin', ownerPin);
    await app.type('newPin', '739152');
    await app.type('newPinAgain', '739152');
    await app.tapText(strings.savePin);
    expect(find.text(strings.notSavedYet), findsOneWidget);
    await app.matches('change-pin-failed');
  });

  testScreen('a temporary PIN that cannot be replaced, and a PIN that was changed', screen, (app) async {
    late String temporary;
    await app.startWithShop(
      fill: (shop, owner) async => temporary = await shop.people.add(by: owner, name: 'سامر', role: Role.seller),
    );
    await app.signInAs('أحمد', ownerPin);
    if (isPhone) {
      await app.openPlace(strings.more);
      await app.tapText(strings.account);
    } else {
      // Under the places of the side menu; the list of the staff has the same name.
      await app.tap(find.descendant(of: app.places, matching: find.text('أحمد')));
    }
    await app.tapText(strings.changePin);
    await app.type('presentPin', ownerPin);
    await app.type('newPin', '739152');
    await app.type('newPinAgain', '739152');
    await app.tapText(strings.savePin);
    expect(find.text(strings.pinChanged), findsOneWidget);
    await app.matches('account-pin-changed');
    await app.forgetMessages();
    await signOut(app);
    await app.signInAs('سامر', temporary);
    await app.fill();
    for (final field in ['newPin', 'newPinAgain']) {
      await app.type(field, '7315');
    }
    await app.tapText(strings.savePinAndEnter);
    expect(find.text(strings.notSavedYet), findsOneWidget);
    await app.matches('choose-pin-failed');
  });

  testScreen('the settings of a shop that is connected', screen, (app) async {
    await app.startWithShop();
    await app.signIn();
    await app.connect();
    await app.openPlace(strings.placeSettings);
    await app.matches('settings-connected');
  });
}
