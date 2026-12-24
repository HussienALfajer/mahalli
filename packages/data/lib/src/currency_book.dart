import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:mahalli_sync/mahalli_sync.dart';

import 'database.dart';
import 'operation_body.dart';
import 'people.dart';
import 'recorder.dart';

/// A rate as somebody recorded it.
final class RecordedRate {
  const RecordedRate({required this.id, required this.rate, required this.at, required this.by});

  final RecordId id;
  final ExchangeRate rate;

  /// The moment it counts as made: not later than the server received it, so that a clock that ran ahead does not put a
  /// rate into tomorrow (S-002, BR-6).
  final DateTime at;

  /// The name of whoever recorded it.
  final String by;

  bool isOfToday(DateTime now, ShopTimeZone zone) => zone.dateOf(at) == zone.dateOf(now);
}

/// What the shop has decided about its two currencies, and the rates that count now.
final class ShopCurrency {
  const ShopCurrency({
    this.latest = const {},
    this.inUse = RateKind.market,
    required this.rounding,
    this.showsOldPounds = false,
    this.customerSees = const {},
  });

  /// The latest rate of each kind that has one.
  final Map<RateKind, RecordedRate> latest;

  /// Which kind turns a USD price into pounds.
  final RateKind inUse;
  final CashRounding rounding;
  final bool showsOldPounds;

  /// By branch.
  final Map<RecordId, CustomerSees> customerSees;

  RecordedRate? get rateInUse => latest[inUse];

  CustomerSees customerSeesIn(RecordId branch) => customerSees[branch] ?? CustomerSees.poundsOnly;

  /// The price in pounds at the rate in use, or null when there is none: it is then not priced, and never 0.
  PricedLine? price(UnitCost base, {int quantity = 1}) => priceLine(base, inUse: rateInUse?.rate, quantity: quantity);
}

/// These rates need a second look before they are saved. Nothing was saved.
final class RatesInDoubt implements Exception {
  const RatesInDoubt(this.doubts);
  final List<RateDoubt> doubts;

  @override
  String toString() => 'RatesInDoubt: ${[for (final doubt in doubts) doubt.entered]}';
}

/// A kind of rate without any rate cannot price anything. Nothing was saved.
final class NoRateYet implements Exception {
  const NoRateYet(this.kind);
  final RateKind kind;

  @override
  String toString() => 'NoRateYet: ${kind.name}';
}

/// The exchange rate and the settings of the currency (S-002). Every right is asked for inside the save.
final class CurrencyBook {
  CurrencyBook({required this._db, required this._recorder, required this._people, required this.zone});

  final ShopDatabase _db;
  final Recorder _recorder;
  final People _people;
  final ShopTimeZone zone;

  static const _pounds = Currency.syp;

  /// What counts now, always from one moment. Its first values, until the first exchange of a device that has just joined.
  Stream<ShopCurrency> watch() => _db
      .customSelect('SELECT 1', readsFrom: {_db.shops, _db.branches, _db.exchangeRates, _db.receipts, _db.employees})
      .watch()
      .asyncMap((_) => _db.transaction(_present));

  /// Every rate that was ever recorded, the newest first.
  Stream<List<RecordedRate>> watchHistory() => _db
      .listRates(currency: _pounds.code)
      .watch()
      .map(
        (rows) => [
          for (final row in rows)
            _recorded(row.id, row.kind, row.millionths, madeAt: row.madeAt, received: row.received, recorder: row.recorder),
        ],
      );

  /// Records one kind of rate or both, all or nothing. Rates that look wrong are saved only when their doubts are in
  /// [accepted]; otherwise [RatesInDoubt] says what to ask. A rate that arrived since then is a new doubt.
  Future<void> record({required Employee by, required List<ExchangeRate> rates, List<RateDoubt> accepted = const []}) async {
    if (rates.isEmpty || {for (final rate in rates) rate.kind}.length != rates.length || rates.any((rate) => !_isPossible(rate))) {
      throw ArgumentError.value(rates, 'rates', 'One possible rate of each kind at most');
    }
    _recorder.clock.requireRight();
    await _recorder.save(() async {
      if (!(await _rights(by)).recordsRates) throw const NotAllowed('recording a rate');
      final latest = await _latest();
      final doubts = [for (final rate in rates) ?doubtAbout(rate, latest: latest[rate.kind]?.rate)];
      if (doubts.any((doubt) => !accepted.contains(doubt))) throw RatesInDoubt(doubts);
      return _recording('exchange_rate.recorded', by, rates, latest);
    });
  }

  /// «The rate has not changed»: records the rate in use once more. It does so once a day at most, however often it is
  /// pressed, and says whether it did.
  Future<bool> confirm({required Employee by}) async {
    _recorder.clock.requireRight();
    try {
      await _recorder.save(() async {
        if (!(await _rights(by)).recordsRates) throw const NotAllowed('recording a rate');
        final present = await _present();
        final now = present.rateInUse;
        if (now == null || now.isOfToday(_recorder.clock.now(), zone)) throw const NothingToSave();
        return _recording('exchange_rate.confirmed', by, [now.rate], present.latest);
      });
      return true;
    } on NothingToSave {
      return false;
    }
  }

  Future<void> putInUse({required Employee by, required RateKind kind}) => _change(by, 'rate_in_use', (present) {
    if (present.latest[kind] == null) throw NoRateYet(kind);
    return (present.inUse.name, kind.name);
  });

  /// Changes the direction, the step or both. What is not named stays as it is.
  Future<void> changeRounding({required Employee by, RoundingDirection? direction, int? step}) {
    if (step != null && !CashRounding.steps.contains(step)) throw ArgumentError.value(step, 'step', 'Not one of the choices');
    return _change(
      by,
      'cash_rounding',
      (present) => (present.rounding.key, present.rounding.copyWith(direction: direction, step: step).key),
    );
  }

  Future<void> showOldPounds({required Employee by, required bool on}) =>
      _change(by, 'show_old_pounds', (present) => (present.showsOldPounds ? 1 : 0, on ? 1 : 0));

  /// For the branch of [by].
  Future<void> letCustomersSee({required Employee by, required CustomerSees sees}) =>
      _change(by, 'customer_sees', ofBranch: true, (present) => (present.customerSeesIn(by.branch).key, sees.key));

  /// Changes one setting of the shop, or of a branch, with its entry in the audit log. [values] says what it is and what
  /// it becomes.
  Future<void> _change(
    Employee by,
    String field,
    (Object before, Object after) Function(ShopCurrency present) values, {
    bool ofBranch = false,
  }) async {
    try {
      await _recorder.save(() async {
        if (!(await _rights(by)).changesSettings) throw NotAllowed('changing $field');
        final (before, after) = values(await _present());
        if (before == after) throw const NothingToSave();
        final record = ofBranch ? by.branch : (await _db.select(_db.shops).getSingle()).id;
        return OperationBody(
          kind: 'currency.$field',
          by: by.id,
          rows: [
            _recorder.audit(
              branch: by.branch,
              event: 'currency.$field',
              employee: by.id,
              record: record,
              oldValue: '$before',
              newValue: '$after',
            ),
          ],
          changes: [await _recorder.change(ofBranch ? 'branches' : 'shops', record, field, after)],
        );
      });
    } on NothingToSave {
      // It is as they want it already.
    }
  }

  /// The audit log keeps the rates as they are stored, in millionths.
  OperationBody _recording(String kind, Employee by, List<ExchangeRate> rates, Map<RateKind, RecordedRate> latest) => OperationBody(
    kind: kind,
    by: by.id,
    rows: [
      for (final (rate, id) in [for (final rate in rates) (rate, _recorder.ids.next())]) ...[
        NewRow('exchange_rates', {
          'id': id,
          'branch': by.branch,
          'kind': rate.kind.name,
          'currency': rate.currency.code,
          'millionths': rate.millionths,
          'recorded_by': by.id,
        }),
        _recorder.audit(
          branch: by.branch,
          event: 'exchange_rate.${rate.kind.name}',
          employee: by.id,
          record: id,
          oldValue: latest[rate.kind]?.rate.millionths.toString(),
          newValue: '${rate.millionths}',
        ),
      ],
    ],
  );

  /// What a person may type (BR-1), whoever calls: in pounds, not too large, and with at most two decimals.
  static bool _isPossible(ExchangeRate rate) =>
      rate.currency == _pounds &&
      BigInt.from(rate.millionths) <= BigInt.from(largestRate) * millionth &&
      BigInt.from(rate.millionths) % (millionth ~/ BigInt.from(100)) == BigInt.zero;

  Future<CurrencyRights> _rights(Employee by) async {
    final now = await _people.present(by);
    return CurrencyRights(now.role, now.permissions);
  }

  Future<ShopCurrency> _present() async {
    final shop = await _db.select(_db.shops).getSingleOrNull();
    final latest = await _latest();
    if (shop == null) return ShopCurrency(latest: latest, rounding: CashRounding(RoundingDirection.nearest, CashRounding.steps.first));
    return ShopCurrency(
      latest: latest,
      inUse: RateKind.of(shop.rateInUse),
      rounding: CashRounding.of(shop.cashRounding),
      showsOldPounds: shop.showOldPounds == 1,
      customerSees: {for (final branch in await _db.select(_db.branches).get()) branch.id: CustomerSees.of(branch.customerSees)},
    );
  }

  Future<Map<RateKind, RecordedRate>> _latest() async => {
    for (final kind in RateKind.values)
      if (await _db.latestRate(currency: _pounds.code, kind: kind.name).getSingleOrNull() case final row?)
        kind: _recorded(row.id, row.kind, row.millionths, madeAt: row.madeAt, received: row.received, recorder: row.recorder),
  };

  RecordedRate _recorded(
    RecordId id,
    String kind,
    int millionths, {
    required int madeAt,
    required int? received,
    required String? recorder,
  }) {
    final made = DateTime.fromMicrosecondsSinceEpoch(madeAt, isUtc: true);
    final arrived = received == null ? made : Stamp(received).time;
    return RecordedRate(
      id: id,
      rate: ExchangeRate(_pounds, millionths, RateKind.of(kind)),
      at: arrived.isBefore(made) ? arrived : made,
      by: recorder ?? '',
    );
  }
}
