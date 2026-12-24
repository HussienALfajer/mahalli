import 'package:flutter_test/flutter_test.dart';
import 'package:mahalli/src/design/rows.dart';
import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:material_ui/material_ui.dart';

import 'support/device.dart';

/// What the screens of the staff do (spec S-001). The rules themselves are tested in packages/rules and packages/data.
void main() {
  setUpAll(loadFonts);

  Finder rowOf(String label) => find.ancestor(of: find.text(label), matching: find.byType(SwitchRow));
  bool isOn(TestApp app, String label) => app.tester.widget<SwitchRow>(rowOf(label)).value;

  testScreen('AC-2, AC-3: one permission for one seller, then another role with its usual ones', Screen.phone, (app) async {
    await app.startWithShop(
      fill: (shop, owner) async {
        await shop.addStaff(owner, 'سامر');
        await shop.addStaff(owner, 'ليث');
      },
    );
    await app.signInAs('أحمد', ownerPin);
    await app.openSettings(strings.staff);
    await app.tapText('سامر');
    expect(find.text(strings.nothingChanged), findsOneWidget);
    await app.tapText(strings.permissionRefund);
    expect(find.text(strings.nothingChanged), findsNothing);
    await app.tapText(strings.saveChanges);
    expect(find.text(strings.changesSaved), findsOneWidget);
    Future<Map<String, Employee>> people() => app.behind((people) async => {for (final one in await people.watch().first) one.name: one});
    var now = await people();
    expect(now['سامر']!.permissions, {...usualPermissions(Role.seller), Permission.refund});
    expect(now['ليث']!.permissions, usualPermissions(Role.seller));

    await app.forgetMessages();
    await app.tapText(strings.roleAccountant);
    expect(find.text(strings.roleChangesPermissions(strings.roleAccountant)), findsOneWidget);
    expect(isOn(app, strings.permissionRefund), isFalse);
    await app.tapText(strings.saveChanges);
    now = await people();
    expect(now['سامر']!.role, Role.accountant);
    expect(now['سامر']!.permissions, usualPermissions(Role.accountant));
  });

  testScreen('AC-4: a branch manager gives only what they hold themselves', Screen.desktop, (app) async {
    await app.startWithShop(fill: (shop, owner) => shop.addStaff(owner, 'منى', role: Role.branchManager));
    await app.signInAs('منى');
    await app.openSettings(strings.staff);
    await app.tapText(strings.addEmployee);
    expect(find.text(strings.roleManager), findsOneWidget, reason: 'only their own, in the side menu');
    await app.type('employeeName', 'ليث');
    await app.tapText(strings.roleTechnician);
    final passcodes = rowOf(strings.permissionSeePasscodes);
    expect(find.descendant(of: passcodes, matching: find.text(strings.no)), findsOneWidget);
    expect(find.descendant(of: passcodes, matching: find.text(strings.onlyOwnerGrants)), findsOneWidget);
    expect(find.descendant(of: passcodes, matching: find.byType(Switch)), findsNothing);
    await app.tapText(strings.addTheEmployee);
    await app.tapText(strings.done);
    Future<Employee> technician() => app.behind((people) async => (await people.watch().first).firstWhere((one) => one.name == 'ليث'));
    expect((await technician()).may(Permission.seePasscodes), isFalse);

    // The owner and another manager can only be looked at.
    await app.tapText('أحمد');
    expect(find.text(strings.onlyOwnerChanges), findsOneWidget);
    expect(find.text(strings.saveChanges), findsNothing);
    expect(find.byType(EditableText), findsNothing);
    await app.tap(find.byTooltip(strings.signOut));
    await app.signInAs('أحمد', ownerPin);
    await app.openSettings(strings.staff);
    await app.tapText('ليث');
    await app.tapText(strings.permissionSeePasscodes);
    await app.tapText(strings.saveChanges);
    expect((await technician()).may(Permission.seePasscodes), isTrue);
  });

  testScreen('AC-6: a name that is taken, empty or too long is refused, and that of somebody suspended is free', Screen.phone, (app) async {
    late Employee samer;
    late Employee owner;
    await app.startWithShop(
      fill: (shop, by) async {
        owner = by;
        samer = await shop.addStaff(by, 'سامر');
      },
    );
    await app.signInAs('أحمد', ownerPin);
    await app.openSettings(strings.staff);
    await app.tapText(strings.addEmployee);
    expect(find.text(strings.employeeNameMissing), findsOneWidget);
    await app.type('employeeName', '   ');
    expect(find.text(strings.employeeNameMissing), findsOneWidget);
    await app.type('employeeName', 'سامر');
    expect(find.text(strings.roleMissing), findsOneWidget);
    await app.tapText(strings.roleSeller);
    for (final (name, message) in [
      ('سامر', strings.employeeNameTaken),
      (' سامر ', strings.employeeNameTaken),
      ('س' * 41, strings.employeeNameTooLong(count(40))),
    ]) {
      await app.type('employeeName', name);
      expect(find.text(message), findsOneWidget);
      await app.tapText(strings.addTheEmployee);
      expect(find.text(strings.temporaryPin), findsNothing);
      expect(await app.behind((people) async => (await people.watch().first).length), 2);
    }
    await app.type('employeeName', 'سامر');
    await app.behind((people) => people.suspend(by: owner, employee: samer.id));
    expect(find.text(strings.employeeNameTaken), findsNothing);
    await app.tapText(strings.addTheEmployee);
    expect(find.text(strings.temporaryPin), findsOneWidget);
  });

  testScreen('AC-7: suspended, and brought back with a new PIN', Screen.desktop, (app) async {
    await app.startWithShop(
      fill: (shop, owner) async {
        final samer = await shop.addStaff(owner, 'سامر');
        await shop.entries.issue(by: samer, description: 'شاحن', amount: const Money(1000, Currency.syp));
      },
    );
    await app.signInAs('أحمد', ownerPin);
    await app.openSettings(strings.staff);
    await app.tapText('سامر');
    await app.tapText(strings.suspendEmployee);
    await app.tapText(strings.back);
    expect(find.text(strings.chipSuspended), findsNothing, reason: 'the question was answered with back');
    await app.tapText(strings.suspendEmployee);
    await app.tapText(strings.suspendEmployee);
    expect(find.text(strings.chipSuspended), findsOneWidget);
    expect(find.byType(Switch), findsNothing);
    await app.tap(find.byTooltip(strings.back));
    expect(find.text(strings.suspendedStaff), findsOneWidget);
    await app.openEntries();
    expect(find.textContaining('سامر'), findsOneWidget);
    await app.tap(find.byTooltip(strings.signOut));
    expect(find.text('سامر'), findsNothing);

    await app.signIn();
    await app.openSettings(strings.staff);
    await app.tapText('سامر');
    await app.tapText(strings.bringBackEmployee);
    final pin = app.shownPin;
    await app.tapText(strings.done);
    expect(find.text(strings.suspendedStaff), findsNothing);
    await app.tap(find.byTooltip(strings.signOut));
    await app.signInAs('سامر');
    expect(find.text(strings.whoIsWorking), findsOneWidget, reason: 'the old PIN is refused');
    await app.signIn(pin);
    expect(find.text(strings.chooseOwnPin), findsOneWidget);
  });

  testScreen('typing in the middle of a name keeps its place', Screen.phone, (app) async {
    await app.startWithShop(fill: (shop, owner) => shop.addStaff(owner, 'سامر'));
    await app.signInAs('أحمد', ownerPin);
    await app.openSettings(strings.staff);
    await app.tapText('سامر');
    await app.type('employeeName', 'سام');
    const again = TextEditingValue(text: 'سامر', selection: TextSelection.collapsed(offset: 4));
    app.tester.testTextInput.updateEditingValue(again);
    await app.settle();
    expect(app.tester.widget<EditableText>(find.byType(EditableText)).controller.selection, again.selection);
  });

  testScreen('BR-12: a shop is not created with a name that is too long', Screen.phone, (app) async {
    await app.start();
    await app.open();
    await app.tapText(strings.createShop);
    await app.type('ownerName', 'ا' * 41);
    await app.tapText(strings.createShop);
    expect(find.text(strings.employeeNameTooLong('\u206640\u2069')), findsOneWidget);
  });
}
