import 'package:drift/drift.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:mahalli_sync/mahalli_sync.dart';

import 'database.dart';
import 'operation_body.dart';
import 'people.dart';
import 'recorder.dart';

/// The trivial record of the walking skeleton: a numbered document with one amount.
final class TrialEntry {
  const TrialEntry({
    required this.id,
    required this.number,
    required this.description,
    required this.amount,
    required this.date,
    required this.madeAt,
    required this.issuer,
    required this.isReversal,
    required this.isReversed,
  });

  final RecordId id;
  final DocumentNumber number;
  final String description;
  final Money amount;
  final BusinessDate date;
  final DateTime madeAt;
  final String issuer;
  final bool isReversal;
  final bool isReversed;
}

/// Somebody tried to cancel an entry that is a reversal or already has one.
final class CannotReverse implements Exception {
  const CannotReverse();
}

final class EntryBook {
  EntryBook({required this._db, required this._recorder, required this.series, required this.zone});

  final ShopDatabase _db;
  final Recorder _recorder;

  /// The letter of this device.
  final String series;
  final ShopTimeZone zone;

  Stream<List<TrialEntry>> watch() => _db.listEntries().watch().map(
    (rows) => [
      for (final row in rows)
        TrialEntry(
          id: row.id,
          number: DocumentNumber(row.series, row.counter),
          description: row.description,
          amount: Money(row.amount, Currency.of(row.currency)),
          date: BusinessDate.parse(row.businessDate),
          madeAt: DateTime.fromMicrosecondsSinceEpoch(row.madeAt, isUtc: true),
          issuer: row.issuer ?? '',
          isReversal: row.reverses != null,
          isReversed: row.isReversed,
        ),
    ],
  );

  /// Issues an entry with the next number of this device's series, and ends the draft it came from.
  Future<DocumentNumber> issue({required Employee by, required String description, required Money amount}) =>
      _issue(by, description, amount, null);

  /// Cancels an entry by a new one that copies its stored amount with the opposite sign and calculates nothing.
  Future<DocumentNumber> reverse({required Employee by, required RecordId entry}) async {
    final row = await (_db.select(_db.trialEntries)..where((e) => e.id.equalsValue(entry))).getSingle();
    return _issue(by, row.description, -Money(row.amount, Currency.of(row.currency)), entry);
  }

  Future<DocumentNumber> _issue(Employee by, String description, Money amount, RecordId? reverses) async {
    _recorder.clock.requireRight();
    late DocumentNumber number;
    await _recorder.save(
      () async {
        if (reverses != null) await _requireReversible(reverses);
        // The number is given inside the save, from the documents themselves: a save that fails leaves no gap.
        number = DocumentNumber(series, await _lastCounter() + 1);
        return OperationBody(
          kind: reverses == null ? 'trial_entry.issued' : 'trial_entry.reversed',
          by: by.id,
          rows: [
            NewRow('trial_entries', {
              'id': _recorder.ids.next(),
              'branch': by.branch,
              'series': number.series,
              'counter': number.counter,
              'description': description,
              'amount': amount.minor,
              'currency': amount.currency.code,
              'business_date': '${zone.dateOf(_recorder.clock.now())}',
              'issued_by': by.id,
              'reverses': reverses,
            }),
          ],
        );
      },
      andAlso: reverses == null ? () => saveDraft(by, null) : null,
    );
    return number;
  }

  /// Looked at inside the save, so that two quick taps cancel once.
  Future<void> _requireReversible(RecordId entry) async {
    final row = await (_db.select(_db.trialEntries)..where((e) => e.id.equalsValue(entry))).getSingle();
    final earlier = await (_db.select(_db.trialEntries)..where((e) => e.reverses.equalsValue(entry))).get();
    if (row.reverses != null || earlier.isNotEmpty) throw const CannotReverse();
  }

  Future<int> _lastCounter() async {
    final last = _db.trialEntries.counter.max();
    final query = _db.selectOnly(_db.trialEntries)
      ..addColumns([last])
      ..where(_db.trialEntries.series.equals(series));
    return (await query.getSingle()).read(last) ?? 0;
  }

  static const _draftKind = 'trial_entry';

  /// Keeps what somebody has typed so far. It is there after a sign-out or a power cut, for that person only.
  Future<void> saveDraft(Employee by, String? content) => content == null
      ? (_db.delete(_db.drafts)..where((d) => d.employee.equalsValue(by.id) & d.kind.equals(_draftKind))).go()
      : _db.into(_db.drafts).insertOnConflictUpdate(DraftRow(employee: by.id, kind: _draftKind, content: content));

  Future<String?> draft(Employee by) async => (await (_db.select(
    _db.drafts,
  )..where((d) => d.employee.equalsValue(by.id) & d.kind.equals(_draftKind))).getSingleOrNull())?.content;
}
