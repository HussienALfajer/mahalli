import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mahalli/main.dart';
import 'package:mahalli/src/device/key_store.dart';
import 'package:mahalli/src/device/uptime.dart';
import 'package:mahalli/src/l10n/generated/strings.dart';
import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_sync/mahalli_sync.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

/// The journey through every layer, on the real application: the walking skeleton, AC-22 of spec S-001 and AC-23 of spec
/// S-002. `node scripts/e2e.mjs` runs this file on Windows and on an Android emulator at the same time; each is once the
/// first work device of a shop and once the one that joins.
const _control = String.fromEnvironment('CONTROL');
const _pin = '482751';

/// The one the seller chooses.
const _ownPin = '7391';

final _strings = lookupStrings(const Locale('ar'));
final _me = Platform.isWindows ? 'windows' : 'android';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  for (final first in ['windows', 'android']) {
    testWidgets('a shop that starts on $first and is joined by the other', (tester) async {
      final journey = _Journey(tester, name: 'e2e-$pid-$first');
      await journey.start();
      try {
        await (first == _me ? journey.asFirst(first) : journey.asSecond(first));
      } finally {
        await journey.end();
      }
    }, timeout: const Timeout(Duration(minutes: 10)));
  }
}

final class _Journey {
  _Journey(this.tester, {required this.name});

  final WidgetTester tester;

  /// Of the folder and the keys, so that a real shop on this computer is never touched.
  final String name;

  late final Directory _folder;
  late final String _server;

  DeviceStore get _store => DeviceStore(
    folder: _folder,
    secrets: SystemKeyStore(prefix: '$name-'),
    uptime: uptime,
  );

  Future<void> start() async {
    _folder = Directory('${(await getApplicationSupportDirectory()).path}/$name');
    _server = (await _say('start', {'who': _me}))['server']! as String;
  }

  Future<void> asFirst(String round) async {
    await _say('down');
    await _open();
    await _tap(_strings.createShop);
    await _type('shopName', 'النور للموبايل');
    await _type('ownerName', 'أحمد');
    await _type('ownerPin', _pin);
    await _type('ownerPinAgain', _pin);
    await _tap(_strings.createShop);

    await _sees(_strings.waitingToday);
    await _openSettings(_strings.entries);
    await _sees(_strings.entriesEmptyTitle);
    expect(Directionality.of(tester.element(_text(_strings.entriesEmptyTitle))), TextDirection.rtl);
    await _newEntry('شاحن سريع 25W', '1260');
    await _seesEntry('A-000001', 'شاحن سريع 25W', '1,260');
    await _note('saved an entry with no server at all');

    await _say('up');
    final code = (await _say('code'))['code']! as String;
    await _openSettings(_strings.connectShop);
    await _type('serverAddress', _server);
    await _type('joiningCode', code);
    await _tap(_strings.connect);
    await _sees(_strings.syncNow);
    await _note('the shop is connected');

    await _say('down');
    await _openSettings(_strings.entries);
    await _newEntry('Samsung Galaxy A15 128GB', '24255.26');
    await _seesEntry('A-000002', 'Samsung Galaxy A15 128GB', '24,255.26');
    await _sees(_strings.syncOffline);
    await _note('saved an entry while the server was down');

    await _say('up');
    await _sees(_strings.syncNow);
    await _openSettings(_strings.addWorkDevice);
    final shown = find.byWidgetPredicate((widget) => widget is RichText && JoiningCode.read(_plain(widget)) != null);
    await _sees('a joining code', by: shown);
    await _say('tell', {'name': '$round code', 'value': _plain(tester.widget<RichText>(shown.first))});
    await _openSettings(_strings.entries);

    await _seesEntry('B-000001', 'كفر سيليكون', '750.50');
    await _note('sees the entry of the other work device');
    await _newEntry('واقي شاشة', '٣٠٠');
    await _seesEntry('A-000003', 'واقي شاشة', '300');
    await _seesEntry('B-000002', 'سماعة', '99');

    await _ask('$round no rate on the other');
    await _say('down');
    await _sees(_strings.syncOffline);
    await _openPlace(_strings.placeHome);
    await _sees(_strings.noRateYet);
    await _tap(_strings.exchangeRate);
    await _tap(_strings.newRate);
    await _type('rate-market', '157.50');
    await _tap(_strings.saveRate);
    await _sees(_strings.rateDoubtful);
    await _tap(_strings.saveRate);
    final since = find.byWidgetPredicate(
      (widget) => widget is RichText && _plain(widget).startsWith('منذ ') && _plain(widget).contains('أحمد'),
    );
    await _sees('who recorded the rate, and when', by: since);
    await _sees('157.50');
    await _note('recorded a rate with no connection');
    final recorded = _plain(tester.widget<RichText>(since.first));
    await _say('up');
    await _say('tell', {'name': '$round rate', 'value': recorded});
    await _ask('$round rate is there');

    await _say('down');
    await _sees(_strings.syncOffline);
    await _openSettings(_strings.staff);
    await _tap(_strings.addEmployee);
    await _type('employeeName', 'سامر');
    await _tap(_strings.roleSeller);
    await _tap(_strings.addTheEmployee);
    final shownPin = find.byWidgetPredicate((widget) => widget is RichText && RegExp(r'^\d \d \d \d$').hasMatch(_plain(widget)));
    await _sees('a temporary PIN', by: shownPin);
    final temporary = _plain(tester.widget<RichText>(shownPin)).replaceAll(' ', '');
    await _tap(_strings.done);
    await _note('added a seller with no connection');
    await _say('up');
    await _say('tell', {'name': '$round temporary PIN', 'value': temporary});
    await _ask('$round own PIN is there');
    await _signOut();
    await _signIn(name: 'سامر', pin: _ownPin);
    await _note('the seller signed in with the PIN chosen on the other work device');
    await _say('tell', {'name': '$round first done', 'value': true});
    await _ask('$round second done');
    await _fileIsClosedToOthers(['شاحن', 'Samsung', 'أحمد', 'النور']);
  }

  Future<void> asSecond(String round) async {
    final code = await _ask('$round code');
    await _open();
    await _tap(_strings.joinShop);
    await _type('serverAddress', _server);
    await _type('joiningCode', code! as String);
    await _tap(_strings.join);
    await _sees(_strings.whoIsWorking);
    await _signIn();
    await _openSettings(_strings.entries);
    await _seesEntry('A-000001', 'شاحن سريع 25W', '1,260');
    await _seesEntry('A-000002', 'Samsung Galaxy A15 128GB', '24,255.26');
    await _note('joined, signed in with a PIN set on the other work device, and sees its entries');

    await _newEntry('كفر سيليكون', '750.5');
    await _seesEntry('A-000003', 'واقي شاشة', '300');
    await _note('sees an entry the moment the other work device saves it');

    await _say('down');
    await _open();
    await _signIn();
    await _openSettings(_strings.entries);
    await _seesEntry('B-000001', 'كفر سيليكون', '750.50');
    await _sees(_strings.syncOffline);
    await _newEntry('سماعة', '99');
    await _note('started again, signed in and saved with the server down');
    await _say('up');

    await _openPlace(_strings.placeHome);
    await _sees(_strings.noRateYet);
    await _say('tell', {'name': '$round no rate on the other', 'value': true});
    final recorded = (await _ask('$round rate'))! as String;
    await _sees(_strings.nothingWaits);
    expect(_text(_strings.noRateYet), findsNothing);
    await _tap(_strings.exchangeRate);
    await _sees(_strings.rateInUseMark);
    await _sees('157.50');
    await _sees(recorded);
    await _note('sees the rate of the other work device in use: $recorded');
    await _say('tell', {'name': '$round rate is there', 'value': true});

    final temporary = (await _ask('$round temporary PIN'))! as String;
    await _signOut();
    await _sees('سامر');
    await _say('down', {'who': _me});
    await _sees(_strings.syncOffline);
    await _signIn(name: 'سامر', pin: temporary, then: _strings.chooseOwnPin);
    await _type('newPin', _ownPin);
    await _type('newPinAgain', _ownPin);
    await _tap(_strings.savePinAndEnter);
    await _sees(_strings.waitingToday);
    await _note('the seller came in with the temporary PIN and chose their own, with no network');
    await _say('up', {'who': _me});
    await _sees(_strings.syncNow);
    await _say('tell', {'name': '$round own PIN is there', 'value': true});
    await _ask('$round first done');
    await _fileIsClosedToOthers(['شاحن', 'Samsung', 'أحمد', 'النور']);
    await _say('tell', {'name': '$round second done', 'value': true});
  }

  Future<void> end() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    for (final key in ['database_key', 'device_token', 'joining_device', 'removed']) {
      await SystemKeyStore(prefix: '$name-').delete(key);
    }
    // After an early failure there is none, and a second error would hide the first.
    if (_folder.existsSync()) _folder.deleteSync(recursive: true);
  }

  /// Starts the application as `main` does. A second time is a restart.
  Future<void> _open() async {
    await startMahalli(_store);
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> _signIn({String? name, String pin = _pin, String? then}) async {
    await _sees(_strings.whoIsWorking);
    if (name != null) await _tap(name);
    for (final digit in pin.split('')) {
      await _tap(digit);
    }
    await _sees(then ?? _strings.waitingToday);
  }

  /// On a phone the bar stands on the first page of a place only.
  Future<void> _openPlace(String place) async {
    final back = find.byTooltip(_strings.back);
    while (!Platform.isWindows && back.evaluate().isNotEmpty) {
      await _back();
    }
    await _tap(place);
  }

  Future<void> _openSettings(String row) async {
    await _openPlace(_strings.placeSettings);
    await _tap(row);
  }

  Future<void> _signOut() async {
    if (Platform.isWindows) {
      await tester.tap(find.byTooltip(_strings.signOut));
      await tester.pump(const Duration(milliseconds: 500));
    } else {
      await _openPlace(_strings.more);
      await _tap(_strings.signOut);
    }
  }

  Future<void> _newEntry(String description, String amount) async {
    await _tap(_strings.newEntry);
    await _type('entryDescription', description);
    await _type('entryAmount', amount);
    await _tap(_strings.saveEntry);
    while (_text(_strings.saveEntry).evaluate().isNotEmpty) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> _seesEntry(String number, String description, String amount) async {
    await _sees(number);
    await _sees(description);
    await _sees(amount);
  }

  Future<void> _tap(String text) async {
    // The whole text, because a digit of the pad also stands in times and dates. The last one, because a screen on top
    // comes after the screen below it, and a button after its title.
    final all = find.byWidgetPredicate((widget) => widget is RichText && _plain(widget) == text, description: 'the text "$text"');
    await _sees(text, by: all);
    final target = all.last;
    await tester.ensureVisible(target);
    await tester.pump(const Duration(milliseconds: 350));
    await tester.tap(target);
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<void> _type(String field, String text) async {
    final box = find.descendant(of: find.byKey(ValueKey(field)), matching: find.byType(EditableText));
    await _sees(field, by: box);
    await tester.ensureVisible(box);
    await tester.enterText(box, text);
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<void> _back() async {
    await tester.tap(find.byTooltip(_strings.back));
    await tester.pump(const Duration(milliseconds: 500));
  }

  /// Waits until [text] is on the screen: everything here happens in real time, the server's answers too.
  Future<void> _sees(String text, {Finder? by}) async {
    final finder = by ?? _text(text);
    final waited = Stopwatch()..start();
    while (finder.evaluate().isEmpty) {
      if (waited.elapsed > const Duration(seconds: 90)) {
        fail('$_me waited for "$text". On the screen: ${_shownTexts().join(' | ')}');
      }
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  static Finder _text(String text) =>
      find.byWidgetPredicate((widget) => widget is RichText && _plain(widget).contains(text), description: 'the text "$text"');

  /// Without the invisible marks around values.
  static String _plain(RichText widget) => widget.text.toPlainText().replaceAll(RegExp('[\u2066-\u2069]'), '').replaceAll('\u00A0', ' ');

  List<String> _shownTexts() => [for (final element in find.byType(RichText).evaluate()) _plain(element.widget as RichText)];

  /// The file of the database, on this platform, tells nothing to somebody who copies it.
  Future<void> _fileIsClosedToOthers(List<String> words) async {
    for (final file in _folder.listSync().whereType<File>()) {
      final bytes = latin1.decode(file.readAsBytesSync());
      expect(bytes, isNot(startsWith('SQLite format 3')), reason: file.path);
      for (final word in words) {
        expect(bytes.contains(latin1.decode(utf8.encode(word))), isFalse, reason: '"$word" in ${file.path}');
      }
    }
    expect(File('${_folder.path}/shop.db').lengthSync(), greaterThan(0));
  }

  Future<void> _note(String text) => _say('note', {'who': _me, 'text': text});

  /// Waits for something the other client tells.
  Future<Object?> _ask(String what) async {
    Object? value;
    var isDone = false;
    final asked = _say('ask', {'name': what}).then((answer) {
      value = answer['value'];
      isDone = true;
    });
    while (!isDone) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await asked;
    return value;
  }

  static Future<Map<String, Object?>> _say(String what, [Map<String, Object?> body = const {}]) async {
    final client = HttpClient();
    try {
      final request = await client.postUrl(Uri.parse('$_control/$what'));
      request.add(utf8.encode(jsonEncode(body)));
      final response = await request.close();
      final answer = await utf8.decodeStream(response);
      if (response.statusCode != 200) fail('The control service answered: $answer');
      return jsonDecode(answer) as Map<String, Object?>;
    } finally {
      client.close();
    }
  }
}
