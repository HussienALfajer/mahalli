import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:mahalli_data/mahalli_data.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'src/app/app.dart';
import 'src/design/tokens.g.dart';
import 'src/design/writing.dart';
import 'src/device/key_store.dart';
import 'src/device/uptime.dart';
import 'src/l10n/generated/strings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final folder = await getApplicationSupportDirectory();
  await startMahalli(DeviceStore(folder: Directory('${folder.path}/shop'), secrets: const SystemKeyStore(), uptime: uptime));
}

/// Starts the application on [store]. The end-to-end check starts it here too, on a folder and keys of its own.
Future<void> startMahalli(DeviceStore store) async {
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const [appFontFamily], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
  final strings = lookupStrings(const Locale('ar'));
  await correctFlutterArabic(strings);
  runApp(
    MahalliApp(
      key: UniqueKey(),
      store: store,
      strings: strings,
      uptime: uptime,
      density: Platform.isWindows ? Density.desk : Density.touch,
    ),
  );
}
