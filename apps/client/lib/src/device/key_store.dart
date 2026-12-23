import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mahalli_data/mahalli_data.dart';

/// The system key store: Android Keystore, and Windows data protection (decision 0006).
final class SystemKeyStore implements SecretStore {
  const SystemKeyStore({this.prefix = ''});

  /// Set by the end-to-end check, so that it never touches the keys of a real shop on this computer.
  final String prefix;

  // By default the package erases everything it holds when it fails to read once. Here that would erase the only key
  // of the shop's database, so an error stays an error.
  static const _storage = FlutterSecureStorage(aOptions: AndroidOptions(resetOnError: false));

  @override
  Future<String?> read(String name) => _storage.read(key: '$prefix$name');

  @override
  Future<void> write(String name, String value) => _storage.write(key: '$prefix$name', value: value);

  @override
  Future<void> delete(String name) => _storage.delete(key: '$prefix$name');
}
