import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:mahalli_sync/mahalli_sync.dart';

import 'currency_book.dart';
import 'database.dart';
import 'operation_body.dart';
import 'people.dart';
import 'pin_check.dart';
import 'recorder.dart';
import 'server_link.dart';
import 'shop_clock.dart';
import 'shop_sync.dart';
import 'trial_entries.dart';

/// Where the device keeps its secrets: Android Keystore, or Windows data protection.
abstract interface class SecretStore {
  Future<String?> read(String name);
  Future<void> write(String name, String value);
  Future<void> delete(String name);
}

/// What was found when the application started.
sealed class Opening {
  const Opening();
}

/// Nothing yet: create a shop, or join one.
final class NoShop extends Opening {
  const NoShop();
}

final class ShopReady extends Opening {
  const ShopReady(this.shop);
  final Shop shop;
}

/// The shop removed this device, and its key was erased. The file is unreadable for good.
final class RemovedDevice extends Opening {
  const RemovedDevice();
}

/// The file is there and its key is not, or does not fit. Nothing is deleted.
final class KeyMissing extends Opening {
  const KeyMissing();
}

/// The one place on a device where a shop is created, joined, opened and erased.
final class DeviceStore {
  DeviceStore({
    required this.folder,
    required this.secrets,
    required this.uptime,
    this.deviceNow = DateTime.now,
    this.pinCheck = const PinCheck(),
    this.linkTo = HttpServerLink.new,
    this.inBackground = true,
  });

  final Directory folder;
  final SecretStore secrets;
  final DateTime Function() deviceNow;

  /// How long the device has been on, time asleep included.
  final Duration Function() uptime;
  final PinCheck pinCheck;
  final ServerLink Function(Uri address) linkTo;

  /// Whether the database works on an isolate of its own.
  final bool inBackground;

  static const _keyName = 'database_key';
  static const _tokenName = 'device_token';
  static const _joiningName = 'joining_device';
  static const _removedName = 'removed';

  File get _file => File('${folder.path}/shop.db');

  Future<Opening> open() async {
    if (await secrets.read(_removedName) != null) return const RemovedDevice();
    if (!_file.existsSync()) return const NoShop();
    final key = await secrets.read(_keyName);
    if (key == null) return const KeyMissing();
    final databaseKey = DatabaseKey.parse(key);
    try {
      // Any other problem is not about the key and is not hidden: a key called missing can be given up in [startAfresh].
      if (inBackground) {
        await ShopDatabase.prepareInBackground(_file.path, databaseKey);
      } else {
        ShopDatabase.prepare(_file.path, databaseKey);
      }
    } on CannotOpenDatabase {
      return const KeyMissing();
    }
    final db = await _openFile(databaseKey);
    final device = await db.select(db.thisDevice).getSingleOrNull();
    if (device == null) {
      // Creating the shop was interrupted before its first save, so the file holds nothing.
      await db.close();
      return const NoShop();
    }
    return ShopReady(await _start(db, device));
  }

  /// Creates a shop on this device, in local mode: nothing leaves it.
  Future<Shop> createShop({required String shopName, required String ownerName, required String ownerPin}) async {
    if (checkNewPin(ownerPin, PinOwner.owner) case final PinProblem problem) throw ArgumentError('PIN refused: ${problem.name}');
    if (checkEmployeeName(ownerName, others: const []) case final NameProblem problem) throw NameRefused(problem);
    await _requireEmpty();
    final check = await pinCheck.make(ownerPin);
    final db = await _newFile();
    final ids = IdMaker(now: deviceNow);
    final (branch, owner) = (ids.next(), ids.next());
    final device = ThisDeviceRow(
      device: ids.next(),
      series: Series.first,
      onlyRow: 1,
      clockCorrectionMs: 0,
      signOutAfterMinutes: 5,
      removed: 0,
    );
    final shop = await _start(db, device, isNew: true);
    await shop.recorder.save(
      () async => OperationBody(
        kind: 'shop.created',
        by: owner,
        rows: [
          NewRow('shops', {'id': ids.next(), 'name': shopName, 'time_zone': ShopTimeZone.damascus.name}),
          NewRow('branches', {'id': branch, 'name': shopName}),
          People.newEmployee(
            id: owner,
            branch: branch,
            name: ownerName.trim(),
            role: Role.owner,
            permissions: usualPermissions(Role.owner),
            pinCheck: check,
            pinIsTemporary: false,
          ),
          shop.recorder.audit(branch: branch, event: 'shop.created', employee: owner, newValue: shopName),
        ],
      ),
      andAlso: () => db.into(db.thisDevice).insert(device),
    );
    return shop;
  }

  /// Joins a shop that exists on other devices. Everything it holds arrives with the first exchanges.
  Future<Shop> joinShop({required Uri server, required String code}) async {
    await _requireEmpty();
    // Kept until the join has succeeded: if the answer is lost, the same device asks again with the same code.
    final kept = await secrets.read(_joiningName);
    final device = kept == null ? IdMaker(now: deviceNow).next() : RecordId.parse(kept);
    await secrets.write(_joiningName, '$device');
    final link = linkTo(server);
    final ({String token, String series}) joined;
    try {
      joined = await link.join(code: code, device: device, bringsShop: false);
    } finally {
      link.close();
    }
    await secrets.write(_tokenName, joined.token);
    final db = await _newFile();
    final row = ThisDeviceRow(
      onlyRow: 1,
      device: device,
      series: joined.series,
      server: '$server',
      clockCorrectionMs: 0,
      signOutAfterMinutes: 5,
      removed: 0,
    );
    await db.into(db.thisDevice).insert(row);
    await secrets.delete(_joiningName);
    return _start(db, row);
  }

  /// After a removal: makes the data unreadable for good by erasing its key.
  Future<void> erase(Shop shop) async {
    await secrets.write(_removedName, 'yes');
    await secrets.delete(_keyName);
    await secrets.delete(_tokenName);
    await shop.close();
  }

  /// Lets a removed device, or one whose key is gone, start again as a new device. The file a key may still turn up
  /// for is set aside and never deleted. Throws, and changes nothing, when it cannot tell at this moment.
  Future<void> startAfresh() async {
    switch (await open()) {
      case RemovedDevice():
        _deleteFile();
        await secrets.delete(_removedName);
      case KeyMissing():
        await secrets.delete(_keyName);
        await secrets.delete(_tokenName);
        final mark = deviceNow().millisecondsSinceEpoch;
        for (final suffix in _suffixes) {
          final file = File('${_file.path}$suffix');
          if (file.existsSync()) file.renameSync('${_file.path}.unreadable-$mark$suffix');
        }
      case NoShop():
        return;
      case ShopReady(:final shop):
        await shop.close();
        throw StateError('A shop that opens is never set aside');
    }
  }

  /// A device holds one shop, and what it holds is never overwritten: not even when its key is gone.
  Future<void> _requireEmpty() async {
    final found = await open();
    if (found case ShopReady(:final shop)) await shop.close();
    if (found is! NoShop) throw StateError('This device already holds a shop');
  }

  static const _suffixes = ['', '-wal', '-shm', ShopDatabase.copySuffix];

  Future<ShopDatabase> _newFile() async {
    _deleteFile();
    folder.createSync(recursive: true);
    final key = DatabaseKey.random();
    await secrets.write(_keyName, key.hex);
    return _openFile(key);
  }

  void _deleteFile() {
    for (final suffix in _suffixes) {
      final file = File('${_file.path}$suffix');
      if (file.existsSync()) file.deleteSync();
    }
  }

  Future<ShopDatabase> _openFile(DatabaseKey key) async {
    final db = inBackground ? await ShopDatabase.openInBackground(_file.path, key) : ShopDatabase.open(_file.path, key);
    try {
      await db.customSelect('SELECT 1').get();
      return db;
    } on Exception {
      await db.close();
      rethrow;
    }
  }

  Future<Shop> _start(ShopDatabase db, ThisDeviceRow device, {bool isNew = false}) async {
    final clock = ShopClock(
      deviceNow: deviceNow,
      uptime: uptime,
      correction: switch (device.clockCorrectedBootMs) {
        null => null,
        final int booted => (
          added: Duration(milliseconds: device.clockCorrectionMs),
          bootedAt: DateTime.fromMillisecondsSinceEpoch(booted, isUtc: true),
        ),
      },
    );
    final recorder = Recorder(
      db: db,
      device: device.device,
      clock: clock,
      ids: IdMaker(now: clock.now),
      latest: Stamp((await db.latestStamp().getSingle()) ?? 0),
    );
    if (await recorder.lastRecorded() case final DateTime last) clock.noteRecorded(last);
    final shop = Shop._(this, db, recorder, device.series, pinCheck);
    final server = device.server;
    final token = await secrets.read(_tokenName);
    if (server != null && token != null) await shop.sync.connect(linkTo(Uri.parse(server)), token);
    return shop;
  }
}

/// An open shop on this device.
final class Shop {
  Shop._(this._store, this._db, this.recorder, this.series, PinCheck pinCheck)
    : people = People(db: _db, recorder: recorder, pinCheck: pinCheck),
      entries = EntryBook(db: _db, recorder: recorder, series: series, zone: ShopTimeZone.damascus),
      sync = ShopSync(db: _db, recorder: recorder) {
    currency = CurrencyBook(db: _db, recorder: recorder, people: people, zone: zone);
  }

  final DeviceStore _store;
  final ShopDatabase _db;
  final Recorder recorder;
  final People people;
  final EntryBook entries;
  late final CurrencyBook currency;
  final ShopSync sync;

  /// The letter of this device's document numbers.
  final String series;

  ShopClock get clock => recorder.clock;
  ShopTimeZone get zone => entries.zone;

  /// For tests that look at the tables themselves.
  ShopDatabase get database => _db;

  /// The shop's name, null until the first exchange of a device that has just joined.
  Stream<String?> watchName() => _db.select(_db.shops).watch().map((rows) => rows.firstOrNull?.name);

  /// The address of the server this shop is connected to; null in local mode.
  Future<Uri?> server() async => switch ((await _db.select(_db.thisDevice).getSingle()).server) {
    null => null,
    final String address => Uri.parse(address),
  };

  /// What the shop has (decision 0015). Everything, until the first exchange of a device that has just joined.
  Stream<ShopFeatures> watchFeatures() => _db
      .select(_db.shops)
      .watch()
      .map(
        (rows) => switch (rows.firstOrNull) {
          null => ShopFeatures.all,
          final row => ShopFeatures({
            for (final group in FeatureSwitch.values)
              if (switch (group) {
                    FeatureSwitch.devices => row.devices,
                    FeatureSwitch.used => row.used,
                    FeatureSwitch.repair => row.repair,
                    FeatureSwitch.software => row.software,
                    FeatureSwitch.topup => row.topup,
                  } ==
                  1)
                group,
          }),
        },
      );

  /// After how many minutes without a touch this work device signs out.
  Stream<int> watchSignOutAfter() => _db.select(_db.thisDevice).watchSingle().map((row) => row.signOutAfterMinutes).distinct();

  /// Sets it for this work device only. The audit log of the shop says that it was done.
  Future<void> setSignOutAfter({required Employee by, required int minutes}) async {
    if (!signOutChoices.contains(minutes)) throw ArgumentError.value(minutes, 'minutes', 'Not one of the choices');
    await recorder.save(() async {
      final before = (await _db.select(_db.thisDevice).getSingle()).signOutAfterMinutes;
      if (!(await people.present(by)).managesStaff) throw const NotAllowed('the time of signing out');
      return OperationBody(
        kind: 'device.sign_out_after',
        by: by.id,
        rows: [
          recorder.audit(branch: by.branch, event: 'device.sign_out_after', employee: by.id, oldValue: '$before', newValue: '$minutes'),
        ],
      );
    }, andAlso: () => _db.update(_db.thisDevice).write(ThisDeviceCompanion(signOutAfterMinutes: Value(minutes))));
  }

  /// Moves a local shop to connected mode. Nothing is typed again: the exchange starts from operation 1.
  Future<void> connect({required Uri server, required String code}) async {
    final link = _store.linkTo(server);
    try {
      final joined = await link.join(code: code, device: recorder.device, bringsShop: true);
      await _store.secrets.write(DeviceStore._tokenName, joined.token);
      await _db.update(_db.thisDevice).write(ThisDeviceCompanion(server: Value('$server')));
      await sync.connect(link, joined.token);
      sync.retryNow();
    } on Object {
      link.close();
      rethrow;
    }
  }

  /// The code for one more work device, on the server this shop is connected to.
  Future<String> newJoiningCode() async {
    final address = await server();
    final token = await _store.secrets.read(DeviceStore._tokenName);
    if (address == null || token == null) throw StateError('A shop in local mode has no joining codes');
    final link = _store.linkTo(address);
    try {
      return await link.newJoiningCode(token);
    } finally {
      link.close();
    }
  }

  /// Somebody says what the right time is. The correction is kept and written to the audit log.
  Future<void> setRightTime({required Employee by, required DateTime right}) async {
    final before = clock.now();
    final correction = clock.correctionFor(right);
    final earlier = clock.correction;
    clock.correction = correction;
    try {
      await recorder.save(
        () async => OperationBody(
          kind: Recorder.clockSet,
          by: by.id,
          rows: [
            recorder.audit(
              branch: by.branch,
              event: Recorder.clockSet,
              employee: by.id,
              oldValue: before.toIso8601String(),
              newValue: clock.now().toIso8601String(),
            ),
          ],
        ),
        andAlso: () => _db
            .update(_db.thisDevice)
            .write(
              ThisDeviceCompanion(
                clockCorrectionMs: Value(correction?.added.inMilliseconds ?? 0),
                clockCorrectedBootMs: Value(correction?.bootedAt.millisecondsSinceEpoch),
              ),
            ),
      );
    } on Object {
      clock.correction = earlier;
      rethrow;
    }
    clock.lastRecorded = clock.now();
  }

  Future<void> close() async {
    await sync.close();
    await recorder.close();
    await _db.close();
  }
}
