import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';
import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:test/test.dart';

import 'support/support.dart';

void main() {
  group('the PIN check', () {
    test('gives the values published for Argon2id', () async {
      // RFC 9106, section 5.3.
      const argon = DartArgon2id(parallelism: 4, memory: 32, iterations: 3, hashLength: 32);
      final key = await argon.deriveKey(
        secretKey: SecretKeyData(List.filled(32, 1)),
        nonce: List.filled(16, 2),
        optionalSecret: List.filled(8, 3),
        associatedData: List.filled(12, 4),
      );
      expect(
        [for (final byte in await key.extractBytes()) byte.toRadixString(16).padLeft(2, '0')].join(),
        '0d640df58d78766c08c037a34a8b53c9d01ef0452d75b65eb52520e96b01e659',
      );

      // The tests of the reference implementation, through the product's own code.
      const check = PinCheck();
      const known = {
        r'$argon2id$v=19$m=65536,t=2,p=1$c29tZXNhbHQ$CTFhFdXPJO1aFaMaO6Mm5c8y7cJHAph8ArZWb2GRPPc': true,
        r'$argon2id$v=19$m=256,t=2,p=1$c29tZXNhbHQ$nf65EOgLrQMR/uIPnA4rEsF5h7TKyQwu9U1bMCHGi/4': true,
        r'$argon2id$v=19$m=256,t=2,p=1$c29tZXNhbHQ$nf65EOgLrQMR/uIPnA4rEsF5h7TKyQwu9U1bMCHGi/8': false,
      };
      for (final MapEntry(key: value, value: fits) in known.entries) {
        expect(await check.matches('password', value), fits, reason: value);
      }
    });

    test('never makes the same value twice for one PIN', () async {
      expect(await quickPinCheck.make('4826'), isNot(await quickPinCheck.make('4826')));
    });
  });

  test('somebody added elsewhere signs in here with the network switched off', () async {
    final (_, [first, second]) = await shopOn(2);
    final employee = await first.shop.people.add(by: first.person, name: 'سامر', pinOwner: PinOwner.staff, pin: '4826');
    await first.shop.sync.run();
    await second.shop.sync.run();
    second.weather.isDown = true;
    await second.restart();
    final result = await second.shop.people.signIn(employee, '٤٨٢٦');
    expect(result, isA<SignedIn>().having((r) => r.employee.name, 'name', 'سامر'));
  });

  test('wrong attempts wait longer and longer, and a staff PIN stops everywhere until somebody sets a new one', () async {
    var time = DateTime.utc(2026, 12, 23, 8);
    final (_, [first, second]) = await shopOn(2, now: () => time);
    final employee = await first.shop.people.add(by: first.person, name: 'سامر', pinOwner: PinOwner.staff, pin: '4826');
    final waits = <int>[];
    SignInResult result;
    do {
      result = await first.shop.people.signIn(employee, '9999');
      if (result is WrongPin) waits.add(result.wait.inSeconds);
      if (result case WrongPin(:final wait) when wait > Duration.zero) {
        // Not even the right PIN is looked at, and closing the application changes nothing.
        await first.restart();
        expect(await first.shop.people.signIn(employee, '4826'), isA<MustWait>().having((r) => r.left, 'left', wait));
        time = time.subtract(const Duration(days: 1));
        expect(await first.shop.people.waitLeft(employee), wait, reason: 'a clock set back does not make the wait longer');
        time = time.add(const Duration(days: 1) + wait);
      }
    } while (result is! PinStopped);
    expect(waits, [0, 0, 0, 0, 30, 60, 120, 240, 480]);

    await first.shop.sync.run();
    await second.shop.sync.run();
    expect(await second.shop.people.signIn(employee, '4826'), isA<PinStopped>());
    await second.shop.people.setPin(by: second.person, employee: employee, pin: '7315');
    await second.shop.sync.run();
    await first.shop.sync.run();
    expect(await first.shop.people.signIn(employee, '7315'), isA<SignedIn>());
    final events = [for (final row in await second.rows('SELECT event FROM audit_log ORDER BY made')) row['event']];
    expect(events, containsAllInOrder(['sign_in.must_wait', 'sign_in.stopped', 'employee.pin_set']));
  });

  test('the right PIN sets the count back to zero', () async {
    final (_, [device]) = await shopOn(1);
    for (var i = 0; i < 4; i += 1) {
      await device.shop.people.signIn(device.person.id, '000000');
    }
    expect(await device.shop.people.signIn(device.person.id, ownerPin), isA<SignedIn>());
    expect(await device.shop.people.signIn(device.person.id, '000000'), isA<WrongPin>().having((r) => r.failures, 'failures', 1));
  });

  test('a draft belongs to its person and lasts until the entry is issued', () async {
    final (_, [device]) = await shopOn(1);
    final id = await device.shop.people.add(by: device.person, name: 'سامر', pinOwner: PinOwner.staff, pin: '4826');
    final other = (await device.shop.people.watch().first).firstWhere((employee) => employee.id == id);
    await device.shop.entries.saveDraft(device.person, 'نصف عملية');
    await device.restart();
    expect(await device.shop.entries.draft(device.person), 'نصف عملية');
    expect(await device.shop.entries.draft(other), isNull);
    await device.shop.entries.issue(by: device.person, description: 'شاحن', amount: const Money(1, Currency.syp));
    expect(await device.shop.entries.draft(device.person), isNull);
  });

  test('two quick taps cancel an entry once, and a cancellation cannot be cancelled', () async {
    final (_, [device]) = await shopOn(1);
    final entries = device.shop.entries;
    await entries.issue(by: device.person, description: 'شاحن', amount: const Money(2500, Currency.syp));
    final entry = (await entries.watch().first).single;
    final taps = [for (var i = 0; i < 2; i += 1) entries.reverse(by: device.person, entry: entry.id)];
    final results = await Future.wait([for (final tap in taps) tap.then<Object>((n) => n, onError: (Object e) => e)]);
    expect(results.whereType<CannotReverse>(), hasLength(1));
    final after = await entries.watch().first;
    expect([for (final e in after) e.amount.minor], [-2500, 2500]);
    expect(after.last.isReversed, isTrue);
    await expectLater(entries.reverse(by: device.person, entry: after.first.id), throwsA(isA<CannotReverse>()));
  });

  group('the clock', () {
    test('that jumped back stops issuing until somebody sets it, and the order of entries stays true', () async {
      var time = DateTime.utc(2026, 12, 23, 12);
      final (_, [device]) = await shopOn(1, now: () => time);
      Future<void> issue(int amount) =>
          device.shop.entries.issue(by: device.person, description: 'شاحن', amount: Money(amount, Currency.syp));
      await issue(1);
      time = DateTime.utc(2020, 1, 1);
      await expectLater(issue(2), throwsA(isA<WrongClock>().having((e) => e.problem, 'problem', ClockProblem.behindOwnRecords)));
      await device.restart();
      await expectLater(issue(2), throwsA(isA<WrongClock>()));

      await device.shop.setRightTime(by: device.person, right: DateTime.utc(2026, 12, 23, 12, 30));
      await issue(2);
      await device.restart();
      await issue(3);
      final entries = await device.shop.entries.watch().first;
      expect([for (final entry in entries) entry.amount.minor], [3, 2, 1]);
      expect({for (final entry in entries) '${entry.date}'}, {'2026-12-23'});
      expect(await device.rows("SELECT * FROM audit_log WHERE event = 'clock.set'"), hasLength(1));
    });

    test('that ran ahead can be set back, and what it recorded meanwhile is no longer a measure', () async {
      var time = DateTime.utc(2027, 5, 1);
      final (_, [device]) = await shopOn(1, now: () => time);
      Future<void> issue() => device.shop.entries.issue(by: device.person, description: 'شاحن', amount: const Money(1, Currency.syp));
      await issue();
      time = DateTime.utc(2026, 12, 23);
      await expectLater(issue(), throwsA(isA<WrongClock>()));
      await device.shop.setRightTime(by: device.person, right: time);
      await issue();
      await device.restart();
      await issue();
    });

    test('that differs from the server stops issuing', () async {
      final time = DateTime.utc(2026, 12, 23, 8);
      final (_, [_, device]) = await shopOn(2, now: () => time);
      device.now = () => time.add(const Duration(minutes: 6));
      await device.restart();
      await device.shop.sync.run();
      await expectLater(
        device.shop.entries.issue(by: device.person, description: 'شاحن', amount: const Money(1, Currency.syp)),
        throwsA(isA<WrongClock>().having((e) => e.problem, 'problem', ClockProblem.differsFromServer)),
      );
      await device.shop.setRightTime(by: device.person, right: device.shop.clock.serverTime!);
      await device.shop.entries.issue(by: device.person, description: 'شاحن', amount: const Money(1, Currency.syp));
    });

    test('that is changed while the server is away does not move the server\'s time', () async {
      var time = DateTime.utc(2026, 12, 23, 8);
      final (_, [_, device]) = await shopOn(2, now: () => time);
      Future<void> issue() => device.shop.entries.issue(by: device.person, description: 'شاحن', amount: const Money(1, Currency.syp));
      await issue();
      device.weather.isDown = true;
      for (final change in const [Duration(days: -30), Duration(days: 30)]) {
        device.now = () => time.add(change);
        time = time.add(const Duration(hours: 1));
        expect(device.shop.clock.serverTime, time);
        await expectLater(issue(), throwsA(isA<WrongClock>()));
      }
      await device.shop.setRightTime(by: device.person, right: device.shop.clock.serverTime!);
      expect(device.shop.clock.now(), time);
      await issue();
    });

    test('that somebody corrected is asked about again when the device changed it or was restarted', () async {
      var time = DateTime.utc(2026, 12, 23, 8);
      final (_, [device]) = await shopOn(1, now: () => time);
      Future<void> issue() => device.shop.entries.issue(by: device.person, description: 'شاحن', amount: const Money(1, Currency.syp));
      final asks = throwsA(isA<WrongClock>().having((e) => e.problem, 'problem', ClockProblem.correctionOutdated));

      // The battery was empty: the phone starts again in 2020, and the owner sets the time in the application.
      device.bootedAt = time;
      device.now = () => time.subtract(const Duration(days: 2500));
      await device.restart();
      await expectLater(issue(), throwsA(isA<WrongClock>()));
      await device.shop.setRightTime(by: device.person, right: time);
      await issue();
      time = time.add(const Duration(hours: 1));
      await device.restart();
      await issue();
      expect(device.shop.clock.now(), time);

      // The network tells the phone the time. The correction of seven years is not added to that.
      device.now = () => time;
      expect(device.shop.clock.now(), time);
      await expectLater(issue(), asks);
      await device.restart();
      await expectLater(issue(), asks);
      await device.shop.setRightTime(by: device.person, right: time);
      await issue();

      // Its own clock is right now, so a restart is nothing to ask about.
      device.bootedAt = time;
      await device.restart();
      await issue();

      // A clock that somebody corrected by three hours may be right or wrong after a restart.
      device.now = () => time.add(const Duration(hours: 3));
      await device.shop.setRightTime(by: device.person, right: time);
      time = time.add(const Duration(hours: 1));
      await issue();
      device.bootedAt = time;
      await device.restart();
      await expectLater(issue(), asks);
    });

    test('of a device in another time zone still gives the shop\'s date', () async {
      // 22:30 in UTC is already the next day in Damascus.
      for (final now in [DateTime.utc(2026, 12, 23, 22, 30), DateTime.utc(2026, 12, 23, 22, 30).toLocal()]) {
        final (_, [device]) = await shopOn(1, now: () => now);
        await device.shop.entries.issue(by: device.person, description: 'شاحن', amount: const Money(1, Currency.syp));
        expect('${(await device.shop.entries.watch().first).single.date}', '2026-12-24');
      }
    });
  });
}
