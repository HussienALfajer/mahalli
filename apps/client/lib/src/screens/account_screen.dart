import 'dart:async';

import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:material_ui/material_ui.dart';

import '../app/scope.dart';
import '../design/controls.dart';
import '../design/look.dart';
import '../design/page.dart';
import '../design/rows.dart';
import '../design/states.dart';
import '../design/values.dart';
import '../design/writing.dart';
import '../l10n/generated/strings.dart';
import 'form_support.dart';
import 'frame.dart';
import 'words.dart';

/// The person who is working, about themselves.
final class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  static const name = 'account';
  static Route<void> route() => MaterialPageRoute<void>(
    settings: const RouteSettings(name: name),
    builder: (_) => const AccountScreen(),
  );

  @override
  Widget build(BuildContext context) => PersonBuilder(
    builder: (context, person, _) {
      final look = Look.of(context);
      final strings = Strings.of(context);
      return AppPage(
        title: strings.account,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(person.name, style: look.sectionTitle),
              Text(strings.role(person.role), style: look.body.muted),
            ],
          ),
          Panel(
            child: LinkRow(
              icon: Icons.password_outlined,
              title: strings.changePin,
              onTap: () => unawaited(Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ChangePinScreen()))),
            ),
          ),
        ],
      );
    },
  );
}

/// A new PIN, typed twice.
mixin _NewPin<T extends StatefulWidget> on Working<T> {
  final pin = TextEditingController();
  final pinAgain = TextEditingController();
  var tried = false;

  String get typedPin => westernDigits(pin.text);

  @override
  void dispose() {
    pin.dispose();
    pinAgain.dispose();
    super.dispose();
  }

  bool isGood(PinOwner owner) => checkNewPin(typedPin, owner) == null && westernDigits(pinAgain.text) == typedPin;

  List<Widget> newPinFields(BuildContext context, PinOwner owner, {required VoidCallback onDone, String? refused, bool autofocus = false}) {
    final strings = Strings.of(context);
    final problem = switch (checkNewPin(typedPin, owner)) {
      PinProblem.wrongLength => strings.pinWrongLength(Writing.of(context).count(owner.length)),
      PinProblem.tooEasy => strings.pinTooEasy,
      null => refused,
    };
    return [
      pinField(
        key: 'newPin',
        label: strings.newPin,
        controller: pin,
        owner: owner,
        error: tried ? problem : null,
        onChanged: () => setState(() {}),
        autofocus: autofocus,
      ),
      pinField(
        key: 'newPinAgain',
        label: strings.pinAgain,
        controller: pinAgain,
        owner: owner,
        error: tried && problem == null && westernDigits(pinAgain.text) != typedPin ? strings.pinsDiffer : null,
        onChanged: () => setState(() {}),
        onDone: onDone,
      ),
    ];
  }
}

/// After a temporary PIN nothing opens before this.
final class ChoosePinScreen extends StatefulWidget {
  const ChoosePinScreen({super.key});

  @override
  State<ChoosePinScreen> createState() => _ChoosePinScreenState();
}

final class _ChoosePinScreenState extends State<ChoosePinScreen> with Working, _NewPin {
  /// The one that turned out to be the temporary PIN.
  String? _temporary;

  Future<void> _save() async {
    final ShopScope(:shop, :session, :person) = ShopScope.of(context);
    setState(() => tried = true);
    if (!isGood(person.pinOwner)) return;
    final strings = Strings.of(context);
    final device = thisDevice(strings, isDesk: Look.of(context).isDesk);
    final chosen = typedPin;
    await work(() async {
      if (await shop.people.isPresentPin(person.id, chosen)) {
        _temporary = chosen;
        return;
      }
      try {
        await shop.people.chooseOwnPin(by: person, pin: chosen);
        session.ownPinChosen();
      } on NotAllowed {
        // It stopped on another work device meanwhile.
        session.signOut();
      }
    }, explain: (_) => strings.notSaved(device));
  }

  @override
  Widget build(BuildContext context) => PersonBuilder(
    builder: (context, person, _) {
      final strings = Strings.of(context);
      return AppPage(
        title: strings.chooseOwnPin,
        main: AppButton(strings.savePinAndEnter, busy: working, busyLabel: strings.saving, onPressed: _save),
        children: [
          Text(strings.chooseOwnPinAbout, style: Look.of(context).body),
          if (failure case final String failure) NoticeBand(title: strings.notSavedYet, body: failure),
          ...newPinFields(
            context,
            person.pinOwner,
            autofocus: true,
            refused: _temporary != null && typedPin == _temporary ? strings.pinIsTemporary : null,
            onDone: _save,
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppButton(strings.signOut, kind: ButtonKind.text, onPressed: ShopScope.of(context).session.signOut),
          ),
        ],
      );
    },
  );
}

/// Another PIN, after the present one. A wrong one counts like a wrong one at the sign-in.
final class ChangePinScreen extends StatefulWidget {
  const ChangePinScreen({super.key});

  @override
  State<ChangePinScreen> createState() => _ChangePinScreenState();
}

final class _ChangePinScreenState extends State<ChangePinScreen> with Working, _NewPin, PinWait {
  final _present = TextEditingController();
  var _isWrong = false;

  @override
  void initState() {
    super.initState();
    unawaited(_lookAtWait());
  }

  @override
  void dispose() {
    _present.dispose();
    super.dispose();
  }

  Future<void> _lookAtWait() async {
    final ShopScope(:shop, :person) = ShopScope.of(context);
    final left = await shop.people.waitLeft(person.id);
    if (mounted && left > Duration.zero) startWait(left);
  }

  Future<void> _save() async {
    final ShopScope(:shop, :session, :person) = ShopScope.of(context);
    setState(() {
      tried = true;
      _isWrong = false;
    });
    if (waitLeft > Duration.zero || _present.text.isEmpty || !isGood(person.pinOwner)) return;
    final strings = Strings.of(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final device = thisDevice(strings, isDesk: Look.of(context).isDesk);
    await work(() async {
      final result = await shop.people.changeOwnPin(by: person, present: westernDigits(_present.text), pin: typedPin);
      if (!mounted) return;
      switch (result) {
        case SignedIn():
          navigator.pop();
          showMessage(messenger, strings.pinChanged);
        case WrongPin(:final wait):
          _isWrong = true;
          _present.clear();
          if (wait > Duration.zero) startWait(wait);
        case MustWait(:final left):
          startWait(left);
        case PinStopped():
          session.signOut();
          showMessage(messenger, strings.pinStopped, isNotice: true);
        case Suspended():
          session.signOut();
      }
    }, explain: (_) => strings.notSaved(device));
  }

  @override
  Widget build(BuildContext context) => PersonBuilder(
    builder: (context, person, _) {
      final strings = Strings.of(context);
      final mustWait = waitLeft > Duration.zero;
      return LeaveGuard(
        isDirty: [_present, pin, pinAgain].any((field) => field.text.isNotEmpty),
        child: AppPage(
          title: strings.changePin,
          main: AppButton(
            strings.savePin,
            busy: working,
            busyLabel: strings.saving,
            whyNot: mustWait ? strings.pinWait(Writing.of(context).countdown(waitLeft)) : null,
            onPressed: mustWait ? null : _save,
          ),
          children: [
            if (failure case final String failure) NoticeBand(title: strings.notSavedYet, body: failure),
            pinField(
              key: 'presentPin',
              label: strings.presentPin,
              controller: _present,
              owner: person.pinOwner,
              error: _isWrong
                  ? strings.presentPinWrong
                  : tried && _present.text.isEmpty
                  ? strings.pinWrongLength(Writing.of(context).count(person.pinOwner.length))
                  : null,
              onChanged: () => setState(() => _isWrong = false),
              autofocus: true,
            ),
            ...newPinFields(context, person.pinOwner, onDone: _save),
          ],
        ),
      );
    },
  );
}
