import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// The short code a new work device joins with: once, and for 15 minutes (decision 0011).
///
/// Eight characters out of 31 are about 40 bits. The letters and digits that look alike are left out.
abstract final class JoiningCode {
  static const _characters = '23456789ABCDEFGHJKMNPQRSTUVWXYZ';
  static const length = 8;
  static const validFor = Duration(minutes: 15);

  static String make([Random? random]) {
    final source = random ?? Random.secure();
    return [for (var i = 0; i < length; i += 1) _characters[source.nextInt(_characters.length)]].join();
  }

  /// What a person typed or pasted, without the dash, spaces and small letters. Null when it cannot be a code.
  static String? read(String typed) {
    final code = typed.toUpperCase().replaceAll(RegExp('[^0-9A-Z]'), '');
    return code.length == length && code.split('').every(_characters.contains) ? code : null;
  }

  /// `K7QM-4XRD`
  static String show(String code) => '${code.substring(0, 4)}-${code.substring(4)}';
}

/// What a device proves itself with after it has joined. The server keeps only the fingerprint.
abstract final class DeviceToken {
  static String make([Random? random]) {
    final source = random ?? Random.secure();
    return base64Url.encode([for (var i = 0; i < 32; i += 1) source.nextInt(256)]).replaceAll('=', '');
  }
}

/// The form in which the server keeps codes and tokens.
String secretFingerprint(String secret) => sha256.convert(utf8.encode(secret)).toString();

/// Why a device could not join.
enum JoinRefusal {
  unknownCode,
  usedCode,
  expiredCode,

  /// The code opens a new shop, and this device has none to bring.
  codeIsForAFirstDevice,

  /// This device already holds a shop, and the code belongs to another one.
  deviceHasAShop,
}
