import 'dart:async';

import 'package:drift/drift.dart';
import 'package:mahalli_sync/mahalli_sync.dart';

import 'applier.dart';
import 'database.dart';
import 'operation_body.dart';
import 'recorder.dart';
import 'server_link.dart';

/// Why this device no longer takes in operations. It keeps selling and sending.
enum SyncStop {
  /// Another device runs a newer version of the application.
  needsUpdate,

  /// An operation does not fit what is here.
  cannotApply,

  /// Two copies of this device's data exist, and the other one was here first. Nothing is sent either.
  copiedDevice,

  /// The server does not know this device.
  notADevice,
}

/// What the sync line shows.
final class SyncState {
  const SyncState({
    this.isConnected = false,
    this.isReachable = true,
    this.lastComplete,
    this.stop,
    this.isRemoved = false,
    this.isHandedOver = false,
  });

  /// False in local mode, where no server is involved.
  final bool isConnected;

  /// Whether the server answered the last time it was asked.
  final bool isReachable;

  /// When the server's log was last read to its end.
  final DateTime? lastComplete;
  final SyncStop? stop;

  /// The shop removed this device. Its screen is locked from the moment it learns that.
  final bool isRemoved;

  /// A removed device has sent everything it still held, so its key can be erased.
  final bool isHandedOver;

  SyncState _with({bool? isConnected, bool? isReachable, DateTime? lastComplete, SyncStop? stop, bool? isRemoved, bool? isHandedOver}) =>
      SyncState(
        isConnected: isConnected ?? this.isConnected,
        isReachable: isReachable ?? this.isReachable,
        lastComplete: lastComplete ?? this.lastComplete,
        stop: stop ?? this.stop,
        isRemoved: isRemoved ?? this.isRemoved,
        isHandedOver: isHandedOver ?? this.isHandedOver,
      );
}

/// The device's side of the exchange (decision 0009).
final class ShopSync {
  ShopSync({required ShopDatabase db, required this._recorder}) : _db = db, _applier = Applier(db);

  static const _server = 'server';

  final ShopDatabase _db;
  final Recorder _recorder;
  final Applier _applier;
  final _states = StreamController<SyncState>.broadcast();

  ServerLink? _link;
  String? _token;
  var _state = const SyncState();
  var _running = false;
  var _exchanging = false;
  int? _have;
  var _wake = Completer<void>();

  SyncState get state => _state;
  Stream<SyncState> get states => _states.stream;

  /// Prepares sync with a server. Until then the shop is in local mode.
  Future<void> connect(ServerLink link, String token) async {
    _link = link;
    _token = token;
    final peer = await _peer();
    final last = peer.lastCompleteAt;
    final removed = (await _db.select(_db.thisDevice).getSingle()).removed == 1;
    _tell(
      _state._with(
        isConnected: true,
        lastComplete: last == null ? null : DateTime.fromMillisecondsSinceEpoch(last, isUtc: true),
        isRemoved: removed,
      ),
    );
  }

  /// One round trip: sends what the server lacks and takes in what this device lacks. Returns whether there is more to
  /// do right away. While there is nothing to send, the server may hold the request for [wait] until it has news.
  Future<bool> exchange({Duration wait = Duration.zero}) async {
    if (_exchanging) throw StateError('One exchange at a time: two would take in the same operations');
    _exchanging = true;
    try {
      return await _exchange(wait);
    } on Unreachable {
      _tell(_state._with(isReachable: false));
      rethrow;
    } on NotADevice {
      _tell(_state._with(stop: SyncStop.notADevice));
      return false;
    } finally {
      _exchanging = false;
    }
  }

  Future<bool> _exchange(Duration wait) async {
    final link = _link;
    final token = _token;
    if (link == null || token == null || _state.isHandedOver) return false;
    if (_state.stop == SyncStop.copiedDevice || _state.stop == SyncStop.notADevice) return false;

    final batch = cutBatch(await _ownAfter(_have ??= await _highestReceipt()));
    final takesIn = _state.stop == null;
    final waits = batch.isEmpty && wait > Duration.zero;
    final reply = await link.exchange(
      token,
      ExchangeRequest(operations: batch, after: takesIn ? (await _peer()).readTo : null, wait: waits ? wait : Duration.zero),
      giveUp: waits ? _wake.future : null,
    );

    _recorder.clock.noteServerTime(reply.serverTime);
    _have = reply.have;
    if (reply.refusal == ExchangeRefusal.copiedDevice) {
      _tell(_state._with(stop: SyncStop.copiedDevice));
      return false;
    }
    final isAllSent = (await _ownAfter(reply.have, limit: 1)).isEmpty;
    if (reply.removed) {
      await _db.update(_db.thisDevice).write(const ThisDeviceCompanion(removed: Value(1)));
      _tell(_state._with(isReachable: true, isRemoved: true, isHandedOver: isAllSent));
      return !isAllSent;
    }
    if (takesIn) await _takeIn(reply);
    _tell(_state._with(isReachable: true));
    return !isAllSent || takesIn && _state.stop == null && !reply.toTheEnd;
  }

  /// Exchanges until both sides have everything.
  Future<void> run() async {
    while (await exchange()) {}
  }

  /// Keeps exchanging in the background: right after a save, and otherwise with a request that waits for news. The first
  /// request, and the first one after a failure, does not wait: until it is answered the device does not know whether the
  /// server is there, how much it has missed and what time it is.
  void start() {
    if (_running) return;
    _running = true;
    unawaited(_loop());
  }

  Future<void> _loop() async {
    final saves = _recorder.saved.listen((_) => _kick());
    const shortest = Duration(seconds: 2);
    const longest = Duration(minutes: 1);
    var pause = shortest;
    var isInTouch = false;
    while (_running) {
      _wake = Completer<void>();
      try {
        final more = await exchange(wait: isInTouch ? const Duration(seconds: 25) : Duration.zero);
        isInTouch = true;
        pause = shortest;
        if (!more && (_link == null || _state.stop != null || _state.isHandedOver)) await _rest(longest);
      } on GaveUpWaiting {
        continue;
      } on Exception catch (error) {
        // No connection, or a server that answers nonsense. Nothing is lost, and work goes on.
        if (!_running) break;
        isInTouch = false;
        if (error is! Unreachable) _tell(_state._with(isReachable: false));
        await _rest(pause);
        pause = pause * 2 > longest ? longest : pause * 2;
      }
    }
    await saves.cancel();
  }

  Future<void> _rest(Duration time) => _wake.future.timeout(time, onTimeout: () {});

  void _kick() {
    if (!_wake.isCompleted) _wake.complete();
  }

  /// Tries again now instead of at the end of the pause. After a stop too: what stopped it may have been put right since,
  /// and when it was not, the exchange stops again.
  void retryNow() {
    if (_state.stop != null) {
      _tell(
        SyncState(
          isConnected: _state.isConnected,
          isReachable: _state.isReachable,
          lastComplete: _state.lastComplete,
          isRemoved: _state.isRemoved,
          isHandedOver: _state.isHandedOver,
        ),
      );
    }
    _kick();
  }

  Future<void> close() async {
    _running = false;
    _kick();
    _link?.close();
    while (_exchanging) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    await _states.close();
  }

  /// Stores a page of the server's log. Whatever is wrong with one operation, those before it stay and none after it
  /// gets in.
  Future<void> _takeIn(ExchangeReply reply) async {
    SyncStop? stop;
    await _db.transaction(() async {
      var readTo = (await _peer()).readTo;
      for (final entry in reply.log) {
        try {
          await _db.transaction(() => _take(entry));
        } on CannotApply catch (problem) {
          stop = problem.isNewer ? SyncStop.needsUpdate : SyncStop.cannotApply;
          break;
        }
        readTo = entry.position;
      }
      final complete = stop == null && reply.toTheEnd;
      await _db
          .into(_db.peers)
          .insertOnConflictUpdate(
            PeersCompanion(
              name: const Value(_server),
              readTo: Value(readTo),
              lastCompleteAt: complete ? Value(_recorder.clock.now().millisecondsSinceEpoch) : const Value.absent(),
            ),
          );
    });
    if (stop != null) {
      _tell(_state._with(stop: stop));
    } else if (reply.toTheEnd) {
      _tell(_state._with(lastComplete: _recorder.clock.now()));
    }
  }

  Future<void> _take(LogEntry entry) async {
    switch (entry) {
      case OwnEntry(:final number, :final received):
        await _applier.receive(_recorder.device, number, received);
        _recorder.observe(received);
      case ForeignEntry(:final operation, :final received, :final afterRemoval):
        if (!operation.isIntact) throw const CannotApply('the content does not match its fingerprint');
        await _applier.applyOnce(operation);
        await _applier.receive(operation.device, operation.number, received, afterRemoval: afterRemoval);
        _recorder.observe(effectiveStamp(operation.made, received));
    }
  }

  Future<List<Operation>> _ownAfter(int number, {int limit = 500}) async {
    final query = _db.select(_db.operations)
      ..where((o) => o.device.equalsValue(_recorder.device) & o.number.isBiggerThanValue(number))
      ..orderBy([(o) => OrderingTerm.asc(o.number)])
      ..limit(limit);
    return [
      for (final row in await query.get())
        Operation(
          device: row.device,
          number: row.number,
          format: row.format,
          made: Stamp(row.made),
          madeAt: DateTime.fromMicrosecondsSinceEpoch(row.madeAt, isUtc: true),
          body: row.body,
          fingerprint: row.fingerprint,
        ),
    ];
  }

  Future<int> _highestReceipt() async {
    final highest = _db.receipts.number.max();
    final query = _db.selectOnly(_db.receipts)
      ..addColumns([highest])
      ..where(_db.receipts.device.equalsValue(_recorder.device));
    return (await query.getSingle()).read(highest) ?? 0;
  }

  Future<PeerRow> _peer() async =>
      await (_db.select(_db.peers)..where((p) => p.name.equals(_server))).getSingleOrNull() ?? const PeerRow(name: _server, readTo: 0);

  void _tell(SyncState state) {
    _state = state;
    if (!_states.isClosed) _states.add(state);
  }
}
