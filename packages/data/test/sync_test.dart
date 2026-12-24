import 'dart:convert';
import 'dart:math';

import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_data/src/tables.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:mahalli_sync/mahalli_sync.dart';
import 'package:test/test.dart';

import 'support/support.dart';

const _shared = {
  'shops': 'id',
  'branches': 'id',
  'employees': 'id',
  'exchange_rates': 'id',
  'trial_entries': 'id',
  'audit_log': 'id',
  'settled_changes': 'id',
  'field_changes': 'id',
  'receipts': 'device, number',
};

/// Everything a device knows about the shop, in a form that can be compared.
Future<Map<String, String>> contentOf(TestDevice device, {Set<String> without = const {}}) async => {
  for (final MapEntry(key: table, value: order) in _shared.entries)
    if (!without.contains(table)) table: '${await device.rows('SELECT * FROM $table ORDER BY $order')}',
  'operations':
      '${await device.rows('SELECT device, number, format, made, made_at, body, fingerprint FROM operations ORDER BY device, number')}',
};

Future<DocumentNumber> issue(TestDevice device, int amount, {String description = 'شاحن', Currency currency = Currency.syp}) =>
    device.shop.entries.issue(by: device.person, description: description, amount: Money(amount, currency));

Future<List<TrialEntry>> entriesOf(TestDevice device) => device.shop.entries.watch().first;

Future<String> ownerNameOn(TestDevice device) async =>
    (await device.shop.people.watch().first).firstWhere((e) => e.id == device.person.id).name;

/// Exchanges in calm weather until nobody has news left.
Future<void> settleAll(List<TestDevice> devices) async {
  for (var round = 0; round < 2; round += 1) {
    for (final device in devices) {
      device.weather
        ..isDown = false
        ..lostRequests = 0
        ..lostAnswers = 0;
      await device.shop.sync.run();
    }
  }
}

/// Four devices of one shop do random things in bad weather with wrong clocks. Returns what is wrong at the end.
Future<List<String>> randomShop(int seed, {ExchangeReply Function(ExchangeReply reply, Random random)? without}) async {
  final random = Random(seed);
  var time = DateTime.utc(2026, 12, 23, 8);
  final offsets = [Duration.zero, const Duration(days: -40), const Duration(hours: 9), const Duration(minutes: -3)];
  final weather = [for (var i = 0; i < 4; i += 1) Weather(random: random)];
  final (server, devices) = await shopOn(4, now: () => time, weather: (i) => weather[i]);
  for (final (i, device) in devices.indexed) {
    device.now = () => time.add(offsets[i]);
    await device.restart();
    device.weather
      ..lostRequests = 0.2
      ..lostAnswers = 0.2
      ..repeats = 0.2;
    if (without != null) device.weather.tamper = (reply) => without(reply, random);
  }

  final (seller, _) = await devices.first.addStaff('سامر');
  await settleAll(devices);

  var issued = 0;
  var total = 0;
  var rates = 0;
  for (var step = 0; step < 160; step += 1) {
    time = time.add(Duration(seconds: random.nextInt(600)));
    final device = devices[random.nextInt(4)];
    switch (random.nextInt(10)) {
      case < 4:
        final amount = random.nextInt(1 << 32);
        try {
          await issue(device, amount);
        } on WrongClock {
          await device.shop.setRightTime(by: device.person, right: time);
          await issue(device, amount);
        }
        issued += 1;
        total += amount;
      case 5:
        const roles = [Role.branchManager, Role.seller, Role.technician, Role.accountant];
        await device.shop.people.change(by: device.person, employee: seller.id, role: roles[random.nextInt(4)]);
      case < 5:
        await device.shop.people.change(by: device.person, employee: device.person.id, name: 'أحمد $step');
      case 6 when step.isEven:
        await device.restart();
      case 7:
        device.weather.isDown = !device.weather.isDown;
      default:
        try {
          await device.shop.sync.run();
        } on Unreachable {
          // That is the weather.
        }
    }
    if (random.nextInt(4) == 0) {
      final other = devices[random.nextInt(4)];
      try {
        await other.rate(15000 + random.nextInt(2000), official: random.nextBool() ? 13000 + random.nextInt(1000) : null);
        rates += 1;
      } on WrongClock {
        // Refused, and nothing was recorded.
      }
      await other.shop.currency.changeRounding(
        by: other.person,
        direction: RoundingDirection.values[random.nextInt(4)],
        step: CashRounding.steps[random.nextInt(4)],
      );
    }
  }
  await settleAll(devices);

  final problems = <String>[];
  final first = await contentOf(devices.first);
  for (final (i, device) in devices.indexed) {
    if (device.shop.sync.state.stop case final SyncStop stop) problems.add('device $i stopped: ${stop.name}');
    final content = await contentOf(device);
    for (final table in content.keys) {
      if (content[table] != first[table]) problems.add('device $i differs in $table');
    }
    final entries = await entriesOf(device);
    if (entries.length != issued) problems.add('device $i has ${entries.length} entries of $issued');
    if (entries.fold(0, (sum, entry) => sum + entry.amount.minor) != total) problems.add('device $i has another total');
    final recorded = (await device.rows('SELECT DISTINCT device, operation FROM exchange_rates')).length;
    if (recorded != rates || rates == 0) problems.add('device $i has rates of $recorded saves, not of $rates');
    for (final letter in ['A', 'B', 'C', 'D']) {
      final counters = [
        for (final entry in entries)
          if (entry.number.series == letter) entry.number.counter,
      ]..sort();
      if (counters.indexed.any((at) => at.$2 != at.$1 + 1)) problems.add('series $letter on device $i: $counters');
    }
  }
  if (server.requestLog.any((line) => line.contains(' 500'))) problems.add('the server failed');
  return problems;
}

void main() {
  group('four devices, lost requests, lost answers, repeats, wrong clocks', () {
    for (var seed = 1; seed <= 6; seed += 1) {
      test('end up equal, with every entry once and no gap in a series (seed $seed)', () async {
        expect(await randomShop(seed), isEmpty);
      });
    }

    test('without the rule that an operation is never skipped, they do not', () async {
      ExchangeReply skipping(ExchangeReply reply, Random random) => _with(reply, [
        for (final entry in reply.log)
          if (entry is OwnEntry || random.nextInt(8) > 0) entry,
      ]);
      expect(await randomShop(1, without: skipping), isNotEmpty);
    });

    test('without the rule that a device learns when its own operations were received, they do not', () async {
      ExchangeReply silent(ExchangeReply reply, Random random) => _with(reply, [...reply.log.whereType<ForeignEntry>()]);
      expect(await randomShop(1, without: silent), isNotEmpty);
    });
  });

  test('a clock that runs ahead does not win for ever; without the server\'s stamp it would', () async {
    Future<String> lastName({required bool withStamp}) async {
      final time = DateTime.utc(2026, 12, 23, 8);
      final (_, [honest, ahead]) = await shopOn(2, now: () => time);
      final late = Stamp(time.add(const Duration(days: 900)).millisecondsSinceEpoch << 16);
      if (!withStamp) {
        for (final device in [honest, ahead]) {
          device.weather.tamper = (reply) => _with(reply, [
            for (final entry in reply.log)
              switch (entry) {
                OwnEntry() => OwnEntry(entry.position, late, entry.number),
                ForeignEntry() => ForeignEntry(entry.position, late, entry.operation, afterRemoval: entry.afterRemoval),
              },
          ]);
        }
      }
      ahead.now = () => time.add(const Duration(days: 400));
      await ahead.restart();
      honest.weather.isDown = true;
      await ahead.shop.people.change(by: ahead.person, employee: ahead.person.id, name: 'من جهاز ساعته متقدمة');
      await ahead.shop.sync.run();
      honest.now = () => time.add(const Duration(hours: 1));
      await honest.shop.people.change(by: honest.person, employee: honest.person.id, name: 'الاسم الأحدث');
      await settleAll([honest, ahead]);
      expect(await ownerNameOn(honest), await ownerNameOn(ahead));
      return ownerNameOn(honest);
    }

    expect(await lastName(withStamp: true), 'الاسم الأحدث');
    expect(await lastName(withStamp: false), 'من جهاز ساعته متقدمة');
  });

  test('an amount above 2^53 arrives as it was', () async {
    final (_, [first, second]) = await shopOn(2);
    const amount = 9007199254740993;
    await issue(first, amount, currency: Currency.usd);
    await settleAll([first, second]);
    expect((await entriesOf(second)).single.amount, const Money(amount, Currency.usd));
  });

  test('a filled local shop moves to connected mode with everything as it was', () async {
    final (server, [first]) = await shopOn(1);
    for (var i = 1; i <= 40; i += 1) {
      await issue(first, i * 1000, currency: i.isEven ? Currency.usd : Currency.syp);
    }
    await first.shop.entries.reverse(by: first.person, entry: (await entriesOf(first)).first.id);
    await first.addStaff('سامر');
    final before = await contentOf(first, without: {'receipts'});

    await first.connect();
    await first.shop.sync.run();
    expect(await contentOf(first, without: {'receipts'}), before);

    final second = TestDevice(server: server);
    addTearDown(second.dispose);
    await second.join(first);
    expect(await contentOf(second, without: {'receipts'}), before);
    expect(await issue(second, 5), const DocumentNumber('B', 1));
  });

  test('an operation from a newer version stops the intake with its message, and selling goes on', () async {
    final (_, [updated, old]) = await shopOn(2);
    old.weather.tamper = (reply) => _with(reply, [
      for (final entry in reply.log)
        if (entry is ForeignEntry)
          ForeignEntry(
            entry.position,
            entry.received,
            Operation.seal(
              device: entry.operation.device,
              number: entry.operation.number,
              format: bodyFormat + 1,
              made: entry.operation.made,
              madeAt: entry.operation.madeAt,
              body: '{"from":"the future"}',
            ),
            afterRemoval: entry.afterRemoval,
          )
        else
          entry,
    ]);
    await issue(updated, 100);
    await updated.shop.sync.run();
    await old.shop.sync.run();
    expect(old.shop.sync.state.stop, SyncStop.needsUpdate);

    await issue(old, 200);
    await old.shop.sync.run();
    await updated.shop.sync.run();
    expect([for (final entry in await entriesOf(updated)) entry.amount.minor], unorderedEquals([100, 200]));
    expect([for (final entry in await entriesOf(old)) entry.amount.minor], [200]);

    // After the update it reads on from where it stopped.
    old.weather.tamper = null;
    await old.restart();
    await settleAll([updated, old]);
    expect(await contentOf(old), await contentOf(updated));
  });

  test('a removed device hands over its unsent entries, gets nothing, and cannot open its database again', () async {
    final (server, [owner, lost]) = await shopOn(2);
    lost.weather.isDown = true;
    await issue(lost, 700);
    await issue(lost, 800);
    await owner.store.linkTo(TestServer.address).removeDevice(owner.secrets.values['device_token']!, lost.shop.recorder.device);
    await issue(owner, 100);
    await owner.shop.sync.run();

    lost.weather.isDown = false;
    await lost.shop.sync.run();
    expect(lost.shop.sync.state.isRemoved, isTrue);
    expect(lost.shop.sync.state.isHandedOver, isTrue);
    expect([for (final entry in await entriesOf(lost)) entry.amount.minor], unorderedEquals([700, 800]));

    await owner.shop.sync.run();
    expect([for (final entry in await entriesOf(owner)) entry.amount.minor], unorderedEquals([100, 700, 800]));
    expect(await owner.rows('SELECT number FROM receipts WHERE after_removal = 1'), hasLength(2));

    await lost.store.erase(lost.shop);
    expect(lost.secrets.values.keys, ['removed']);
    expect(await lost.store.open(), isA<RemovedDevice>());
    await lost.store.startAfresh();
    expect(await lost.store.open(), isA<NoShop>());
    expect(server.requestLog.where((line) => line.contains(' 500')), isEmpty);
  });

  test('news arrives by itself, and a save is sent right away', () async {
    final (_, devices) = await shopOn(2);
    final [first, second] = devices;
    for (final device in devices) {
      device.shop.sync.start();
    }
    final arrival = second.shop.entries.watch().firstWhere((entries) => entries.isNotEmpty);
    await issue(first, 100);
    expect((await arrival.timeout(const Duration(seconds: 10))).single.amount.minor, 100);
  });

  test('a start, and the return of the connection, say at once how things stand instead of waiting for news', () async {
    final (_, [device, other]) = await shopOn(2);
    await settleAll([device, other]);
    await device.restart();
    Future<SyncState> next(bool Function(SyncState state) isIt) =>
        device.shop.sync.states.firstWhere(isIt).timeout(const Duration(seconds: 12));

    final gone = next((state) => !state.isReachable);
    device.weather.isDown = true;
    device.shop.sync.start();
    await gone;

    final back = next((state) => state.isReachable);
    device.weather.isDown = false;
    device.shop.sync.retryNow();
    await back;
    await device.restart();

    final started = next((state) => state.isReachable);
    device.shop.sync.start();
    await started;
  });

  test('neither a PIN nor a secret gets into an operation, the server\'s files or its log', () async {
    final (server, [first, second]) = await shopOn(2);
    final (seller, temporary) = await first.addStaff('سامر');
    await first.shop.people.chooseOwnPin(by: seller, pin: '7315');
    await first.shop.people.changeOwnPin(by: seller, present: '7315', pin: '8462');
    await first.shop.people.signIn(seller.id, '9753');
    final given = await first.shop.people.giveTemporaryPin(by: first.person, employee: seller.id);
    await first.shop.people.suspend(by: first.person, employee: seller.id);
    final again = await first.shop.people.bringBack(by: first.person, employee: seller.id);
    final pins = [ownerPin, temporary, '7315', '8462', '9753', given, again];
    await settleAll([first, second]);
    final secrets = [...pins, ...first.secrets.values.values, ...second.secrets.values.values];
    for (final row in await second.rows('SELECT body FROM operations')) {
      final body = row['body']! as String;
      for (final secret in secrets) {
        // A PIN may turn up by chance inside an identifier or a hash; as a value of its own it may not.
        expect(jsonDecode(body).toString().split(RegExp(r'[^0-9A-Za-z_-]+')), isNot(contains(secret)));
      }
    }
    for (final line in server.requestLog) {
      for (final secret in secrets) {
        expect(line, isNot(contains(secret)));
      }
    }
  });
}

ExchangeReply _with(ExchangeReply reply, List<LogEntry> log) => ExchangeReply(
  have: reply.have,
  serverTime: reply.serverTime,
  log: log,
  toTheEnd: reply.toTheEnd,
  removed: reply.removed,
  refusal: reply.refusal,
);
