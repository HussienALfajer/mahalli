import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'clock.dart';
import 'record_id.dart';

/// One save on one device: a document with its lines, movements and entries travels and arrives whole (decision 0009).
///
/// This is its outside. [body] holds the results, and the server passes it on without reading it.
final class Operation {
  Operation({
    required this.device,
    required this.number,
    required this.format,
    required this.made,
    required this.madeAt,
    required this.body,
    required this.fingerprint,
  });

  /// Closes an operation: works out the fingerprint of everything else.
  factory Operation.seal({
    required RecordId device,
    required int number,
    required int format,
    required Stamp made,
    required DateTime madeAt,
    required String body,
  }) => Operation(
    device: device,
    number: number,
    format: format,
    made: made,
    madeAt: madeAt.toUtc(),
    body: body,
    fingerprint: _fingerprint(device, number, format, made, madeAt, body),
  );

  factory Operation.fromJson(Map<String, Object?> json) => Operation(
    device: RecordId.parse(json['device']! as String),
    number: json['number']! as int,
    format: json['format']! as int,
    made: Stamp(int.parse(json['made']! as String)),
    madeAt: DateTime.fromMicrosecondsSinceEpoch(int.parse(json['madeAt']! as String), isUtc: true),
    body: json['body']! as String,
    fingerprint: json['fingerprint']! as String,
  );

  final RecordId device;

  /// The device's running number, from 1 without a gap. It orders the operations of one device.
  final int number;

  /// The version of the body. A device that meets a newer one stops taking in operations and says so.
  final int format;
  final Stamp made;

  /// What the device's clock said, in UTC.
  final DateTime madeAt;
  final String body;

  /// SHA-256 of the rest, in hexadecimal.
  final String fingerprint;

  bool get isIntact => fingerprint == _fingerprint(device, number, format, made, madeAt, body);

  /// 64-bit numbers travel as text, because JSON promises exact whole numbers only up to 2^53.
  Map<String, Object?> toJson() => {
    'device': '$device',
    'number': number,
    'format': format,
    'made': '${made.value}',
    'madeAt': '${madeAt.microsecondsSinceEpoch}',
    'body': body,
    'fingerprint': fingerprint,
  };

  static String _fingerprint(RecordId device, int number, int format, Stamp made, DateTime madeAt, String body) =>
      sha256.convert(utf8.encode('$device\n$number\n$format\n${made.value}\n${madeAt.microsecondsSinceEpoch}\n$body')).toString();
}
