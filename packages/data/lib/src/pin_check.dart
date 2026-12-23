import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';

/// Makes and tests the check value of a PIN with Argon2id, in plain Dart (decision 0011).
///
/// The value names its own settings, so they can be raised later without touching the PINs already set:
/// `$argon2id$v=19$m=19456,t=2,p=1$<salt>$<hash>`.
final class PinCheck {
  const PinCheck({this.memory = 19456, this.passes = 2});

  /// In KiB. The defaults are the first choice of the OWASP guidance.
  final int memory;
  final int passes;

  Future<String> make(String pin) async {
    final random = Random.secure();
    final salt = [for (var i = 0; i < 16; i += 1) random.nextInt(256)];
    final hash = await _hash(pin, salt, memory, passes);
    return '\$argon2id\$v=19\$m=$memory,t=$passes,p=1\$${_encode(salt)}\$${_encode(hash)}';
  }

  Future<bool> matches(String pin, String checkValue) async {
    final parts = RegExp(r'^\$argon2id\$v=19\$m=(\d+),t=(\d+),p=1\$([^$]+)\$([^$]+)$').firstMatch(checkValue);
    if (parts == null) throw const FormatException('Not a check value');
    final expected = _decode(parts.group(4)!);
    final hash = await _hash(pin, _decode(parts.group(3)!), int.parse(parts.group(1)!), int.parse(parts.group(2)!));
    var difference = hash.length ^ expected.length;
    for (var i = 0; i < hash.length && i < expected.length; i += 1) {
      difference |= hash[i] ^ expected[i];
    }
    return difference == 0;
  }

  /// On an isolate of its own: it takes a tenth of a second on a fast computer and much longer on a cheap phone.
  static Future<List<int>> _hash(String pin, List<int> salt, int memory, int passes) => Isolate.run(() async {
    final argon = DartArgon2id(parallelism: 1, memory: memory, iterations: passes, hashLength: 32, maxIsolates: 0);
    final key = await argon.deriveKey(secretKey: SecretKeyData(utf8.encode(pin)), nonce: salt);
    return key.extractBytes();
  });

  static String _encode(List<int> bytes) => base64.encode(bytes).replaceAll('=', '');
  static List<int> _decode(String text) => base64.decode(text.padRight((text.length + 3) ~/ 4 * 4, '='));
}
