import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

import 'support.dart';

/// A program that is ended without a warning, as a power cut ends it.
final class Program {
  Program._(this.lines);

  /// Builds [target], a Dart file, into a program that needs no Dart, and returns its path. The tests do not use
  /// `dart run`: programs started that way at the same time share one folder of libraries and delete it for each other.
  static Future<String> build(String target) async {
    final folder = temporaryFolder('program');
    addTearDown(() => folder.deleteSync(recursive: true));
    final built = await Process.run(Platform.resolvedExecutable, ['build', 'cli', '--target', target, '--output', folder.path]);
    if (built.exitCode != 0) fail('$target was not built:\n${built.stdout}${built.stderr}');
    return Directory('${folder.path}/bundle/bin').listSync().single.path;
  }

  static Future<Program> start(String path, List<String> arguments) async {
    final process = await Process.start(path, arguments);
    unawaited(process.stderr.transform(utf8.decoder).forEach(printOnFailure));
    final program = Program._(process.stdout.transform(utf8.decoder).transform(const LineSplitter()).asBroadcastStream());
    final said = await program.lines.firstWhere((line) => line.contains('pid ')).timeout(const Duration(seconds: 60));
    program._pid = int.parse(said.split('pid ').last);
    return program;
  }

  final Stream<String> lines;
  late final int _pid;

  Future<String> line(String start) => lines.firstWhere((line) => line.startsWith(start)).timeout(const Duration(seconds: 60));

  Future<void> kill() async {
    expect(Process.killPid(_pid, ProcessSignal.sigkill), isTrue);
    await lines.drain<void>();
  }
}

/// A device whose secrets the worker program can read.
Future<void> shareSecrets(TestDevice device) async =>
    File('${device.folder.path}/secrets.json').writeAsStringSync(jsonEncode(device.secrets.values));

Future<void> expectWhole(TestDevice device) async {
  expect(await device.rows('PRAGMA integrity_check'), [
    {'integrity_check': 'ok'},
  ]);
  final own = 'device = (SELECT device FROM this_device)';
  final numbers = [for (final row in await device.rows('SELECT number FROM operations WHERE $own ORDER BY number')) row['number']! as int];
  expect(numbers, [for (var i = 1; i <= numbers.length; i += 1) i]);

  // Every entry has its operation, and every operation that issues one has its entry, in one unbroken series.
  final entries = await device.rows('SELECT operation, counter FROM trial_entries WHERE $own ORDER BY counter');
  final issuing = await device.rows("SELECT number FROM operations WHERE $own AND body LIKE '{\"kind\":\"trial_entry.%' ORDER BY number");
  expect([for (final entry in entries) entry['operation']], [for (final row in issuing) row['number']]);
  expect([for (final entry in entries) entry['counter']], [for (var i = 1; i <= entries.length; i += 1) i]);
}
