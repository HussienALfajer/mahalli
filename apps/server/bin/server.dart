import 'dart:async';
import 'dart:io';

import 'package:mahalli_server/mahalli_server.dart';
import 'package:mahalli_sync/mahalli_sync.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;

const _usage = '''
Usage:
  server serve       --data <folder> --keys <folder> [--host 127.0.0.1] [--port 8080]
  server create-shop --data <folder> --keys <folder> --name <name>

The keys folder must be outside the data folder. The server speaks plain HTTP and listens on this machine only;
devices reach it over HTTPS through a proxy in front of it.
''';

Future<void> main(List<String> arguments) async {
  final options = <String, String>{};
  for (var i = 1; i + 1 < arguments.length; i += 2) {
    options[arguments[i]] = arguments[i + 1];
  }
  final command = arguments.firstOrNull;
  final (data, keys) = (options['--data'], options['--keys']);
  if (data == null || keys == null || !{'serve', 'create-shop'}.contains(command)) {
    stderr.write(_usage);
    exitCode = 64;
    return;
  }

  final storage = ServerStorage(data: Directory(data), keys: Directory(keys), now: DateTime.now);
  if (command == 'create-shop') {
    final name = options['--name'];
    if (name == null || name.trim().isEmpty) {
      stderr.write(_usage);
      exitCode = 64;
    } else {
      final code = storage.vendor.createShop(name.trim());
      stdout.writeln('Joining code of the first device, valid for ${JoiningCode.validFor.inMinutes} minutes: ${JoiningCode.show(code)}');
    }
    storage.close();
    return;
  }

  final service = SyncService(storage);
  final server = await shelf_io.serve(
    httpApi(service, log: stdout.writeln),
    options['--host'] ?? InternetAddress.loopbackIPv4.address,
    int.parse(options['--port'] ?? '8080'),
    poweredByHeader: null,
  );
  stdout.writeln('Listening on http://${server.address.host}:${server.port}, pid $pid');

  await _asked();
  service.releaseAll();
  await server.close(force: true);
  storage.close();
  exit(0);
}

/// Completes when somebody asks the program to stop.
Future<void> _asked() {
  final asked = Completer<void>();
  void stop(ProcessSignal _) => asked.isCompleted ? null : asked.complete();
  ProcessSignal.sigint.watch().listen(stop);
  if (!Platform.isWindows) ProcessSignal.sigterm.watch().listen(stop);
  return asked.future;
}
