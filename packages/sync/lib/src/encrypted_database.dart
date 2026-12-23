import 'dart:math';
import 'dart:typed_data';

import 'package:sqlite3/sqlite3.dart';

/// The random key of one database file.
final class DatabaseKey {
  DatabaseKey(List<int> bytes) : bytes = Uint8List.fromList(bytes) {
    if (bytes.length != 32) throw ArgumentError('A database key has 32 bytes');
  }

  factory DatabaseKey.random() {
    final random = Random.secure();
    return DatabaseKey([for (var i = 0; i < 32; i += 1) random.nextInt(256)]);
  }

  factory DatabaseKey.parse(String hex) =>
      DatabaseKey([for (var i = 0; i + 1 < hex.length; i += 2) int.parse(hex.substring(i, i + 2), radix: 16)]);

  final Uint8List bytes;

  String get hex => [for (final byte in bytes) byte.toRadixString(16).padLeft(2, '0')].join();

  /// Never the key itself, so that it cannot reach a log by accident.
  @override
  String toString() => 'DatabaseKey(hidden)';
}

/// The key does not open the file: another key, or a file whose beginning is not a database of this product.
///
/// Never a file that is busy, damaged further on or out of reach. Whoever catches this may give the key up for lost.
final class CannotOpenDatabase implements Exception {
  const CannotOpenDatabase(this.reason);
  final String reason;

  @override
  String toString() => 'CannotOpenDatabase: $reason';
}

/// SQLITE_NOTADB, the answer to a wrong key, and to nothing that passes by itself.
const _notADatabase = 26;

/// The only function of the product that opens a database (decisions 0006 and 0010).
///
/// It sets the key and the settings every rule of storage relies on, and refuses to go on without encryption. A file that is
/// busy, such as while another copy of the application closes, is waited for up to five seconds, and this isolate with it.
Database openEncryptedDatabase(String path, DatabaseKey key) {
  final db = sqlite3.open(path);
  try {
    // Answers only in the encrypting build. An ordinary SQLite would ignore the key and write plain text.
    if (db.select('PRAGMA cipher').isEmpty) throw StateError('This build of SQLite does not encrypt');
    db.execute("PRAGMA key = 'raw:${key.hex}'");
    // Before the first read, which may already find the file busy.
    db.execute('PRAGMA busy_timeout = 5000');
    try {
      db.select('SELECT count(*) FROM sqlite_schema');
    } on SqliteException catch (error) {
      if (error.resultCode != _notADatabase) rethrow;
      throw const CannotOpenDatabase('the key does not fit this file');
    }
    db.execute('PRAGMA journal_mode = WAL');
    // FULL, not the usual NORMAL, which can lose the last sales in a power cut.
    db.execute('PRAGMA synchronous = FULL');
    db.execute('PRAGMA foreign_keys = ON');
    // Without this, INSERT OR REPLACE rewrites a row of an insert-only table and no trigger notices.
    db.execute('PRAGMA recursive_triggers = ON');
    return db;
  } on Object {
    db.close();
    rethrow;
  }
}
