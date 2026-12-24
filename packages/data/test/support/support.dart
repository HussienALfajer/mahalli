import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:mahalli_server/mahalli_server.dart';
import 'package:mahalli_sync/mahalli_sync.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

const ownerPin = '482751';

/// A folder for one test. Its files are gone when the test ends.
Directory temporaryFolder(String name) {
  // Every device of a test has its own file, so many databases at once are no mistake here.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return Directory.systemTemp.createTempSync('mahalli-$name-');
}

final _running = Stopwatch()..start();

/// Stands in for the time a device has been on, in tests that use the real time.
Duration testUptime() => _running.elapsed;

/// The real algorithm with small numbers, so that the tests do not spend their time on it.
const quickPinCheck = PinCheck(memory: 64, passes: 1);

final class MemorySecrets implements SecretStore {
  final values = <String, String>{};

  @override
  Future<String?> read(String name) async => values[name];
  @override
  Future<void> write(String name, String value) async => values[name] = value;
  @override
  Future<void> delete(String name) async => values.remove(name);
}

/// What can go wrong between a device and the server.
final class Weather {
  Weather({this.random, this.lostRequests = 0, this.lostAnswers = 0, this.repeats = 0});

  final Random? random;
  double lostRequests;
  double lostAnswers;
  double repeats;
  bool isDown = false;

  /// Changes an answer on its way: used to take a rule of sync away and see the tests notice.
  ExchangeReply Function(ExchangeReply reply)? tamper;

  bool _happens(double chance) => chance > 0 && random!.nextDouble() < chance;
}

/// The real server with its real files and its HTTP interface, called without a socket.
final class TestServer {
  TestServer({DateTime Function()? now}) : folder = temporaryFolder('server'), now = now ?? DateTime.now {
    start();
  }

  final Directory folder;
  final DateTime Function() now;
  final requestLog = <String>[];
  late ServerStorage storage;
  late SyncService service;
  late Handler api;

  static final address = Uri.parse('https://sync.test');

  void start() {
    storage = ServerStorage(data: Directory('${folder.path}/data'), keys: Directory('${folder.path}/keys'), now: now);
    service = SyncService(storage);
    api = httpApi(service, log: requestLog.add);
  }

  ServerLink link(Weather weather) => _HandlerLink(this, weather);

  void dispose() {
    storage.close();
    folder.deleteSync(recursive: true);
  }
}

final class _HandlerLink implements ServerLink {
  _HandlerLink(this._server, this._weather);

  final TestServer _server;
  final Weather _weather;

  Future<(int, List<int>)> _send(String method, String path, {String? token, required List<int> body}) async {
    Future<(int, List<int>)> once() async {
      final response = await _server.api(
        Request(
          method,
          TestServer.address.replace(path: '/v1/$path'),
          headers: {if (token != null) 'authorization': 'Bearer $token'},
          body: body,
        ),
      );
      return (response.statusCode, await response.read().expand((chunk) => chunk).toList());
    }

    if (_weather.isDown || _weather._happens(_weather.lostRequests)) throw const Unreachable('the request was lost');
    if (_weather._happens(_weather.repeats)) await once();
    final answer = await once();
    if (_weather._happens(_weather.lostAnswers)) throw const Unreachable('the answer was lost');
    return answer;
  }

  Future<Map<String, Object?>> _json(String path, Map<String, Object?> json, {String? token}) async {
    final (status, body) = await _send('POST', path, token: token, body: utf8.encode(jsonEncode(json)));
    final answer = jsonDecode(utf8.decode(body)) as Map<String, Object?>;
    if (answer['refused'] case final String reason) throw JoinRefusedByServer(JoinRefusal.values.byName(reason));
    if (status != 200) throw ServerProblem(status, path);
    return answer;
  }

  @override
  Future<({String token, String series})> join({required String code, required RecordId device, required bool bringsShop}) async {
    final answer = await _json('join', {'code': code, 'device': '$device', 'bringsShop': bringsShop});
    return (token: answer['token']! as String, series: answer['series']! as String);
  }

  @override
  Future<String> newJoiningCode(String token) async => (await _json('codes', const {}, token: token))['code']! as String;

  @override
  Future<void> removeDevice(String token, RecordId device) => _json('devices/remove', {'device': '$device'}, token: token);

  @override
  Future<ExchangeReply> exchange(String token, ExchangeRequest request, {Future<void>? giveUp}) async {
    final answer = _send('POST', 'exchange', token: token, body: request.pack());
    final (status, body) = await Future.any([answer, if (giveUp != null) giveUp.then((_) => throw const GaveUpWaiting())]);
    if (status != 200) throw ServerProblem(status, 'exchange');
    final reply = ExchangeReply.unpack(body);
    return _weather.tamper?.call(reply) ?? reply;
  }

  @override
  void close() {}
}

/// One work device: its folder, its key store, its clock and its connection.
final class TestDevice {
  TestDevice({required this.server, DateTime Function()? now, Weather? weather})
    : folder = temporaryFolder('device'),
      now = now ?? DateTime.now,
      weather = weather ?? Weather();

  final TestServer server;
  final Directory folder;
  final secrets = MemorySecrets();
  final Weather weather;
  DateTime Function() now;

  /// When it was turned on, in true time.
  DateTime bootedAt = DateTime.utc(2020);

  /// Off, so that a test sees what its own isolate does.
  var inBackground = false;
  Shop? _shop;
  late Employee person;

  Shop get shop => _shop!;

  DeviceStore get store => DeviceStore(
    folder: folder,
    secrets: secrets,
    deviceNow: () => now(),
    // The server's clock is the true time of a test; a device's own may be wrong.
    uptime: () => server.now().difference(bootedAt),
    pinCheck: quickPinCheck,
    linkTo: (_) => server.link(weather),
    inBackground: inBackground,
  );

  Future<void> createShop() async {
    _shop = await store.createShop(shopName: 'محل النور للموبايل', ownerName: 'أحمد', ownerPin: ownerPin);
    await _meet();
  }

  /// Brings the local shop to the server, as its first device.
  Future<void> connect() async => shop.connect(server: TestServer.address, code: server.storage.vendor.createShop('Al-Noor'));

  Future<void> join(TestDevice from) async {
    _shop = await store.joinShop(server: TestServer.address, code: await from.shop.newJoiningCode());
    await shop.sync.run();
    await _meet();
  }

  Future<void> _meet() async => person = (await shop.people.watch().first).firstWhere((employee) => employee.isOwner);

  /// Adds somebody, by the owner unless [by] says otherwise, and returns them with their temporary PIN.
  Future<(Employee, String)> addStaff(
    String name, {
    Role role = Role.seller,
    Map<Permission, bool> switches = const {},
    Employee? by,
  }) async {
    final before = {for (final employee in await shop.people.watch().first) employee.id};
    final pin = await shop.people.add(by: by ?? person, name: name, role: role, switches: switches);
    return ((await shop.people.watch().first).firstWhere((employee) => !before.contains(employee.id)), pin);
  }

  /// What this device knows about somebody at this moment.
  Future<Employee> staff(RecordId id) async => (await shop.people.watch().first).firstWhere((employee) => employee.id == id);

  Future<Opening> restart() async {
    await _shop?.close();
    _shop = null;
    final opening = await store.open();
    if (opening case ShopReady(:final shop)) _shop = shop;
    return opening;
  }

  Future<List<Map<String, Object?>>> rows(String sql) async => [for (final row in await shop.database.customSelect(sql).get()) row.data];

  Future<void> dispose() async {
    await _shop?.close();
    folder.deleteSync(recursive: true);
  }
}

/// A rate typed as so many piastres for 1 USD: 15750 is 157.50.
ExchangeRate rateOf(int piastres, [RateKind kind = RateKind.market]) => ExchangeRate(Currency.syp, piastres * 10000, kind);

extension Rates on TestDevice {
  /// Records a market rate, and an official one with it, and says yes to every question.
  Future<void> rate(int market, {int? official, Employee? by}) async {
    final rates = [rateOf(market), if (official != null) rateOf(official, RateKind.official)];
    try {
      await shop.currency.record(by: by ?? person, rates: rates);
    } on RatesInDoubt catch (asked) {
      await shop.currency.record(by: by ?? person, rates: rates, accepted: asked.doubts);
    }
  }
}

/// A shop on [count] devices, the first of which created it. Everything is closed when the test ends.
Future<(TestServer, List<TestDevice>)> shopOn(int count, {DateTime Function()? now, Weather Function(int index)? weather}) async {
  final server = TestServer(now: now);
  final devices = [for (var i = 0; i < count; i += 1) TestDevice(server: server, now: now, weather: weather?.call(i))];
  addTearDown(() async {
    for (final device in devices) {
      await device.dispose();
    }
    server.dispose();
  });
  await devices.first.createShop();
  if (count > 1) {
    await devices.first.connect();
    await devices.first.shop.sync.run();
    for (final device in devices.skip(1)) {
      await device.join(devices.first);
    }
  }
  return (server, devices);
}
