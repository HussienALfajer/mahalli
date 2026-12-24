import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_data/src/operation_body.dart';
import 'package:mahalli_data/src/tables.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:mahalli_sync/mahalli_sync.dart';
import 'package:test/test.dart';

import 'support/support.dart';

const _staffRoles = [Role.branchManager, Role.seller, Role.technician, Role.accountant];

Future<int> _operations(TestDevice device) async => (await device.rows('SELECT count(*) AS n FROM operations')).single['n']! as int;

Future<List<Map<String, Object?>>> _audit(TestDevice device, String like) =>
    device.rows("SELECT employee, record, event, old_value, new_value FROM audit_log WHERE event LIKE '$like' ORDER BY made, id");

Future<void> _sync(List<TestDevice> devices) async {
  for (var round = 0; round < 2; round += 1) {
    for (final device in devices) {
      await device.shop.sync.run();
    }
  }
}

void main() {
  test('every permission and every switch has its column, and the owner is told about each permission', () {
    expect(syncedTables['employees']!.keys, containsAll([for (final permission in Permission.values) permission.key]));
    expect(staffFields, {'role', 'is_suspended', for (final permission in Permission.values) permission.key});
    const currency = {'rate_in_use', 'cash_rounding', 'show_old_pounds'};
    expect(changeableFields['shops'], {'name', for (final group in FeatureSwitch.values) group.key, ...currency});
  });

  test('AC-1: an employee starts with the usual permissions of the role, here and on another device', () async {
    final (_, [first, second]) = await shopOn(2);
    final added = [for (final role in _staffRoles) (await first.addStaff(role.key, role: role)).$1];
    await _sync([first, second]);
    for (final (i, role) in _staffRoles.indexed) {
      for (final device in [first, second]) {
        final employee = await device.staff(added[i].id);
        expect(employee.role, role);
        expect(employee.permissions, usualPermissions(role));
      }
    }
    expect((await second.staff(first.person.id)).permissions, Permission.values.toSet());
  });

  test('AC-2: a permission is switched for one employee alone, and the audit log says so once', () async {
    final (_, [device]) = await shopOn(1);
    final (seller, _) = await device.addStaff('سامر');
    final (other, _) = await device.addStaff('هبة');
    await device.shop.people.change(by: device.person, employee: seller.id, switches: {Permission.refund: true});
    expect((await device.staff(seller.id)).may(Permission.refund), isTrue);
    expect((await device.staff(other.id)).may(Permission.refund), isFalse);
    expect(await _audit(device, 'employee.permission.%'), [
      {
        'employee': device.person.id.bytes,
        'record': seller.id.bytes,
        'event': 'employee.permission.refund',
        'old_value': 'off',
        'new_value': 'on',
      },
    ]);

    // The same again changes nothing and leaves no record.
    final before = await _operations(device);
    await device.shop.people.change(by: device.person, employee: seller.id, name: ' سامر ', switches: {Permission.refund: true});
    expect(await _operations(device), before);
  });

  test('AC-3: another role sets all twelve again', () async {
    final (_, [device]) = await shopOn(1);
    final (seller, _) = await device.addStaff('سامر', switches: {Permission.refund: true});
    await device.shop.people.change(by: device.person, employee: seller.id, role: Role.accountant);
    expect((await device.staff(seller.id)).permissions, usualPermissions(Role.accountant));
  });

  test('AC-4: what the manager does not hold is off, until the owner switches it on', () async {
    final (_, [device]) = await shopOn(1);
    final (manager, _) = await device.addStaff('منى', role: Role.branchManager);
    final (technician, _) = await device.addStaff('ليث', role: Role.technician, by: manager);
    expect(technician.permissions, isEmpty);
    await device.shop.people.change(by: device.person, employee: technician.id, switches: {Permission.seePasscodes: true});
    expect((await device.staff(technician.id)).permissions, {Permission.seePasscodes});
  });

  test('AC-5: only what BR-6 and BR-7 allow is saved, and a refusal leaves no record', () async {
    final (_, [device]) = await shopOn(1);
    final people = device.shop.people;
    final actors = {
      Role.owner: device.person,
      for (final role in _staffRoles) role: (await device.addStaff('من ${role.key}', role: role)).$1,
    };
    var number = 0;
    var tried = 0;

    Future<void> expectAllowed(bool allowed, String what, Future<void> Function() action) async {
      tried += 1;
      final before = await _operations(device);
      Object? refused;
      try {
        await action();
      } on NotAllowed catch (error) {
        refused = error;
      }
      expect(refused == null, allowed, reason: what);
      expect(await _operations(device), allowed ? before + 1 : before, reason: what);
    }

    for (final MapEntry(key: actor, value: by) in actors.entries) {
      bool mayManage(Role target) => switch (actor) {
        Role.owner => target != Role.owner,
        Role.branchManager => const [Role.seller, Role.technician, Role.accountant].contains(target),
        _ => false,
      };
      bool maySwitch(Permission permission) =>
          actor == Role.owner ||
          actor == Role.branchManager && permission != Permission.seePasscodes && permission != Permission.exportData;

      for (final role in Role.values) {
        await expectAllowed(
          mayManage(role),
          '${actor.key} adds ${role.key}',
          () => people.add(by: by, name: 'ج ${number += 1}', role: role),
        );
      }
      for (final target in Role.values) {
        Future<RecordId> fresh() async =>
            target == Role.owner ? device.person.id : (await device.addStaff('ه ${number += 1}', role: target)).$1.id;
        final who = '${actor.key} on ${target.key}';
        Future<void> attempt(bool allowed, String what, Future<void> Function(RecordId id) action) async {
          final id = await fresh();
          await expectAllowed(allowed, '$who: $what', () => action(id));
        }

        await attempt(
          mayManage(target) || (actor == Role.owner && target == Role.owner),
          'name',
          (id) => people.change(by: by, employee: id, name: 'اسم ${number += 1}'),
        );
        for (final role in Role.values.where((role) => role != target)) {
          await attempt(mayManage(target) && mayManage(role), 'role ${role.key}', (id) => people.change(by: by, employee: id, role: role));
        }
        for (final permission in Permission.values) {
          await attempt(
            mayManage(target) && maySwitch(permission),
            permission.key,
            (id) => people.change(by: by, employee: id, switches: {permission: !usualPermissions(target).contains(permission)}),
          );
        }
        await attempt(mayManage(target), 'suspend', (id) => people.suspend(by: by, employee: id));
        await attempt(mayManage(target), 'temporary PIN', (id) => people.giveTemporaryPin(by: by, employee: id));
        if (target != Role.owner) {
          final id = await fresh();
          await people.suspend(by: device.person, employee: id);
          // Nothing of a suspended employee changes but that.
          await expectAllowed(false, '$who: suspended', () => people.change(by: by, employee: id, name: 'س ${number += 1}'));
          await expectAllowed(false, '$who: suspended', () => people.giveTemporaryPin(by: by, employee: id));
          await expectAllowed(mayManage(target), '$who: bring back', () => people.bringBack(by: by, employee: id));
        }
      }
      await expectAllowed(
        actor == Role.owner || actor == Role.branchManager,
        '${actor.key}: time of signing out',
        () => device.shop.setSignOutAfter(by: by, minutes: 10),
      );
    }
    final manager = actors[Role.branchManager]!;
    await expectAllowed(false, 'a manager and themselves', () => people.change(by: manager, employee: manager.id, name: 'أنا'));
    await expectAllowed(false, 'a manager and themselves', () => people.suspend(by: manager, employee: manager.id));

    // What a manager does not hold is refused together with what they may do as well, and nothing of it is saved.
    await expectAllowed(
      false,
      'a manager adds with a permission they lack',
      () => people.add(by: manager, name: 'خامس', role: Role.technician, switches: {Permission.seePasscodes: true}),
    );
    final (changed, _) = await device.addStaff('سادس');
    await expectAllowed(
      false,
      'a manager gives a role with a permission they lack',
      () => people.change(by: manager, employee: changed.id, role: Role.technician, switches: {Permission.seePasscodes: true}),
    );
    expect((await device.staff(changed.id)).role, Role.seller);

    // Somebody whose role was taken away may no longer, whatever their screen still says.
    await people.change(by: device.person, employee: manager.id, role: Role.seller);
    await expectAllowed(false, 'a former manager', () => people.add(by: manager, name: 'ثالث', role: Role.seller));
    await people.change(by: device.person, employee: manager.id, role: Role.branchManager);
    await people.suspend(by: device.person, employee: manager.id);
    await expectAllowed(false, 'a suspended manager', () => people.add(by: manager, name: 'ثالث', role: Role.seller));
    expect(tried, greaterThan(500));
  });

  test('AC-6: a name is there, short enough and not taken by somebody who works here', () async {
    final (_, [device]) = await shopOn(1);
    final (first, _) = await device.addStaff('سامر');
    final before = await _operations(device);
    for (final (name, problem) in [
      ('سامر', NameProblem.taken),
      (' سامر ', NameProblem.taken),
      ('', NameProblem.empty),
      ('س' * 41, NameProblem.tooLong),
    ]) {
      await expectLater(
        device.shop.people.add(by: device.person, name: name, role: Role.seller),
        throwsA(isA<NameRefused>().having((e) => e.problem, 'problem', problem)),
      );
    }
    expect(await _operations(device), before);
    await device.shop.people.suspend(by: device.person, employee: first.id);
    expect((await device.addStaff(' سامر ')).$1.name, 'سامر');
  });

  test('AC-7: a suspended employee cannot sign in, keeps their entries, and comes back with another PIN', () async {
    final (_, [device]) = await shopOn(1);
    final people = device.shop.people;
    final (seller, _) = await device.addStaff('سامر');
    await people.chooseOwnPin(by: seller, pin: '7315');
    await device.shop.entries.issue(by: seller, description: 'شاحن', amount: const Money(2500, Currency.syp));
    await people.suspend(by: device.person, employee: seller.id);
    expect(await people.signIn(seller.id, '7315'), isA<Suspended>());
    expect((await device.shop.entries.watch().first).single.issuer, 'سامر');

    final pin = await people.bringBack(by: device.person, employee: seller.id);
    if (pin != '7315') expect(await people.signIn(seller.id, '7315'), isA<WrongPin>());
    final result = await people.signIn(seller.id, pin);
    expect((result as SignedIn).employee.pinIsTemporary, isTrue);
  });

  test('AC-9: an own PIN replaces the temporary one, which it may not equal', () async {
    final (_, [device]) = await shopOn(1);
    final people = device.shop.people;
    final (seller, temporary) = await device.addStaff('سامر');
    await expectLater(people.chooseOwnPin(by: seller, pin: temporary), throwsArgumentError);
    await expectLater(people.chooseOwnPin(by: seller, pin: '1234'), throwsArgumentError);
    expect((await device.staff(seller.id)).pinIsTemporary, isTrue);
    await people.chooseOwnPin(by: seller, pin: temporary == '7315' ? '8462' : '7315');
    expect((await device.staff(seller.id)).pinIsTemporary, isFalse);
    expect(await people.signIn(seller.id, temporary), isA<WrongPin>());
    expect(await people.signIn(seller.id, temporary == '7315' ? '8462' : '7315'), isA<SignedIn>());
  });

  test('AC-11: wrong attempts while changing the PIN count together with those at the sign-in', () async {
    var time = DateTime.utc(2026, 12, 24, 8);
    final (_, [device]) = await shopOn(1, now: () => time);
    final people = device.shop.people;
    final (seller, _) = await device.addStaff('سامر');
    await people.chooseOwnPin(by: seller, pin: '7315');

    Future<void> tenTimes(Employee who, void Function(SignInResult last) check) async {
      for (var i = 1; i <= 10; i += 1) {
        final wrong = who.isOwner ? '000000' : '0000';
        final result = i.isOdd
            ? await people.signIn(who.id, wrong)
            : await people.changeOwnPin(by: who, present: wrong, pin: who.isOwner ? '739164' : '8462');
        if (i == 10) return check(result);
        expect(result, isA<WrongPin>().having((r) => r.failures, 'failures', i));
        if (i == 5) expect((result as WrongPin).wait, const Duration(seconds: 30));
        time = time.add((result as WrongPin).wait);
      }
    }

    await tenTimes(seller, (last) => expect(last, isA<PinStopped>()));
    expect((await device.staff(seller.id)).isStopped, isTrue);
    await expectLater(people.chooseOwnPin(by: seller, pin: '8462'), throwsA(isA<NotAllowed>()));
    final pin = await people.giveTemporaryPin(by: device.person, employee: seller.id);
    expect((await device.staff(seller.id)).isStopped, isFalse);
    expect(await people.signIn(seller.id, pin), isA<SignedIn>());

    await tenTimes(device.person, (last) => expect((last as WrongPin).wait, const Duration(minutes: 15)));
    expect((await device.staff(device.person.id)).isStopped, isFalse);
    time = time.add(const Duration(minutes: 15));
    expect(await people.changeOwnPin(by: device.person, present: ownerPin, pin: '739164'), isA<SignedIn>());
    expect(await people.signIn(device.person.id, '739164'), isA<SignedIn>());
  });

  test('AC-12: the time of signing out belongs to one work device and lasts', () async {
    final (_, [first, second]) = await shopOn(2);
    await first.shop.setSignOutAfter(by: first.person, minutes: 1);
    await _sync([first, second]);
    await first.restart();
    expect(await first.shop.watchSignOutAfter().first, 1);
    expect(await second.shop.watchSignOutAfter().first, 5);
    await expectLater(first.shop.setSignOutAfter(by: first.person, minutes: 7), throwsArgumentError);
  });

  test('AC-13: every event of BR-21 is there with who, whom, before and after', () async {
    final (_, [device]) = await shopOn(1);
    final people = device.shop.people;
    final owner = device.person;
    final (seller, _) = await device.addStaff('سامر');
    await people.chooseOwnPin(by: seller, pin: '7315');
    await people.changeOwnPin(by: seller, present: '7315', pin: '8462');
    await people.change(by: owner, employee: seller.id, name: 'سامر علي', role: Role.technician);
    await people.change(by: owner, employee: seller.id, switches: {Permission.exportData: true});
    await people.giveTemporaryPin(by: owner, employee: seller.id);
    await people.suspend(by: owner, employee: seller.id);
    await people.bringBack(by: owner, employee: seller.id);
    await device.shop.setSignOutAfter(by: owner, minutes: 15);

    final rows = await device.rows(
      "SELECT hex(employee) AS who, hex(record) AS whom, event, old_value, new_value FROM audit_log WHERE event <> 'shop.created'",
    );
    String hex(RecordId id) => '$id'.replaceAll('-', '').toUpperCase();
    final (o, s) = (hex(owner.id), hex(seller.id));
    expect(
      [for (final row in rows) row.values.join(' | ')],
      unorderedEquals([
        '$o | $s | employee.added | null | سامر',
        '$o | $s | employee.role | null | seller',
        '$s | $s | employee.pin_chosen | temporary | own',
        '$s | $s | employee.pin_chosen | own | own',
        '$o | $s | employee.renamed | سامر | سامر علي',
        '$o | $s | employee.role | seller | technician',
        '$o | $s | employee.permission.see_debts | on | off',
        '$o | $s | employee.permission.see_passcodes | off | on',
        '$o | $s | employee.permission.export_data | off | on',
        '$o | $s | employee.pin_given | own | temporary',
        '$o | $s | employee.suspended | working | suspended',
        '$o | $s | employee.brought_back | suspended | working',
        '$o | $s | employee.pin_given | temporary | temporary',
        '$o |  | device.sign_out_after | 5 | 15',
      ]),
    );
  });

  test('AC-20: switching a group off and on again changes no record', () async {
    final (_, [first, second]) = await shopOn(2);
    final (technician, _) = await first.addStaff('ليث', role: Role.technician);
    await first.shop.entries.issue(by: first.person, description: 'شاحن', amount: const Money(2500, Currency.syp));
    final shop = RecordId.fromBytes((await first.rows('SELECT id FROM shops')).single['id']! as List<int>);
    Future<void> set(FeatureSwitch group, int value) => first.shop.recorder.save(
      () async => OperationBody(kind: 'shop.feature', changes: [await first.shop.recorder.change('shops', shop, group.key, value)]),
    );
    Future<String> records() async => [
      for (final table in ['shops', 'employees', 'trial_entries', 'audit_log']) await first.rows('SELECT * FROM $table ORDER BY id'),
    ].toString();

    expect(await first.shop.watchFeatures().first, ShopFeatures.all);
    final before = await records();
    for (final group in FeatureSwitch.values) {
      await set(group, 0);
      await _sync([first, second]);
      expect((await second.shop.watchFeatures().first).has(group), isFalse);
      expect((await first.staff(technician.id)).may(Permission.seePasscodes), isTrue);
      await set(group, 1);
      expect(await first.shop.watchFeatures().first, ShopFeatures.all);
    }
    expect(await records(), before);
  });

  group('AC-24: two people who change the same employee without seeing each other', () {
    for (final managerIsLater in [true, false]) {
      test('end equal and the owner is told, ${managerIsLater ? 'the manager' : 'the owner'} last', () async {
        var time = DateTime.utc(2026, 12, 24, 8);
        final (_, [first, second]) = await shopOn(2, now: () => time);
        final (manager, _) = await first.addStaff('منى', role: Role.branchManager);
        final (seller, _) = await first.addStaff('سامر');
        await _sync([first, second]);

        Future<void> byOwner() => first.shop.people.change(by: first.person, employee: seller.id, switches: {Permission.refund: true});
        Future<void> byManager() => second.shop.people.change(by: manager, employee: seller.id, role: Role.accountant);
        for (final change in managerIsLater ? [byOwner, byManager] : [byManager, byOwner]) {
          time = time.add(const Duration(minutes: 1));
          await change();
        }
        await _sync(managerIsLater ? [first, second] : [second, first]);

        for (final device in [first, second]) {
          final now = await device.staff(seller.id);
          expect(now.role, Role.accountant);
          expect(now.permissions, {...usualPermissions(Role.accountant), if (!managerIsLater) Permission.refund});
          final [difference] = await device.shop.people.watchDifferences().first;
          expect(difference.employee, seller.id);
          expect((difference.what as PermissionField).permission, Permission.refund);
          expect((difference.earlier, difference.earlierBy), managerIsLater ? ('1', first.person.id) : ('0', manager.id));
          expect((difference.later, difference.laterBy), managerIsLater ? ('0', manager.id) : ('1', first.person.id));
        }

        // Somebody else changes something else: the owner still has to look.
        await second.shop.people.change(by: manager, employee: seller.id, switches: {Permission.seeCost: false});
        await _sync([first, second]);
        expect(await first.shop.people.watchDifferences().first, hasLength(1));
        await expectLater(second.shop.people.lookedAt(by: manager, employee: seller.id, seen: const []), throwsA(isA<NotAllowed>()));

        final seen = await first.shop.people.watchDifferences().first;
        await first.shop.people.lookedAt(by: first.person, employee: seller.id, seen: seen);
        await _sync([first, second]);
        for (final device in [first, second]) {
          expect(await device.shop.people.watchDifferences().first, isEmpty);
        }
        // And it does not come back with the next change of the value.
        await second.shop.people.change(by: manager, employee: seller.id, switches: {Permission.refund: managerIsLater});
        await _sync([first, second]);
        expect(await first.shop.people.watchDifferences().first, isEmpty);
      });
    }

    for (final managerIsLater in [true, false]) {
      test(
        'stay before the owner when the manager switches back and forth, ${managerIsLater ? 'the manager' : 'the owner'} last',
        () async {
          var time = DateTime.utc(2026, 12, 24, 8);
          final (_, [first, second]) = await shopOn(2, now: () => time);
          final (manager, _) = await first.addStaff('منى', role: Role.branchManager);
          final (seller, _) = await first.addStaff('سامر', role: Role.accountant);
          await _sync([first, second]);
          Future<void> switchIt(TestDevice device, Employee by, bool on) async {
            time = time.add(const Duration(minutes: 1));
            await device.shop.people.change(by: by, employee: seller.id, switches: {Permission.refund: on});
          }

          // Off is where it starts, so the manager needs two changes to disagree.
          Future<void> byOwner() => switchIt(first, first.person, true);
          Future<void> byManager() async {
            await switchIt(second, manager, true);
            await switchIt(second, manager, false);
          }

          await (managerIsLater ? byOwner : byManager)();
          await (managerIsLater ? byManager : byOwner)();
          await _sync([first, second]);
          expect(await first.shop.people.watchDifferences().first, hasLength(1));
          for (final on in [managerIsLater, !managerIsLater, managerIsLater]) {
            await switchIt(second, manager, on);
            await _sync([first, second]);
            for (final device in [first, second]) {
              final [difference] = await device.shop.people.watchDifferences().first;
              expect({difference.earlierBy, difference.laterBy}, {first.person.id, manager.id});
              expect(difference.earlier, isNot(difference.later));
              expect(difference.counting, on ? '1' : '0');
              expect((await device.staff(seller.id)).may(Permission.refund), on);
            }
          }
        },
      );
    }

    test('leave a difference that was not on the screen', () async {
      final (_, [first, second]) = await shopOn(2);
      final (manager, _) = await first.addStaff('منى', role: Role.branchManager);
      final (seller, _) = await first.addStaff('سامر');
      await _sync([first, second]);
      await second.shop.people.change(by: manager, employee: seller.id, role: Role.accountant);
      await first.shop.people.change(
        by: first.person,
        employee: seller.id,
        switches: {Permission.refund: true, Permission.adjustQuantity: true},
      );
      await _sync([first, second]);
      final [shown, other] = await first.shop.people.watchDifferences().first;
      await first.shop.people.lookedAt(by: first.person, employee: seller.id, seen: [shown]);
      expect((await first.shop.people.watchDifferences().first).single.id, other.id);
    });

    test('are no matter for the owner when both chose the same, not even after the next change', () async {
      final (_, [first, second]) = await shopOn(2);
      final (manager, _) = await first.addStaff('منى', role: Role.branchManager);
      final (seller, _) = await first.addStaff('سامر');
      await _sync([first, second]);
      await first.shop.people.change(by: first.person, employee: seller.id, switches: {Permission.refund: true});
      await second.shop.people.change(by: manager, employee: seller.id, switches: {Permission.refund: true});
      await _sync([first, second]);
      expect(await first.shop.people.watchDifferences().first, isEmpty);
      await second.shop.people.change(by: manager, employee: seller.id, switches: {Permission.refund: false});
      await _sync([first, second]);
      expect(await first.shop.people.watchDifferences().first, isEmpty);
    });

    test('are settled when the owner changes the value again', () async {
      final (_, [first, second]) = await shopOn(2);
      final (manager, _) = await first.addStaff('منى', role: Role.branchManager);
      final (seller, _) = await first.addStaff('سامر');
      await _sync([first, second]);
      await first.shop.people.change(by: first.person, employee: seller.id, role: Role.technician);
      await second.shop.people.suspend(by: manager, employee: seller.id);
      await second.shop.people.bringBack(by: manager, employee: seller.id);
      await first.shop.people.suspend(by: first.person, employee: seller.id);
      await _sync([first, second]);
      final [difference] = await second.shop.people.watchDifferences().first;
      expect(difference.what, isA<SuspensionField>());

      final isSuspended = (await first.staff(seller.id)).isSuspended;
      if (isSuspended) {
        await first.shop.people.bringBack(by: first.person, employee: seller.id);
      } else {
        await first.shop.people.suspend(by: first.person, employee: seller.id);
      }
      await _sync([first, second]);
      expect(await second.shop.people.watchDifferences().first, isEmpty);
    });
  });

  test('a temporary PIN given on one device and an own one chosen on another never mix', () async {
    final (_, [first, second]) = await shopOn(2);
    final (seller, _) = await first.addStaff('سامر');
    await _sync([first, second]);
    await second.shop.people.chooseOwnPin(by: seller, pin: '7315');
    final given = await first.shop.people.giveTemporaryPin(by: first.person, employee: seller.id);
    await _sync([first, second]);
    for (final device in [first, second]) {
      final isTemporary = (await device.staff(seller.id)).pinIsTemporary;
      expect(await device.shop.people.isPresentPin(seller.id, given), isTemporary || given == '7315');
      expect(await device.shop.people.isPresentPin(seller.id, '7315'), !isTemporary || given == '7315');
    }
  });

  test('BR-16: a temporary PIN does not become an own one, by whoever was signed in when it was given either', () async {
    final (_, [device]) = await shopOn(1);
    final (seller, _) = await device.addStaff('سامر');
    final temporary = await device.shop.people.giveTemporaryPin(by: device.person, employee: seller.id);
    await expectLater(device.shop.people.changeOwnPin(by: seller, present: temporary, pin: temporary), throwsA(isA<StillTemporary>()));
    expect((await device.staff(seller.id)).pinIsTemporary, isTrue);
    expect(await device.shop.people.changeOwnPin(by: seller, present: temporary, pin: '7315'), isA<SignedIn>());
    expect((await device.staff(seller.id)).pinIsTemporary, isFalse);
  });

  test('BR-14: closing the application during the tenth wrong attempt does not avoid the stop', () async {
    final (_, [device]) = await shopOn(1);
    final (seller, pin) = await device.addStaff('سامر');
    await device.shop.people.signIn(seller.id, '0000');
    // What is stored when the program ends while the tenth PIN is being checked, and the wait has passed.
    await device.shop.database.customStatement('UPDATE sign_in_attempts SET failures = 10, wait_until = NULL');
    expect(await device.shop.people.signIn(seller.id, pin), isA<PinStopped>());
    expect((await device.staff(seller.id)).isStopped, isTrue);
    expect(await _audit(device, 'sign_in.stopped'), hasLength(1));
  });

  test('BR-13: somebody who is suspended while their PIN is being checked does not get in', () async {
    final (_, [device]) = await shopOn(1);
    final secrets = device.secrets;
    await device.shop.close();
    final slow = DeviceStore(
      folder: device.folder,
      secrets: secrets,
      uptime: testUptime,
      pinCheck: const PinCheck(memory: 65536, passes: 4),
      inBackground: false,
    );
    final shop = ((await slow.open()) as ShopReady).shop;
    final pin = await shop.people.add(by: device.person, name: 'سامر', role: Role.seller);
    final seller = (await shop.people.watch().first).firstWhere((employee) => !employee.isOwner);
    final trying = shop.people.signIn(seller.id, pin);
    while (await shop.database.select(shop.database.signInAttempts).getSingleOrNull() == null) {}
    await shop.people.suspend(by: device.person, employee: seller.id);
    expect(await trying, isA<Suspended>());
    await shop.close();
    await device.restart();
  });

  test('BR-12: the name of the owner is held to the same length', () async {
    final server = TestServer();
    final device = TestDevice(server: server);
    addTearDown(() async {
      await device.dispose();
      server.dispose();
    });
    await expectLater(device.store.createShop(shopName: 'محل', ownerName: 'ا' * 41, ownerPin: ownerPin), throwsA(isA<NameRefused>()));
    await device.createShop();
  });
}
