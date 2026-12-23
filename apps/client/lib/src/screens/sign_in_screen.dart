import 'dart:async';

import 'package:flutter/services.dart';
import 'package:mahalli_data/mahalli_data.dart';
import 'package:material_ui/material_ui.dart';

import '../app/scope.dart';
import '../design/controls.dart';
import '../design/look.dart';
import '../design/page.dart';
import '../design/states.dart';
import '../design/sync_line.dart';
import '../design/tokens.g.dart';
import '../design/writing.dart';
import '../l10n/generated/strings.dart';

/// Choose a name, type the PIN. It works without a connection, always.
final class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

final class _SignInScreenState extends State<SignInScreen> {
  late final _shop = ShopScope.of(context).shop;
  late final Stream<String?> _shopName = _shop.watchName();
  late final StreamSubscription<List<Employee>> _watching;

  /// Null until the database has answered.
  List<Employee>? _people;
  Employee? _chosen;
  var _pin = '';
  var _checking = false;
  String? _message;

  /// When the wait after too many wrong attempts ends.
  Timer? _waiting;
  Duration _left = Duration.zero;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
    _watching = _shop.people.watch().listen(_onPeople);
  }

  @override
  void dispose() {
    unawaited(_watching.cancel());
    HardwareKeyboard.instance.removeHandler(_onKey);
    _waiting?.cancel();
    super.dispose();
  }

  void _onPeople(List<Employee> people) {
    // Somebody may be renamed or stopped while the screen is open.
    final chosen = people.where((person) => person.id == _chosen?.id).firstOrNull;
    setState(() {
      _people = people;
      _chosen = chosen;
    });
    // A lone name needs no choosing.
    if (chosen == null && people.length == 1) _choose(people.single);
  }

  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent || !(ModalRoute.of(context)?.isCurrent ?? false)) return false;
    if (event.logicalKey == LogicalKeyboardKey.backspace) {
      _delete();
      return true;
    }
    final typed = event.character;
    if (typed == null || !RegExp(r'^[0-9\u0660-\u0669]$').hasMatch(typed)) return false;
    _type(typed);
    return true;
  }

  bool get _isOpen => _chosen != null && !_chosen!.isStopped && !_checking && _left == Duration.zero;

  void _choose(Employee person) {
    if (_checking) return;
    _waiting?.cancel();
    setState(() {
      _chosen = person;
      _pin = '';
      _message = null;
      _left = Duration.zero;
    });
    unawaited(_lookAtWait(person));
  }

  Future<void> _lookAtWait(Employee person) async {
    final left = await _shop.people.waitLeft(person.id);
    if (mounted && _chosen?.id == person.id && left > Duration.zero) _wait(left);
  }

  void _wait(Duration left) {
    _waiting?.cancel();
    setState(() => _left = left);
    _waiting = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _left -= const Duration(seconds: 1));
      if (_left > Duration.zero) return;
      timer.cancel();
      setState(() => _left = Duration.zero);
    });
  }

  void _type(String digit) {
    if (!_isOpen) return;
    setState(() {
      _message = null;
      _pin += digit;
    });
    if (_pin.length == _chosen!.pinOwner.length) unawaited(_check());
  }

  void _delete() {
    if (_isOpen && _pin.isNotEmpty) setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  Future<void> _check() async {
    final person = _chosen!;
    final session = ShopScope.of(context).session;
    final strings = Strings.of(context);
    setState(() => _checking = true);
    SignInResult? result;
    try {
      result = await _shop.people.signIn(person.id, _pin);
    } on Object {
      result = null;
    }
    if (!mounted) return;
    setState(() {
      _checking = false;
      _pin = '';
      _message = switch (result) {
        null => strings.signInFailed,
        SignedIn() || MustWait() => null,
        WrongPin(:final wait) => wait == Duration.zero ? strings.pinWrong : null,
        PinStopped() => strings.pinStopped,
      };
    });
    switch (result) {
      case SignedIn(:final employee):
        session.signIn(employee);
      case WrongPin(:final wait) when wait > Duration.zero:
        _wait(wait);
      case MustWait(:final left):
        _wait(left);
      case _:
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: switch (_people) {
        null => const LoadingRows(),
        [] => const _Fetching(),
        final List<Employee> people => _signIn(context, people),
      },
    ),
  );

  Widget _signIn(BuildContext context, List<Employee> people) {
    final look = Look.of(context);
    final strings = Strings.of(context);
    final writer = Writing.of(context);
    final chosen = _chosen;
    final length = chosen?.pinOwner.length ?? 0;
    final message = switch (chosen) {
      null => strings.choosePerson,
      Employee(isStopped: true) => strings.pinStopped,
      _ when _left > Duration.zero => strings.pinWait(writer.countdown(_left)),
      _ when _checking => strings.pinChecking,
      _ => _message,
    };
    final isProblem = chosen != null && !_checking;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StreamBuilder(
          stream: _shopName,
          builder: (context, name) => Text(name.data ?? '', style: look.body.muted, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        Text(strings.whoIsWorking, style: look.screenTitle),
        const SizedBox(height: AppSpace.s12),
        LayoutBuilder(
          builder: (context, space) {
            const gap = AppSpace.s8;
            final width = (space.maxWidth - 2 * gap) / 3;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final person in people)
                  SizedBox(
                    width: width,
                    child: _Name(person: person, isChosen: person.id == chosen?.id, onTap: () => _choose(person)),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpace.s24),
        Text(chosen == null ? '' : strings.pinOf(chosen.name), style: look.strong, textAlign: TextAlign.center),
        const SizedBox(height: AppSpace.s12),
        Semantics(
          label: strings.pinProgress(writer.count(_pin.length), writer.count(length)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            textDirection: TextDirection.ltr,
            spacing: AppSpace.s16,
            children: [for (var i = 0; i < length; i += 1) _Dot(isFilled: i < _pin.length)],
          ),
        ),
        SizedBox(
          height: AppSpace.s32 * 2,
          child: Center(
            child: Semantics(
              liveRegion: true,
              child: Text(
                message ?? '',
                style: look.body.colored(message == null || !isProblem ? AppColor.textMuted : AppColor.bad),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
        DigitPad(enabled: _isOpen || _checking, onDigit: _type, onDelete: _delete),
        const SizedBox(height: AppSpace.s16),
        const Center(child: SyncLine()),
      ],
    );
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.all(AppSpace.s16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppPage.panelWidth - 2 * AppSpace.s32),
          child: content,
        ),
      ),
    );
  }
}

final class _Dot extends StatelessWidget {
  const _Dot({required this.isFilled});

  final bool isFilled;

  @override
  Widget build(BuildContext context) => Container(
    width: AppSpace.s16,
    height: AppSpace.s16,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: isFilled ? AppColor.primary : null,
      border: Border.all(color: isFilled ? AppColor.primary : AppColor.lineStrong, width: 2),
    ),
  );
}

final class _Name extends StatelessWidget {
  const _Name({required this.person, required this.isChosen, required this.onTap});

  final Employee person;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final strings = Strings.of(context);
    return Semantics(
      selected: isChosen,
      button: true,
      child: Material(
        color: isChosen ? AppColor.selected : AppColor.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          side: BorderSide(color: isChosen ? AppColor.primary : AppColor.lineStrong, width: isChosen ? 2 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: Look.of(context).density.row),
            child: Padding(
              padding: const EdgeInsetsDirectional.all(AppSpace.s8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    person.name,
                    style: look.strong.colored(isChosen ? AppColor.onSelected : AppColor.text),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    person.isOwner ? strings.roleOwner : strings.roleStaff,
                    style: look.small.colored(isChosen ? AppColor.onSelected : AppColor.textMuted),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A work device that has just joined holds nobody yet: the names arrive with the first exchange.
final class _Fetching extends StatefulWidget {
  const _Fetching();

  @override
  State<_Fetching> createState() => _FetchingState();
}

final class _FetchingState extends State<_Fetching> {
  var _trying = false;

  Future<void> _tryAgain() async {
    final sync = ShopScope.of(context).shop.sync;
    setState(() => _trying = true);
    final answered = sync.states.first.then((_) {}, onError: (_) {});
    sync.retryNow();
    // An attempt that fails at once would look like a button that does nothing.
    await Future.wait([answered, Future<void>.delayed(const Duration(seconds: 1))]);
    if (mounted) setState(() => _trying = false);
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final sync = ShopScope.of(context).shop.sync;
    return StreamBuilder(
      stream: sync.states,
      initialData: sync.state,
      builder: (context, state) {
        final SyncState(:stop, :isReachable) = state.requireData;
        if (stop == null && isReachable) return WaitingState(title: strings.fetchingShopTitle, body: strings.fetchingShopBody);
        // A sync that stopped does not go on by itself, so it must not look like waiting.
        final (title, body) = switch (stop) {
          null => (strings.fetchingShopFailedTitle, strings.fetchingShopFailedBody),
          SyncStop.notADevice => (strings.fetchingShopStoppedTitle, strings.fetchingShopUnknown),
          SyncStop.needsUpdate => (strings.fetchingShopStoppedTitle, strings.fetchingShopNeedsUpdate),
          SyncStop.cannotApply || SyncStop.copiedDevice => (strings.fetchingShopStoppedTitle, strings.fetchingShopUnreadable),
        };
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.all(AppSpace.s16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppPage.panelWidth),
              child: NoticeBand(
                kind: stop == null || stop == SyncStop.needsUpdate ? BandKind.warn : BandKind.bad,
                title: title,
                body: body,
                action: strings.tryAgain,
                busyLabel: strings.trying,
                busy: _trying,
                onAction: _tryAgain,
              ),
            ),
          ),
        );
      },
    );
  }
}
