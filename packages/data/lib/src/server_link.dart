import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:mahalli_sync/mahalli_sync.dart';

/// The server did not answer: no internet, or the server is off. Work goes on.
final class Unreachable implements Exception {
  const Unreachable(this.reason);
  final String reason;

  @override
  String toString() => 'Unreachable: $reason';
}

/// The server answered with something this version does not expect.
final class ServerProblem implements Exception {
  const ServerProblem(this.status, this.path);
  final int status;
  final String path;

  @override
  String toString() => 'ServerProblem: $path answered $status';
}

/// The caller stopped waiting for news, because it has something to send.
final class GaveUpWaiting implements Exception {
  const GaveUpWaiting();
}

/// The server does not know this device's token.
final class NotADevice implements Exception {
  const NotADevice();
}

final class JoinRefusedByServer implements Exception {
  const JoinRefusedByServer(this.reason);
  final JoinRefusal reason;

  @override
  String toString() => 'JoinRefusedByServer: ${reason.name}';
}

/// Reads the address of a server. The token and the shop's data travel over HTTPS; plain HTTP is accepted only when
/// the server runs on this very machine.
Uri? readServerAddress(String typed) {
  final text = typed.trim();
  final address = Uri.tryParse(text.contains('://') ? text : 'https://$text');
  if (address == null || address.host.isEmpty || address.userInfo.isNotEmpty) return null;
  final local = {'localhost', '127.0.0.1', '::1'}.contains(address.host);
  if (address.scheme != 'https' && !(address.scheme == 'http' && local)) return null;
  return Uri(scheme: address.scheme, host: address.host, port: address.hasPort ? address.port : null);
}

/// What a device asks of a server.
abstract interface class ServerLink {
  Future<({String token, String series})> join({required String code, required RecordId device, required bool bringsShop});

  /// The code for one more work device.
  Future<String> newJoiningCode(String token);
  Future<void> removeDevice(String token, RecordId device);

  /// Ends with [GaveUpWaiting] when [giveUp] completes before the answer. Nothing is lost by that: the position moves
  /// only after an answer was stored.
  Future<ExchangeReply> exchange(String token, ExchangeRequest request, {Future<void>? giveUp});
  void close();
}

final class HttpServerLink implements ServerLink {
  HttpServerLink(this.address) {
    _http.connectionTimeout = const Duration(seconds: 10);
  }

  final Uri address;
  final _http = HttpClient();

  @override
  Future<({String token, String series})> join({required String code, required RecordId device, required bool bringsShop}) async {
    final (status, body) = await _send('POST', 'join', json: {'code': code, 'device': '$device', 'bringsShop': bringsShop});
    final answer = _json(status, body, 'join', also: 403);
    if (status == 403) throw JoinRefusedByServer(JoinRefusal.values.byName(answer['refused']! as String));
    return (token: answer['token']! as String, series: answer['series']! as String);
  }

  @override
  Future<String> newJoiningCode(String token) async {
    final (status, body) = await _send('POST', 'codes', token: token, json: const {});
    return _json(status, body, 'codes')['code']! as String;
  }

  @override
  Future<void> removeDevice(String token, RecordId device) async {
    final (status, body) = await _send('POST', 'devices/remove', token: token, json: {'device': '$device'});
    _json(status, body, 'devices/remove');
  }

  @override
  Future<ExchangeReply> exchange(String token, ExchangeRequest request, {Future<void>? giveUp}) async {
    final (status, body) = await _send('POST', 'exchange', token: token, packed: request.pack(), wait: request.wait, giveUp: giveUp);
    if (status != 200) throw ServerProblem(status, 'exchange');
    return ExchangeReply.unpack(body);
  }

  Map<String, Object?> _json(int status, Uint8List body, String path, {int? also}) {
    if (status != 200 && status != also) throw ServerProblem(status, path);
    return jsonDecode(utf8.decode(body)) as Map<String, Object?>;
  }

  Future<(int, Uint8List)> _send(
    String method,
    String path, {
    String? token,
    Map<String, Object?>? json,
    Uint8List? packed,
    Duration wait = Duration.zero,
    Future<void>? giveUp,
  }) async {
    var gaveUp = false;
    try {
      final request = await _http.openUrl(method, address.replace(path: '/v$protocolVersion/$path'));
      if (token != null) request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      request.headers.contentType = packed == null ? ContentType.json : ContentType('application', 'gzip');
      final bytes = packed ?? utf8.encode(jsonEncode(json));
      request.contentLength = bytes.length;
      request.add(bytes);
      unawaited(
        giveUp?.then((_) {
          gaveUp = true;
          request.abort();
        }),
      );
      final response = await request.close().timeout(wait + const Duration(seconds: 30));
      final body = BytesBuilder(copy: false);
      await response.timeout(const Duration(seconds: 30)).forEach(body.add);
      if (response.statusCode == 401) throw const NotADevice();
      return (response.statusCode, body.takeBytes());
    } on IOException catch (error) {
      if (gaveUp) throw const GaveUpWaiting();
      throw Unreachable('$error');
    } on TimeoutException catch (error) {
      throw Unreachable('$error');
    }
  }

  @override
  void close() => _http.close(force: true);
}
