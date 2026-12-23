import 'package:mahalli_sync/mahalli_sync.dart';
import 'package:sqlite3/sqlite3.dart';

import 'vendor_file.dart';

/// What [ShopLog.append] did with a device's operations.
final class Appended {
  const Appended({required this.have, required this.added, this.refusal});

  /// The highest number of that device in the log.
  final int have;
  final int added;
  final ExchangeRefusal? refusal;
}

/// A page of the log for one device.
final class LogPage {
  const LogPage(this.entries, {required this.toTheEnd});
  final List<LogEntry> entries;
  final bool toTheEnd;
}

/// The log of one shop: every operation of every device, in the order the server received them. Insert-only.
final class ShopLog {
  ShopLog(this._db, {required this.now})
    : _clock = HybridClock(now: now, last: Stamp(_db.select('SELECT coalesce(max(received), 0) AS last FROM log').single['last'] as int));

  final Database _db;
  final DateTime Function() now;
  final HybridClock _clock;

  static const schemaVersion = 1;
  static const schema = '''
    CREATE TABLE log (
      position INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      device BLOB NOT NULL CHECK (length(device) = 16),
      number INTEGER NOT NULL CHECK (number > 0),
      format INTEGER NOT NULL,
      made INTEGER NOT NULL,
      made_at INTEGER NOT NULL,
      body TEXT NOT NULL,
      fingerprint TEXT NOT NULL,
      received INTEGER NOT NULL,
      after_removal INTEGER NOT NULL,
      UNIQUE (device, number)
    ) STRICT;
    CREATE TRIGGER log_no_update BEFORE UPDATE ON log BEGIN SELECT raise(ABORT, 'log is insert-only'); END;
    CREATE TRIGGER log_no_delete BEFORE DELETE ON log BEGIN SELECT raise(ABORT, 'log is insert-only'); END;
  ''';

  void close() => _db.close();

  /// Adds what is new, all or nothing. An operation that is already here counts once, however often it is sent.
  Appended append(DeviceIdentity from, List<Operation> operations) {
    _db.execute('BEGIN IMMEDIATE');
    try {
      var have = highestNumber(from.device);
      final before = have;
      ExchangeRefusal? refusal;
      for (final operation in operations) {
        if (operation.number <= have) {
          final stored = _db.select('SELECT fingerprint FROM log WHERE device = ? AND number = ?', [from.device.bytes, operation.number]);
          if (stored.single['fingerprint'] != operation.fingerprint) refusal = ExchangeRefusal.copiedDevice;
        } else if (operation.number > have + 1) {
          refusal = ExchangeRefusal.gap;
        } else {
          _db.execute(
            'INSERT INTO log (device, number, format, made, made_at, body, fingerprint, received, after_removal) '
            'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
            [
              from.device.bytes,
              operation.number,
              operation.format,
              operation.made.value,
              operation.madeAt.microsecondsSinceEpoch,
              operation.body,
              operation.fingerprint,
              _clock.tick().value,
              from.removed ? 1 : 0,
            ],
          );
          have = operation.number;
        }
        if (refusal != null) break;
      }
      _db.execute(refusal == null ? 'COMMIT' : 'ROLLBACK');
      return Appended(have: refusal == null ? have : before, added: refusal == null ? have - before : 0, refusal: refusal);
    } on Object {
      if (!_db.autocommit) _db.execute('ROLLBACK');
      rethrow;
    }
  }

  int highestNumber(RecordId device) =>
      _db.select('SELECT coalesce(max(number), 0) AS have FROM log WHERE device = ?', [device.bytes]).single['have'] as int;

  /// The next page after [position]. The device's own operations come back as receipts only.
  LogPage pageAfter(int position, RecordId reader) {
    final entries = <LogEntry>[];
    var size = 0;
    final rows = _db.prepare('SELECT * FROM log WHERE position > ? ORDER BY position');
    try {
      final cursor = rows.selectCursor([position]);
      while (cursor.moveNext()) {
        final row = cursor.current;
        final device = RecordId.fromBytes(row['device'] as List<int>);
        final own = device == reader;
        final body = row['body'] as String;
        size += own ? 60 : body.length + 250;
        if (entries.isNotEmpty && size > batchBytes) return LogPage(entries, toTheEnd: false);
        final at = row['position'] as int;
        final received = Stamp(row['received'] as int);
        entries.add(
          own
              ? OwnEntry(at, received, row['number'] as int)
              : ForeignEntry(
                  at,
                  received,
                  Operation(
                    device: device,
                    number: row['number'] as int,
                    format: row['format'] as int,
                    made: Stamp(row['made'] as int),
                    madeAt: DateTime.fromMicrosecondsSinceEpoch(row['made_at'] as int, isUtc: true),
                    body: body,
                    fingerprint: row['fingerprint'] as String,
                  ),
                  afterRemoval: row['after_removal'] == 1,
                ),
        );
      }
      return LogPage(entries, toTheEnd: true);
    } finally {
      rows.close();
    }
  }
}
