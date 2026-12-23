import 'dart:async';

import 'package:mahalli_sync/mahalli_sync.dart';

import 'server_storage.dart';
import 'vendor_file.dart';

/// The longest a device may keep a request waiting for news.
const longestWait = Duration(seconds: 30);

/// An operation of another device, or one whose content does not match its fingerprint.
final class BadOperation implements Exception {
  const BadOperation(this.reason);
  final String reason;

  @override
  String toString() => 'BadOperation: $reason';
}

/// What the server does, without HTTP.
final class SyncService {
  SyncService(this.storage);

  final ServerStorage storage;
  final _waiting = <int, Set<Completer<void>>>{};

  Future<ExchangeReply> exchange(DeviceIdentity identity, ExchangeRequest request) async {
    for (final operation in request.operations) {
      if (operation.device != identity.device) throw const BadOperation('an operation of another device');
      if (!operation.isIntact) throw const BadOperation('the content does not match its fingerprint');
    }
    final shop = storage.shopOf(identity);
    final appended = shop.append(identity, request.operations);
    storage.vendor.noteSeen(identity);
    if (appended.added > 0) _tell(identity.shop);
    if (identity.removed) {
      return ExchangeReply(have: appended.have, serverTime: storage.now(), removed: true, refusal: appended.refusal);
    }

    final after = request.after;
    if (after == null || appended.refusal != null) {
      return ExchangeReply(have: appended.have, serverTime: storage.now(), refusal: appended.refusal);
    }
    var page = shop.pageAfter(after, identity.device);
    if (page.entries.isEmpty && request.wait > Duration.zero) {
      await _news(identity.shop, request.wait);
      page = shop.pageAfter(after, identity.device);
    }
    return ExchangeReply(have: appended.have, serverTime: storage.now(), log: page.entries, toTheEnd: page.toTheEnd);
  }

  bool remove(DeviceIdentity by, RecordId device) {
    final removed = storage.vendor.remove(by, device);
    // A device that is waiting for news asks again and learns that it was removed.
    if (removed) _tell(by.shop);
    return removed;
  }

  /// Lets every waiting request go, so that the server can stop.
  void releaseAll() => _waiting.keys.toList().forEach(_tell);

  Future<void> _news(int shop, Duration wait) async {
    final news = Completer<void>();
    final waiting = _waiting.putIfAbsent(shop, () => {})..add(news);
    final timer = Timer(wait > longestWait ? longestWait : wait, () {
      if (!news.isCompleted) news.complete();
    });
    await news.future;
    timer.cancel();
    waiting.remove(news);
  }

  void _tell(int shop) {
    for (final waiting in {...?_waiting[shop]}) {
      if (!waiting.isCompleted) waiting.complete();
    }
  }
}
