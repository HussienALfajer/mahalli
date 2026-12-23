import 'package:mahalli_sync/mahalli_sync.dart';
import 'package:sqlite3/sqlite3.dart';

/// A device that proved itself with its token. Only [VendorFile.identify] makes one, so a shop is never chosen by the
/// content of a request.
final class DeviceIdentity {
  const DeviceIdentity._({required this.shop, required this.device, required this.series, required this.removed});
  final int shop;
  final RecordId device;
  final String series;
  final bool removed;
}

final class DeviceRecord {
  const DeviceRecord({required this.device, required this.series, required this.lastSeen, required this.removed});
  final RecordId device;
  final String series;
  final DateTime? lastSeen;
  final bool removed;
}

final class Joined {
  const Joined({required this.token, required this.series});
  final String token;
  final String series;
}

final class JoinRefused implements Exception {
  const JoinRefused(this.reason);
  final JoinRefusal reason;

  @override
  String toString() => 'JoinRefused: ${reason.name}';
}

/// The vendor's own small file: shops, devices, series letters and joining codes. It holds no shop data, and codes and
/// tokens only as fingerprints.
final class VendorFile {
  VendorFile(this._db, {required this.now});

  final Database _db;
  final DateTime Function() now;

  static const schemaVersion = 1;
  static const schema = '''
    CREATE TABLE shops (
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      created_at INTEGER NOT NULL
    ) STRICT;
    CREATE TABLE devices (
      id BLOB NOT NULL PRIMARY KEY CHECK (length(id) = 16),
      shop INTEGER NOT NULL REFERENCES shops (id),
      series TEXT NOT NULL,
      token TEXT NOT NULL UNIQUE,
      joined_at INTEGER NOT NULL,
      last_seen_at INTEGER,
      removed_at INTEGER,
      UNIQUE (shop, series)
    ) STRICT;
    CREATE TABLE codes (
      code TEXT NOT NULL PRIMARY KEY,
      shop INTEGER NOT NULL REFERENCES shops (id),
      opens_shop INTEGER NOT NULL,
      expires_at INTEGER NOT NULL,
      used_by BLOB
    ) STRICT;
  ''';

  void close() => _db.close();

  /// Creates a shop and the code its first device joins with.
  String createShop(String name) => _atomically(() {
    _db.execute('INSERT INTO shops (name, created_at) VALUES (?, ?)', [name, _millis]);
    return _newCode(_db.lastInsertRowId, opensShop: true);
  });

  /// A code for one more device of the shop that [identity] belongs to.
  String createCode(DeviceIdentity identity) => _atomically(() => _newCode(identity.shop, opensShop: false));

  String _newCode(int shop, {required bool opensShop}) {
    final code = JoiningCode.make();
    _db.execute('INSERT INTO codes (code, shop, opens_shop, expires_at) VALUES (?, ?, ?, ?)', [
      secretFingerprint(code),
      shop,
      opensShop ? 1 : 0,
      now().add(JoiningCode.validFor).millisecondsSinceEpoch,
    ]);
    return code;
  }

  /// Takes a device in. A code works for one device; the same device may repeat the request until its first exchange,
  /// because the answer that carried its token may have been lost on the way.
  Joined join({required String code, required RecordId device, required bool bringsShop}) => _atomically(() {
    final found = _db.select('SELECT * FROM codes WHERE code = ?', [secretFingerprint(code)]).firstOrNull;
    if (found == null) throw const JoinRefused(JoinRefusal.unknownCode);
    final shop = found['shop'] as int;
    final known = _db.select('SELECT * FROM devices WHERE id = ?', [device.bytes]).firstOrNull;
    final usedBy = found['used_by'] as List<int>?;
    final repeats = usedBy != null && RecordId.fromBytes(usedBy) == device && known != null && known['last_seen_at'] == null;
    if (usedBy != null && !repeats) throw const JoinRefused(JoinRefusal.usedCode);
    if (_millis > (found['expires_at'] as int)) throw const JoinRefused(JoinRefusal.expiredCode);

    final token = DeviceToken.make();
    if (repeats) {
      _db.execute('UPDATE devices SET token = ? WHERE id = ?', [secretFingerprint(token), device.bytes]);
      return Joined(token: token, series: known['series'] as String);
    }

    // The first device brings its shop with it, and every later one receives it.
    final opensShop = found['opens_shop'] == 1;
    if (opensShop && !bringsShop) throw const JoinRefused(JoinRefusal.codeIsForAFirstDevice);
    if (!opensShop && bringsShop || known != null) throw const JoinRefused(JoinRefusal.deviceHasAShop);

    var series = Series.first;
    final taken = {
      for (final row in _db.select('SELECT series FROM devices WHERE shop = ?', [shop])) row['series'] as String,
    };
    while (taken.contains(series)) {
      series = Series.after(series);
    }
    _db.execute('INSERT INTO devices (id, shop, series, token, joined_at) VALUES (?, ?, ?, ?, ?)', [
      device.bytes,
      shop,
      series,
      secretFingerprint(token),
      _millis,
    ]);
    _db.execute('UPDATE codes SET used_by = ? WHERE code = ?', [device.bytes, secretFingerprint(code)]);
    return Joined(token: token, series: series);
  });

  DeviceIdentity? identify(String token) {
    final row = _db.select('SELECT * FROM devices WHERE token = ?', [secretFingerprint(token)]).firstOrNull;
    if (row == null) return null;
    return DeviceIdentity._(
      shop: row['shop'] as int,
      device: RecordId.fromBytes(row['id'] as List<int>),
      series: row['series'] as String,
      removed: row['removed_at'] != null,
    );
  }

  void noteSeen(DeviceIdentity identity) =>
      _db.execute('UPDATE devices SET last_seen_at = ? WHERE id = ?', [_millis, identity.device.bytes]);

  List<DeviceRecord> devicesOf(DeviceIdentity identity) => [
    for (final row in _db.select('SELECT * FROM devices WHERE shop = ? ORDER BY joined_at, series', [identity.shop]))
      DeviceRecord(
        device: RecordId.fromBytes(row['id'] as List<int>),
        series: row['series'] as String,
        lastSeen: switch (row['last_seen_at']) {
          final int millis => DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true),
          _ => null,
        },
        removed: row['removed_at'] != null,
      ),
  ];

  /// Removes a device of the same shop. Returns false when the shop has no such device.
  bool remove(DeviceIdentity by, RecordId device) {
    _db.execute('UPDATE devices SET removed_at = coalesce(removed_at, ?) WHERE id = ? AND shop = ?', [_millis, device.bytes, by.shop]);
    return _db.updatedRows == 1;
  }

  int get _millis => now().millisecondsSinceEpoch;

  T _atomically<T>(T Function() work) {
    _db.execute('BEGIN IMMEDIATE');
    try {
      final result = work();
      _db.execute('COMMIT');
      return result;
    } on Object {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }
}
