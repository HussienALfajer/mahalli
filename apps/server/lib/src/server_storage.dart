import 'dart:io';

import 'package:mahalli_sync/mahalli_sync.dart';
import 'package:sqlite3/sqlite3.dart';

import 'shop_log.dart';
import 'vendor_file.dart';

/// Opens the server's files. No other server code opens a database, and a shop's file is reached only with a
/// [DeviceIdentity], which only a verified token gives.
final class ServerStorage {
  ServerStorage({required this.data, required this.keys, required this.now}) {
    // As addresses, because Windows writes one folder with either slash and in any case.
    String folder(Directory directory) => directory.absolute.uri.normalizePath().path.toLowerCase();
    if (folder(keys).startsWith(folder(data))) {
      throw ArgumentError('The keys must not be kept in the data folder: whoever copies that folder must not get both');
    }
    data.createSync(recursive: true);
    keys.createSync(recursive: true);
  }

  final Directory data;
  final Directory keys;
  final DateTime Function() now;

  late final VendorFile vendor = VendorFile(_open('vendor', VendorFile.schema, VendorFile.schemaVersion), now: now);
  final _shops = <int, ShopLog>{};

  ShopLog shopOf(DeviceIdentity identity) => _shops.putIfAbsent(
    identity.shop,
    () => ShopLog(_open('shop-${identity.shop}', ShopLog.schema, ShopLog.schemaVersion), now: now),
  );

  void close() {
    vendor.close();
    for (final shop in _shops.values) {
      shop.close();
    }
    _shops.clear();
  }

  Database _open(String name, String schema, int version) {
    final file = File('${data.path}/$name.db');
    final db = openEncryptedDatabase(file.path, _keyOf(name, isNew: !file.existsSync()));
    final found = db.userVersion;
    if (found == 0) {
      db.execute('BEGIN');
      db.execute(schema);
      db.userVersion = version;
      db.execute('COMMIT');
    } else if (found != version) {
      db.close();
      throw StateError('${file.path} has schema version $found; this server reads version $version');
    }
    return db;
  }

  DatabaseKey _keyOf(String name, {required bool isNew}) {
    final file = File('${keys.path}/$name.key');
    if (file.existsSync()) return DatabaseKey.parse(file.readAsStringSync().trim());
    if (!isNew) throw StateError('The key of $name is missing from ${keys.path}; its data cannot be opened without it');
    final key = DatabaseKey.random();
    file.writeAsStringSync(key.hex, flush: true);
    return key;
  }
}
