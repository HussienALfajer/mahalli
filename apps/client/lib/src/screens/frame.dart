import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:material_ui/material_ui.dart';

import '../app/facts.dart';
import '../app/keys.dart';
import '../app/scope.dart';
import '../design/controls.dart';
import '../design/dialog.dart';
import '../design/look.dart';
import '../design/page.dart';
import '../design/places.dart';
import '../design/rows.dart';
import '../design/states.dart';
import '../design/sync_line.dart';
import '../design/tokens.g.dart';
import '../l10n/generated/strings.dart';
import 'account_screen.dart';
import 'attention.dart';
import 'exchange_rate_screen.dart';
import 'home_screen.dart';
import 'settings_screen.dart';
import 'words.dart';

/// What the frame has to show. The product uses the values below; the images of decision 0016 are made with more.
final class FrameContent {
  const FrameContent({this.built = const {Place.home, Place.settings}, this.lines = const [], this.jobs = const []});

  /// The places that have a screen. Another one is absent for everybody.
  final Set<Place> built;

  /// Lines of the home before those that this version counts.
  final List<HomeLine> lines;

  /// The frequent jobs of the home, before those of this version.
  final List<HomeJob> jobs;
}

/// The application around every screen of somebody who has signed in: the side menu on Windows, the bar on a phone, and
/// one navigator for what is opened inside a place (decision 0016).
final class Frame extends StatefulWidget {
  const Frame({this.content = const FrameContent(), super.key});

  final FrameContent content;

  @override
  State<Frame> createState() => _FrameState();
}

final class _FrameState extends State<Frame> {
  /// Null is «المزيد», which is no place.
  Place? _open = Place.home;
  var _navigator = GlobalKey<NavigatorState>();
  final _guards = <_LeaveGuardState>{};

  /// Asks when something was typed and not saved. Whoever goes on loses it.
  Future<bool> _mayLeave() async {
    for (final guard in _guards.toList()) {
      if (guard.widget.isDirty && !await guard.ask()) return false;
    }
    return mounted;
  }

  Future<void> _go(Place? place) async {
    if (!await _mayLeave()) return;
    setState(() {
      _open = place;
      _navigator = GlobalKey<NavigatorState>();
    });
  }

  /// Goes to a place, and does the rest once its first page is there.
  Future<void> _goThen(Place place, VoidCallback next) async {
    await _go(place);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _open == place) next();
    });
  }

  Future<void> _signOut() async {
    final session = ShopScope.of(context).session;
    if (await _mayLeave()) session.signOut();
  }

  void _openAccount() {
    final navigator = _navigator.currentState;
    // «No permission» stands there.
    if (navigator == null) return unawaited(_goThen(Place.home, _openAccount));
    var isThere = false;
    navigator.popUntil((route) {
      isThere = route.settings.name == AccountScreen.name;
      return true;
    });
    if (!isThere) unawaited(navigator.push(AccountScreen.route()));
  }

  void _openRate() => unawaited(_navigator.currentState?.push(ExchangeRateScreen.route()));

  /// One step back: out of a page, then to the home, then out of the application. A computer has a button for the last.
  Future<void> _back() async {
    final navigator = _navigator.currentState;
    if (navigator != null && navigator.canPop()) {
      await navigator.maybePop();
    } else if (_open != Place.home) {
      await _go(Place.home);
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      await SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) => PersonBuilder(
    builder: (context, person, facts) {
      final isDesk = Look.of(context).isDesk;
      final strings = Strings.of(context);
      final places = openPlaces(role: person.role, permissions: person.permissions, features: facts.features, built: widget.content.built);
      final inBar = barPlaces(person.role, places);
      final isAllowed = _open == null || places.contains(_open);
      PlaceEntry entry(Place place) =>
          PlaceEntry(label: strings.place(place), icon: placeIcon(place), isOpen: place == _open, onTap: () => _go(place));
      final page = _FrameScope(
        frame: this,
        open: _open,
        person: person,
        facts: facts,
        content: widget.content,
        others: [
          for (final place in places)
            if (!inBar.contains(place)) entry(place),
        ],
        bar: isDesk
            ? null
            : PlaceBar(
                entries: [
                  for (final place in inBar) entry(place),
                  PlaceEntry(
                    label: strings.more,
                    icon: Icons.more_horiz,
                    // A place from there is found again there.
                    isOpen: _open == null || isAllowed && !inBar.contains(_open),
                    onTap: () => _go(null),
                  ),
                ],
              ),
        // The navigator tells the platform whether it can go back. The frame always can, and says so itself.
        child: NotificationListener<NavigationNotification>(
          onNotification: (_) => true,
          child: isAllowed
              ? Navigator(
                  key: _navigator,
                  onGenerateRoute: (settings) => MaterialPageRoute<void>(settings: settings, builder: (_) => const _RootPage()),
                )
              : NoPermission(body: strings.noPermissionBody),
        ),
      );
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) unawaited(_back());
        },
        child: OnKey(
          LogicalKeyboardKey.escape,
          onPressed: _back,
          child: isDesk
              ? MenuBesidePage(
                  page: page,
                  menu: SideMenu(
                    shopName: facts.shopName ?? '',
                    entries: [for (final place in places) entry(place)],
                    person: person.name,
                    role: strings.role(person.role),
                    onPerson: _openAccount,
                    onSignOut: _signOut,
                    sync: const SyncLine(),
                  ),
                )
              : page,
        ),
      );
    },
  );
}

final class _FrameScope extends InheritedWidget {
  const _FrameScope({
    required this.frame,
    required this.open,
    required this.person,
    required this.facts,
    required this.content,
    required this.others,
    required this.bar,
    required super.child,
  });

  static _FrameScope of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_FrameScope>()!;

  final _FrameState frame;
  final Place? open;
  final Employee person;
  final ShopFacts facts;
  final FrameContent content;

  /// The places that are not in the bar.
  final List<PlaceEntry> others;
  final Widget? bar;

  @override
  bool updateShouldNotify(_FrameScope old) => true;
}

/// The first page of the place that is open.
final class _RootPage extends StatelessWidget {
  const _RootPage();

  @override
  Widget build(BuildContext context) {
    final scope = _FrameScope.of(context);
    final strings = Strings.of(context);
    final isDesk = Look.of(context).isDesk;
    final open = scope.open;
    final rate = HomeJob(label: strings.exchangeRate, icon: Icons.swap_horiz, onTap: scope.frame._openRate);
    final seesRates = scope.person.currencyRights.seesRates;
    // The home of a phone has room for the frequent jobs of a role only (decision 0016, point 5).
    final isOnHome = isDesk || const {Role.owner, Role.branchManager}.contains(scope.person.role);
    return switch (open) {
      Place.home => HomeScreen(
        person: scope.person,
        facts: scope.facts,
        moreLines: scope.content.lines,
        jobs: [...scope.content.jobs, if (seesRates && isOnHome) rate],
        bar: scope.bar,
        onRate: scope.frame._openRate,
        // The list stands under the settings, so back goes there.
        onStaff: () =>
            unawaited(scope.frame._goThen(Place.settings, () => unawaited(scope.frame._navigator.currentState?.push(staffRoute())))),
      ),
      _ => PlacePage(
        title: open == null ? strings.more : strings.place(open),
        sync: isDesk ? null : const SyncLine(),
        bands: const Attention(),
        bar: scope.bar,
        child: switch (open) {
          null => _More(scope, jobs: [if (seesRates && !isOnHome) rate]),
          Place.settings => SettingsList(person: scope.person, facts: scope.facts),
          _ => const SizedBox.shrink(),
        },
      ),
    };
  }
}

/// What the bar of a phone has no room for, and the person.
final class _More extends StatelessWidget {
  const _More(this.scope, {required this.jobs});

  final _FrameScope scope;

  /// Those without a button on the home.
  final List<HomeJob> jobs;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final strings = Strings.of(context);
    final person = scope.person;
    List<Widget> group(String title, List<LinkRow> rows) => [
      if (rows.isNotEmpty) ...[
        Semantics(header: true, child: Text(title, style: look.sectionTitle)),
        const SizedBox(height: AppSpace.s8),
        Panel(
          child: Column(
            children: [
              for (final (index, row) in rows.indexed) ...[if (index > 0) const Divider(), row],
            ],
          ),
        ),
        const SizedBox(height: AppSpace.s24),
      ],
    ];
    return ListView(
      padding: const EdgeInsetsDirectional.all(AppSpace.s16),
      children: [
        ...group(strings.otherJobs, [for (final job in jobs) LinkRow(icon: job.icon, title: job.label, onTap: job.onTap)]),
        ...group(strings.otherPlaces, [
          for (final place in scope.others) LinkRow(icon: place.icon, title: place.label, onTap: place.onTap),
        ]),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListRow(
                child: Row(
                  spacing: AppSpace.s16,
                  children: [
                    const Icon(Icons.person_outline),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpace.s8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(person.name, style: look.strong),
                            Text(strings.role(person.role), style: look.small.muted),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(),
              LinkRow(title: strings.account, icon: Icons.badge_outlined, onTap: scope.frame._openAccount),
              const Divider(),
              LinkRow(title: strings.signOut, icon: signOutIcon, isAction: true, onTap: scope.frame._signOut),
            ],
          ),
        ),
      ],
    );
  }
}

/// Stands where a page was that somebody may no longer open (spec S-001, screen 10).
final class NoPermission extends StatefulWidget {
  const NoPermission({required this.body, super.key});

  /// Who can open the page, or give the permission.
  final String body;

  @override
  State<NoPermission> createState() => _NoPermissionState();
}

final class _NoPermissionState extends State<NoPermission> {
  @override
  void initState() {
    super.initState();
    // A question goes with the page it was asked on.
    final questions = Navigator.of(context, rootNavigator: true);
    WidgetsBinding.instance.addPostFrameCallback((_) => questions.popUntil((route) => route.isFirst));
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final scope = _FrameScope.of(context);
    final page = Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                EmptyState(icon: Icons.lock_outline, title: strings.noPermissionTitle, body: widget.body),
                AppButton(strings.toHome, onPressed: () => scope.frame._go(Place.home)),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: scope.bar,
    );
    // The page under this one may be as closed as this one, so back leads home as the button does.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(scope.frame._go(Place.home));
      },
      child: page,
    );
  }
}

/// Around a form: leaving it asks first while something is typed and not saved, by back, by Escape and by choosing
/// another place.
final class LeaveGuard extends StatefulWidget {
  const LeaveGuard({required this.isDirty, required this.child, super.key});

  final bool isDirty;
  final Widget child;

  @override
  State<LeaveGuard> createState() => _LeaveGuardState();
}

final class _LeaveGuardState extends State<LeaveGuard> {
  _FrameState? _frame;

  @override
  void initState() {
    super.initState();
    _frame = context.getInheritedWidgetOfExactType<_FrameScope>()?.frame;
    _frame?._guards.add(this);
  }

  @override
  void dispose() {
    _frame?._guards.remove(this);
    super.dispose();
  }

  Future<bool> ask() => askToLeave(context);

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !widget.isDirty,
    onPopInvokedWithResult: (didPop, _) async {
      if (didPop) return;
      final navigator = Navigator.of(context);
      if (await ask() && mounted) navigator.pop();
    },
    child: widget.child,
  );
}

/// Whether somebody gives up what they typed.
Future<bool> askToLeave(BuildContext context) {
  final strings = Strings.of(context);
  return askFirst(
    context,
    QuestionDialog(
      question: strings.notSavedYet,
      explanation: strings.leaveUnsavedBody,
      yes: strings.leaveUnsaved,
      no: strings.keepWriting,
      isDestructive: true,
    ),
  );
}
