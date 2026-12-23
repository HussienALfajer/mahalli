import 'dart:async';

import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:material_ui/material_ui.dart';

import '../design/look.dart';
import '../design/states.dart';
import '../design/tokens.g.dart';
import '../design/writing.dart';
import '../l10n/generated/strings.dart';
import '../screens/entries_screen.dart';
import '../screens/locked_screens.dart';
import '../screens/sign_in_screen.dart';
import '../screens/start_screen.dart';
import 'scope.dart';
import 'session.dart';

/// The application. It opens what this work device holds and shows the screen that fits.
final class MahalliApp extends StatefulWidget {
  const MahalliApp({
    required this.store,
    required this.strings,
    required this.uptime,
    required this.density,
    this.digits = DigitSet.western,
    super.key,
  });

  final DeviceStore store;
  final Strings strings;
  final Duration Function() uptime;
  final Density density;
  final DigitSet digits;

  @override
  State<MahalliApp> createState() => _MahalliAppState();
}

final class _MahalliAppState extends State<MahalliApp> {
  final _navigator = GlobalKey<NavigatorState>();
  late final _session = Session(uptime: widget.uptime);
  late final ValueWriter _writer = writerFrom(widget.strings, digits: widget.digits);

  Opening? _opening;
  var _failed = false;
  StreamSubscription<SyncState>? _syncStates;

  Shop? get _shop => switch (_opening) {
    ShopReady(:final shop) => shop,
    _ => null,
  };

  @override
  void initState() {
    super.initState();
    _session.addListener(_onSession);
    unawaited(_open());
  }

  @override
  void dispose() {
    _session.dispose();
    unawaited(_syncStates?.cancel());
    unawaited(_shop?.close());
    super.dispose();
  }

  Future<void> _open() async {
    setState(() {
      _opening = null;
      _failed = false;
    });
    try {
      await _show(await widget.store.open());
    } on Object {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _show(Opening opening, {Employee? person}) async {
    if (opening case ShopReady(:final shop)) {
      _session.limit = await shop.signOutAfter();
      await _syncStates?.cancel();
      _syncStates = shop.sync.states.listen(_onSync);
      shop.sync.start();
    }
    if (!mounted) return;
    setState(() => _opening = opening);
    _backToFirst();
    if (person != null) _session.signIn(person);
  }

  void _onSession() {
    if (_session.person == null) _backToFirst();
    setState(() {});
  }

  void _backToFirst() => _navigator.currentState?.popUntil((route) => route.isFirst);

  void _onSync(SyncState state) {
    if (!state.isRemoved) return;
    _session.signOut();
    setState(() {});
    if (state.isHandedOver) unawaited(_erase());
  }

  Future<void> _erase() async {
    final shop = _shop;
    if (shop == null) return;
    setState(() => _opening = const RemovedDevice());
    await _syncStates?.cancel();
    await widget.store.erase(shop);
  }

  Future<void> _startAfresh() async {
    try {
      await widget.store.startAfresh();
    } on Object {
      // Opening, below, shows what is the matter now.
    }
    await _open();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    navigatorKey: _navigator,
    title: widget.strings.appName,
    debugShowCheckedModeBanner: false,
    // Arabic always, whatever the language of the phone (decision 0012).
    locale: const Locale('ar'),
    supportedLocales: Strings.supportedLocales,
    localizationsDelegates: const [Strings.delegate, ...GlobalMaterialLocalizations.delegates],
    theme: appTheme(widget.density),
    builder: (context, navigator) {
      final shop = _shop;
      return Writing(
        writer: _writer,
        child: SessionWatch(
          session: _session,
          child: shop == null ? navigator! : ShopScope(shop: shop, session: _session, child: navigator!),
        ),
      );
    },
    home: Builder(builder: _home),
  );

  Widget _home(BuildContext context) {
    if (_failed) return OpeningFailedScreen(onTryAgain: _open);
    return switch (_opening) {
      null => const Scaffold(body: SafeArea(child: LoadingRows())),
      NoShop() => StartScreen(
        store: widget.store,
        onReady: (shop, person) => _show(ShopReady(shop), person: person),
      ),
      KeyMissing() => KeyMissingScreen(onStartAfresh: _startAfresh),
      RemovedDevice() => RemovedScreen(state: null, onStartAfresh: _startAfresh),
      ShopReady(:final shop) when shop.sync.state.isRemoved => RemovedScreen(state: shop.sync.state, onStartAfresh: _startAfresh),
      ShopReady() when _session.person == null => const SignInScreen(),
      ShopReady() => const EntriesScreen(),
    };
  }
}
