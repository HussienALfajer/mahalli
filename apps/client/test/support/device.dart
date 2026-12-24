import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mahalli/src/app/app.dart';
import 'package:mahalli/src/app/scope.dart';
import 'package:mahalli/src/design/places.dart';
import 'package:mahalli/src/design/tokens.g.dart';
import 'package:mahalli/src/design/writing.dart';
import 'package:mahalli/src/l10n/generated/strings.dart';
import 'package:mahalli/src/screens/frame.dart';
import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:mahalli_sync/mahalli_sync.dart';

const ownerPin = '482751';

/// The PIN that everybody else in the tests chose for themselves.
const staffPin = '4826';
final strings = lookupStrings(const Locale('ar'));

/// A number as the screens write it, with its invisible marks.
final count = writerFrom(strings).count;

/// The two sizes every screen is looked at in.
enum Screen {
  phone(Size(360, 760), 2, Density.touch),
  desktop(Size(1280, 800), 1, Density.desk),

  /// An old phone whose owner made the text larger. It has no images: a text that does not fit fails its test by itself.
  small(Size(320, 568), 2, Density.touch, textScale: 1.3),

  /// The smallest window that Windows allows.
  window(Size(704, 521), 1, Density.desk);

  const Screen(this.size, this.pixelRatio, this.density, {this.textScale = 1});
  final Size size;
  final double pixelRatio;
  final Density density;
  final double textScale;

  bool get hasImages => this == phone || this == desktop;
}

final class MemorySecrets implements SecretStore {
  final values = <String, String>{};
  bool isBroken = false;

  @override
  Future<String?> read(String name) async => isBroken ? throw StateError('The key store does not answer') : values[name];
  @override
  Future<void> write(String name, String value) async => values[name] = value;
  @override
  Future<void> delete(String name) async => values.remove(name);
}

/// A server that says what the test wants. Sync itself is tested in packages/data against the real one.
final class SaidServer implements ServerLink {
  SaidServer(this._now);

  final DateTime Function() _now;
  bool isDown = false;
  bool isRemoved = false;

  /// It answers once more, takes nothing, and is gone.
  bool isDownAfterNext = false;

  /// It no longer knows this work device.
  bool isForgetful = false;
  JoinRefusal? refusal;
  ExchangeRefusal? exchangeRefusal;

  @override
  Future<({String token, String series})> join({required String code, required RecordId device, required bool bringsShop}) async {
    if (isDown) throw const Unreachable('down');
    if (refusal case final JoinRefusal refusal) throw JoinRefusedByServer(refusal);
    return (token: 'token', series: bringsShop ? 'A' : 'B');
  }

  @override
  Future<String> newJoiningCode(String token) async => isDown ? throw const Unreachable('down') : 'K7QM4XRD';

  @override
  Future<void> removeDevice(String token, RecordId device) async {}

  @override
  Future<ExchangeReply> exchange(String token, ExchangeRequest request, {Future<void>? giveUp}) async {
    if (isDown) throw const Unreachable('down');
    if (isForgetful) throw const NotADevice();
    if (isDownAfterNext) {
      isDownAfterNext = false;
      isDown = true;
      return ExchangeReply(have: _have, serverTime: _now(), toTheEnd: true, removed: isRemoved);
    }
    if (request.wait > Duration.zero && !isRemoved && giveUp != null) {
      await giveUp;
      throw const GaveUpWaiting();
    }
    return ExchangeReply(
      have: request.operations.lastOrNull?.number ?? _have,
      serverTime: _now(),
      toTheEnd: true,
      removed: isRemoved,
      refusal: exchangeRefusal,
    ).._note(request, (number) => _have = number);
  }

  int _have = 0;

  @override
  void close() {}
}

extension on ExchangeReply {
  void _note(ExchangeRequest request, void Function(int number) note) {
    if (request.operations.lastOrNull case final Operation last) note(last.number);
  }
}

/// The application on a work device of its own: the real screens on the real encrypted database.
final class TestApp {
  TestApp(this.tester, this.screen, {this.digits = DigitSet.western});

  final WidgetTester tester;
  final Screen screen;
  final DigitSet digits;
  final secrets = MemorySecrets();

  /// Places, lines and jobs that later milestones bring.
  FrameContent content = const FrameContent();
  final folder = Directory.systemTemp.createTempSync('mahalli-client-');

  /// 23 December 2026, 10:42 in Damascus.
  DateTime now = DateTime.utc(2026, 12, 23, 7, 42);
  Duration uptime = const Duration(hours: 1);
  late final server = SaidServer(() => now);

  late final store = DeviceStore(
    folder: folder,
    secrets: secrets,
    deviceNow: () => now,
    uptime: () => uptime,
    pinCheck: const PinCheck(memory: 64, passes: 1),
    linkTo: (_) => server,
    inBackground: false,
  );

  Future<void> start() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    tester.view
      ..physicalSize = screen.size * screen.pixelRatio
      ..devicePixelRatio = screen.pixelRatio;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = screen.textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await correctFlutterArabic(strings, digits: digits);
    await open();
  }

  /// Opens the application anew, as after a restart.
  Future<void> open() async {
    await tester.pumpWidget(
      MahalliApp(
        key: UniqueKey(),
        store: store,
        strings: strings,
        uptime: () => uptime,
        density: screen.density,
        digits: digits,
        content: content,
      ),
    );
    await settle();
  }

  /// Creates the shop behind the screens and opens the application on it.
  Future<void> startWithShop({Future<void> Function(Shop shop, Employee owner)? fill}) async {
    await tester.runAsync(() async {
      final shop = await store.createShop(shopName: 'النور للموبايل', ownerName: 'أحمد', ownerPin: ownerPin);
      final owner = (await shop.people.watch().first).single;
      await fill?.call(shop, owner);
      await shop.close();
    });
    await start();
  }

  /// Lets real work (the PIN check on its isolate) and the frames that follow it finish.
  Future<void> settle() async {
    for (var i = 0; i < 6; i += 1) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  Future<void> tap(Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await settle();
  }

  Future<void> tapText(String text) => tap(find.text(text).last);

  Future<void> type(String field, String text) async {
    await tester.enterText(find.descendant(of: find.byKey(ValueKey(field)), matching: find.byType(EditableText)), text);
    await settle();
  }

  Future<void> signIn([String pin = ownerPin]) async {
    for (final digit in pin.split('')) {
      await tester.tap(find.text(digit).last);
      await tester.pump();
    }
    await settle();
  }

  /// Chooses a name on the sign-in screen and types the PIN.
  Future<void> signInAs(String name, [String pin = staffPin]) async {
    await tapText(name);
    await signIn(pin);
  }

  /// What stands behind the screens. A change made on it reaches them like one that arrived by sync.
  Shop get shop => ShopScope.of(tester.element(find.byType(Navigator).first)).shop;

  Future<T> behind<T>(Future<T> Function(People people) work) async {
    final result = await tester.runAsync(() => work(shop.people));
    await settle();
    return result as T;
  }

  /// The same for anything else of the shop.
  Future<T> inShop<T>(Future<T> Function(Shop shop) work) async {
    final result = await tester.runAsync(() => work(shop));
    await settle();
    return result as T;
  }

  /// From now on nothing can be saved, as on a device that is full.
  Future<void> fill() => tester.runAsync(
    () => shop.database.customStatement("CREATE TEMP TRIGGER full BEFORE INSERT ON main.operations BEGIN SELECT RAISE(ABORT, 'full'); END"),
  );

  /// There is room again.
  Future<void> makeRoom() => tester.runAsync(() => shop.database.customStatement('DROP TRIGGER temp.full'));

  Finder get places => screen.density == Density.desk ? find.byType(SideMenu) : find.byType(PlaceBar);

  /// On a phone only the first page of a place has the bar, so this goes back to it.
  Future<void> openPlace(String name) async {
    while (places.evaluate().isEmpty && screen.density == Density.touch) {
      await tap(find.byTooltip(strings.back));
    }
    await tap(find.descendant(of: places, matching: find.text(name)));
  }

  Future<void> openSettings(String row) async {
    await openPlace(strings.placeSettings);
    await tapText(row);
  }

  Future<void> openEntries() => openSettings(strings.entries);

  /// The digits on the page of the temporary PIN.
  String get shownPin {
    final digits = find.byWidgetPredicate((widget) => widget is Text && RegExp(r'^\d \d \d \d$').hasMatch(widget.data ?? ''));
    return tester.widget<Text>(digits).data!.replaceAll(' ', '');
  }

  /// Moves the shop to connected mode through the screens, and ends at the trial entries.
  Future<void> connect() async {
    await openPlace(strings.placeSettings);
    await tapText(strings.connectShop);
    await type('serverAddress', 'sync.example.com');
    await type('joiningCode', 'K7QM4XRD');
    await tapText(strings.connect);
    await forgetMessages();
    await openEntries();
  }

  /// Waits until short messages have gone.
  Future<void> forgetMessages() async {
    await tester.pump(const Duration(seconds: 5));
    await settle();
  }

  /// Compares what is on the screen with its approved image.
  Future<void> matches(String name) async {
    if (!screen.hasImages) return;
    // Flutter's tests draw shadows as black frames unless told otherwise.
    debugDisableShadows = false;
    await _repaint();
    await expectLater(find.byType(MahalliApp), matchesGoldenFile('approved/${screen.name}/$name.png'));
    debugDisableShadows = true;
    await _repaint();
  }

  Future<void> _repaint() async {
    void visit(RenderObject object) {
      object.markNeedsPaint();
      object.visitChildren(visit);
    }

    visit(tester.renderObject(find.byType(MahalliApp)));
    await tester.pump();
  }

  /// Goes on with Tab until the focus stands inside something that shows [text].
  Future<void> tabTo(String text) async {
    for (var i = 0; i < 60; i += 1) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus?.context;
      if (focused == null) continue;
      final shown = find.descendant(of: find.byElementPredicate((element) => element == focused), matching: find.text(text));
      if (shown.evaluate().length == 1 &&
          find.descendant(of: find.byElementPredicate((element) => element == focused), matching: find.byType(Text)).evaluate().length <=
              3) {
        return;
      }
    }
    fail('Tab never reached "$text"');
  }

  Future<void> close() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await settle();
    folder.deleteSync(recursive: true);
  }
}

/// Loads the fonts of the application, so that images show real letters and not the boxes of a test font.
Future<void> loadFonts() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List<Object?>;
  for (final family in manifest.cast<Map<String, Object?>>()) {
    final loader = FontLoader(family['family']! as String);
    for (final font in (family['fonts']! as List<Object?>).cast<Map<String, Object?>>()) {
      loader.addFont(rootBundle.load(font['asset']! as String));
    }
    await loader.load();
  }
}

/// A test of one screen in one size.
void testScreen(
  String description,
  Screen screen,
  Future<void> Function(TestApp app) body, {
  DigitSet digits = DigitSet.western,
  TargetPlatform? platform,
}) {
  testWidgets('$description (${screen.name})', (tester) async {
    final app = TestApp(tester, screen, digits: digits);
    await body(app);
    await app.close();
  }, variant: platform == null ? const DefaultTestVariant() : TargetPlatformVariant.only(platform));
}

extension StaffForTests on Shop {
  /// Somebody who works here, with a PIN of their own unless [isNew].
  Future<Employee> addStaff(
    Employee by,
    String name, {
    Role role = Role.seller,
    Map<Permission, bool> switches = const {},
    bool isNew = false,
  }) async {
    await people.add(by: by, name: name, role: role, switches: switches);
    Future<Employee> added() async => (await people.watch().first).firstWhere((employee) => employee.name == name);
    if (!isNew) await people.chooseOwnPin(by: await added(), pin: staffPin);
    return added();
  }

  /// Records rates, in piastres for 1 USD, without the question they may bring.
  Future<void> recordRates(Employee by, {int? market, int? official}) async {
    final rates = [
      if (market != null) ExchangeRate(Currency.syp, market * 10000, RateKind.market),
      if (official != null) ExchangeRate(Currency.syp, official * 10000, RateKind.official),
    ];
    try {
      await currency.record(by: by, rates: rates);
    } on RatesInDoubt catch (inDoubt) {
      await currency.record(by: by, rates: rates, accepted: inDoubt.doubts);
    }
  }

  Future<void> stopPin(Employee employee, void Function(Duration) pass) async {
    for (var i = 0; i < 10; i += 1) {
      await people.signIn(employee.id, '0000');
      pass(const Duration(hours: 1));
    }
  }

  /// Makes the changes of [employee] look as if nobody had seen those of the others, as after a sync.
  Future<void> forgetOrder(Employee employee) async {
    // The table lets nobody change it, which is what the application needs and this does not.
    for (final guard
        in await database.customSelect("SELECT name FROM sqlite_master WHERE type = 'trigger' AND tbl_name = 'field_changes'").get()) {
      await database.customStatement('DROP TRIGGER "${guard.data['name']}"');
    }
    await database.customStatement('UPDATE field_changes SET replaces = NULL WHERE record = ?', [employee.id.bytes]);
  }
}
