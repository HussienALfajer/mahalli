import 'dart:math';
import 'dart:typed_data';

/// A version 7 UUID (RFC 9562), made on the device that creates the record and stored as 16 bytes (decision 0008).
///
/// It is never shown to a user and never used to decide which event came first.
final class RecordId implements Comparable<RecordId> {
  RecordId._(this._hex);

  factory RecordId.fromBytes(List<int> bytes) {
    if (bytes.length != 16) throw FormatException('An identifier has 16 bytes, not ${bytes.length}');
    return RecordId._([for (final byte in bytes) (byte & 0xFF).toRadixString(16).padLeft(2, '0')].join());
  }

  factory RecordId.parse(String text) {
    final hex = text.replaceAll('-', '').toLowerCase();
    if (!RegExp(r'^[0-9a-f]{32}$').hasMatch(hex)) throw FormatException('Not an identifier', text);
    return RecordId._(hex);
  }

  final String _hex;

  Uint8List get bytes =>
      Uint8List.fromList([for (var i = 0; i < 32; i += 2) int.parse(_hex.substring(i, i + 2), radix: 16)]);

  @override
  int compareTo(RecordId other) => _hex.compareTo(other._hex);

  @override
  bool operator ==(Object other) => other is RecordId && other._hex == _hex;

  @override
  int get hashCode => _hex.hashCode;

  @override
  String toString() =>
      '${_hex.substring(0, 8)}-${_hex.substring(8, 12)}-${_hex.substring(12, 16)}-${_hex.substring(16, 20)}-${_hex.substring(20)}';
}

/// Makes identifiers. They stay unique when the clock is wrong, because 74 of their bits are random.
final class IdMaker {
  IdMaker({required this.now, Random? random}) : _random = random ?? Random.secure();

  final DateTime Function() now;
  final Random _random;

  RecordId next() {
    final bytes = Uint8List(16);
    for (var i = 6; i < 16; i += 1) {
      bytes[i] = _random.nextInt(256);
    }
    var millis = now().millisecondsSinceEpoch;
    for (var i = 5; i >= 0; i -= 1) {
      bytes[i] = millis & 0xFF;
      millis >>= 8;
    }
    bytes[6] = 0x70 | (bytes[6] & 0x0F);
    bytes[8] = 0x80 | (bytes[8] & 0x3F);
    return RecordId.fromBytes(bytes);
  }
}
