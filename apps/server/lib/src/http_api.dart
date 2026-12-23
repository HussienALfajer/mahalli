import 'dart:convert';
import 'dart:typed_data';

import 'package:mahalli_sync/mahalli_sync.dart';
import 'package:shelf/shelf.dart';

import 'sync_service.dart';
import 'vendor_file.dart';

/// The largest compressed request that is read. A batch is about 200 KB.
const _largestRequest = 2 * 1024 * 1024;

/// The server's HTTP interface. [log] gets one line for each request: method, path, status and time, and never a
/// header, a code or a body, because those carry secrets.
Handler httpApi(SyncService service, {void Function(String line)? log}) {
  final vendor = service.storage.vendor;

  Response json(int status, Map<String, Object?> body) =>
      Response(status, body: jsonEncode(body), headers: {'content-type': 'application/json; charset=utf-8'});

  Future<Map<String, Object?>> readJson(Request request) async {
    try {
      return jsonDecode(utf8.decode(await _read(request))) as Map<String, Object?>;
    } on MalformedMessage {
      rethrow;
    } on Object catch (error) {
      throw MalformedMessage('$error');
    }
  }

  T field<T>(Map<String, Object?> body, String name) =>
      body[name] is T ? body[name] as T : throw MalformedMessage('$name is missing or has another type');

  RecordId deviceIn(Map<String, Object?> body) {
    try {
      return RecordId.parse(field<String>(body, 'device'));
    } on FormatException catch (error) {
      throw MalformedMessage(error.message);
    }
  }

  Future<Response> join(Request request) async {
    final body = await readJson(request);
    final code = JoiningCode.read(field<String>(body, 'code'));
    if (code == null) return json(403, {'refused': JoinRefusal.unknownCode.name});
    try {
      final joined = vendor.join(code: code, device: deviceIn(body), bringsShop: field<bool>(body, 'bringsShop'));
      return json(200, {'token': joined.token, 'series': joined.series});
    } on JoinRefused catch (refused) {
      return json(403, {'refused': refused.reason.name});
    }
  }

  Future<Response> forDevice(Request request, DeviceIdentity identity) async {
    switch ((request.method, request.url.path)) {
      case ('POST', 'v$protocolVersion/exchange'):
        final reply = await service.exchange(identity, ExchangeRequest.unpack(await _read(request)));
        return Response.ok(reply.pack(), headers: {'content-type': 'application/gzip'});
      case (_, _) when identity.removed:
        return json(403, {'error': 'removed'});
      case ('POST', 'v$protocolVersion/codes'):
        return json(200, {'code': vendor.createCode(identity), 'validSeconds': JoiningCode.validFor.inSeconds});
      case ('GET', 'v$protocolVersion/devices'):
        return json(200, {
          'devices': [
            for (final device in vendor.devicesOf(identity))
              {
                'device': '${device.device}',
                'series': device.series,
                'lastSeen': device.lastSeen?.toIso8601String(),
                'removed': device.removed,
              },
          ],
        });
      case ('POST', 'v$protocolVersion/devices/remove'):
        final removed = service.remove(identity, deviceIn(await readJson(request)));
        return removed ? json(200, const {}) : json(404, {'error': 'no such device'});
      default:
        return json(404, {'error': 'not found'});
    }
  }

  Future<Response> route(Request request) async {
    try {
      if (request.method == 'POST' && request.url.path == 'v$protocolVersion/join') return await join(request);
      final header = request.headers['authorization'] ?? '';
      final identity = header.startsWith('Bearer ') ? vendor.identify(header.substring(7)) : null;
      if (identity == null) return json(401, {'error': 'not a device of any shop'});
      return await forDevice(request, identity);
    } on MalformedMessage catch (error) {
      return json(400, {'error': error.reason});
    } on BadOperation catch (error) {
      return json(400, {'error': error.reason});
    }
  }

  return (request) async {
    final watch = Stopwatch()..start();
    var status = 500;
    try {
      final response = await route(request);
      status = response.statusCode;
      return response;
    } finally {
      log?.call('${request.method} /${request.url.path} $status ${watch.elapsedMilliseconds} ms');
    }
  };
}

Future<Uint8List> _read(Request request) async {
  final bytes = BytesBuilder(copy: false);
  await for (final chunk in request.read()) {
    bytes.add(chunk);
    if (bytes.length > _largestRequest) throw const MalformedMessage('the request is too large');
  }
  return bytes.takeBytes();
}
