import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'clock.dart';
import 'operation.dart';

/// The version of the exchange itself, not of what an operation holds.
const protocolVersion = 1;

/// The size a batch is cut at, before compression. About 200 KB of it is left after gzip (decision 0009).
const batchBytes = 600 * 1024;

/// The most a compressed message may unfold to. A batch may pass [batchBytes] by one operation.
const largestMessage = 8 * 1024 * 1024;

/// A message that does not have the agreed form.
final class MalformedMessage implements Exception {
  const MalformedMessage(this.reason);
  final String reason;

  @override
  String toString() => 'MalformedMessage: $reason';
}

Uint8List packMessage(Map<String, Object?> json) => Uint8List.fromList(gzip.encode(utf8.encode(jsonEncode(json))));

Map<String, Object?> unpackMessage(List<int> packed) {
  final plain = BytesBuilder(copy: false);
  try {
    final unfold = gzip.decoder.startChunkedConversion(
      _Limited((chunk) {
        if (plain.length + chunk.length > largestMessage) throw const MalformedMessage('unfolds to more than is allowed');
        plain.add(chunk);
      }),
    );
    for (var at = 0; at < packed.length; at += 4096) {
      unfold.add(packed.sublist(at, at + 4096 > packed.length ? packed.length : at + 4096));
    }
    unfold.close();
    return jsonDecode(utf8.decode(plain.takeBytes())) as Map<String, Object?>;
  } on MalformedMessage {
    rethrow;
  } on Object catch (error) {
    throw MalformedMessage('$error');
  }
}

final class _Limited extends ByteConversionSink {
  _Limited(this.onChunk);
  final void Function(List<int>) onChunk;

  @override
  void add(List<int> chunk) => onChunk(chunk);

  @override
  void close() {}
}

/// Takes from [operations] what fits in one batch: at least one, each whole.
List<Operation> cutBatch(Iterable<Operation> operations) {
  final batch = <Operation>[];
  var size = 0;
  for (final operation in operations) {
    size += operation.body.length + 250;
    if (batch.isNotEmpty && size > batchBytes) break;
    batch.add(operation);
  }
  return batch;
}

/// One request that carries both directions: what I have, and from where I lack yours (decision 0009).
final class ExchangeRequest {
  const ExchangeRequest({required this.operations, required this.after, this.wait = Duration.zero});

  factory ExchangeRequest.unpack(List<int> packed) {
    final json = unpackMessage(packed);
    try {
      return ExchangeRequest(
        operations: [for (final item in json['operations']! as List<Object?>) Operation.fromJson(item! as Map<String, Object?>)],
        after: json['after'] as int?,
        wait: Duration(seconds: json['wait']! as int),
      );
    } on Object catch (error) {
      throw MalformedMessage('$error');
    }
  }

  /// The operations the server lacks, in the order they were made.
  final List<Operation> operations;

  /// The position in the server's log that was read last. Null asks for nothing: the device has stopped taking in.
  final int? after;

  /// How long the server may keep the request when it has no news.
  final Duration wait;

  Uint8List pack() => packMessage({
    'operations': [for (final operation in operations) operation.toJson()],
    'after': after,
    'wait': wait.inSeconds,
  });
}

/// One entry of the server's log as it reaches a device.
sealed class LogEntry {
  const LogEntry(this.position, this.received);
  final int position;

  /// When the server received the operation, on its own clock that only grows.
  final Stamp received;
}

/// Somebody else's operation.
final class ForeignEntry extends LogEntry {
  const ForeignEntry(super.position, super.received, this.operation, {required this.afterRemoval});
  final Operation operation;

  /// Sent by a device after it had been removed from the shop (decision 0011).
  final bool afterRemoval;
}

/// The device's own operation: it has the content and learns only when it was received.
final class OwnEntry extends LogEntry {
  const OwnEntry(super.position, super.received, this.number);
  final int number;
}

/// Why the server took nothing from a request.
enum ExchangeRefusal {
  /// A number is missing before the first operation sent. The device sends again from the number after `have`.
  gap,

  /// The same number came with different content: two copies of one device exist. It has to join again as a new one.
  copiedDevice,
}

final class ExchangeReply {
  const ExchangeReply({
    required this.have,
    required this.serverTime,
    this.log = const [],
    this.toTheEnd = false,
    this.removed = false,
    this.refusal,
  });

  factory ExchangeReply.unpack(List<int> packed) {
    final json = unpackMessage(packed);
    try {
      return ExchangeReply(
        have: json['have']! as int,
        serverTime: DateTime.fromMillisecondsSinceEpoch(json['serverTime']! as int, isUtc: true),
        log: [for (final item in json['log']! as List<Object?>) _entry(item! as Map<String, Object?>)],
        toTheEnd: json['toTheEnd']! as bool,
        removed: json['removed']! as bool,
        refusal: switch (json['refusal']) {
          null => null,
          final Object name => ExchangeRefusal.values.byName(name as String),
        },
      );
    } on Object catch (error) {
      throw MalformedMessage('$error');
    }
  }

  static LogEntry _entry(Map<String, Object?> json) {
    final position = json['position']! as int;
    final received = Stamp(int.parse(json['received']! as String));
    final operation = json['operation'];
    if (operation == null) return OwnEntry(position, received, json['own']! as int);
    return ForeignEntry(
      position,
      received,
      Operation.fromJson(operation as Map<String, Object?>),
      afterRemoval: json['afterRemoval'] == true,
    );
  }

  /// The highest number of this device's operations the server holds.
  final int have;
  final DateTime serverTime;
  final List<LogEntry> log;

  /// Whether [log] ends where the server's log ends. Only then is the device up to date.
  final bool toTheEnd;

  /// The device was removed from the shop: it gets nothing, hands over what it still holds and erases its key.
  final bool removed;
  final ExchangeRefusal? refusal;

  Uint8List pack() => packMessage({
    'have': have,
    'serverTime': serverTime.millisecondsSinceEpoch,
    'log': [
      for (final entry in log)
        {
          'position': entry.position,
          'received': '${entry.received.value}',
          ...switch (entry) {
            OwnEntry(:final number) => {'own': number},
            ForeignEntry(:final operation, :final afterRemoval) => {
              'operation': operation.toJson(),
              if (afterRemoval) 'afterRemoval': true,
            },
          },
        },
    ],
    'toTheEnd': toTheEnd,
    'removed': removed,
    'refusal': refusal?.name,
  });
}
