import 'dart:async';

import 'package:flutter/services.dart';
import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:mahalli_sync/mahalli_sync.dart';
import 'package:material_ui/material_ui.dart';

import '../app/scope.dart';
import '../design/controls.dart';
import '../design/look.dart';
import '../design/page.dart';
import '../design/states.dart';
import '../design/tokens.g.dart';
import '../design/values.dart';
import '../design/writing.dart';
import '../l10n/generated/strings.dart';
import 'form_support.dart';

/// Hands over an open shop. [person] is somebody who has just proved who they are; without one, sign-in comes next.
typedef OnReady = Future<void> Function(Shop shop, Employee? person);

/// A work device that holds nothing yet: create a shop, or join one.
final class StartScreen extends StatelessWidget {
  const StartScreen({required this.store, required this.onReady, super.key});

  final DeviceStore store;
  final OnReady onReady;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final strings = Strings.of(context);
    void open(Widget screen) => unawaited(Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen)));
    return AppPage(
      title: strings.startTitle(strings.appName),
      children: [
        Text(strings.startQuestion(thisDevice(strings, isDesk: look.isDesk)), style: look.body),
        _Choice(
          icon: Icons.add_business_outlined,
          title: strings.createShop,
          about: strings.createShopAbout,
          onTap: () => open(CreateShopScreen(store: store, onReady: onReady)),
        ),
        _Choice(
          icon: Icons.group_add_outlined,
          title: strings.joinShop,
          about: strings.joinShopAbout,
          onTap: () => open(JoinShopScreen(store: store, onReady: onReady)),
        ),
      ],
    );
  }
}

final class _Choice extends StatelessWidget {
  const _Choice({required this.icon, required this.title, required this.about, required this.onTap});

  final IconData icon;
  final String title;
  final String about;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Material(
      color: AppColor.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.panel),
        side: const BorderSide(color: AppColor.lineStrong),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpace.s16),
          child: Row(
            spacing: AppSpace.s16,
            children: [
              Icon(icon, color: AppColor.primary, size: AppSpace.s32),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: look.sectionTitle),
                    Text(about, style: look.body.muted),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The first work device of a shop. Nothing here needs a connection.
final class CreateShopScreen extends StatefulWidget {
  const CreateShopScreen({required this.store, required this.onReady, super.key});

  final DeviceStore store;
  final OnReady onReady;

  @override
  State<CreateShopScreen> createState() => _CreateShopScreenState();
}

final class _CreateShopScreenState extends State<CreateShopScreen> with Working {
  final _shopName = TextEditingController();
  final _ownerName = TextEditingController();
  final _pin = TextEditingController();
  final _pinAgain = TextEditingController();

  /// Errors appear at the first try to save and then follow what is typed.
  var _tried = false;

  @override
  void dispose() {
    for (final controller in [_shopName, _ownerName, _pin, _pinAgain]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final digits = Writing.of(context).count(PinOwner.owner.length);
    final pin = westernDigits(_pin.text);
    final shopNameError = _shopName.text.trim().isEmpty ? strings.shopNameMissing : null;
    final ownerNameError = _ownerName.text.trim().isEmpty ? strings.ownerNameMissing : null;
    final pinError = switch (checkNewPin(pin, PinOwner.owner)) {
      PinProblem.wrongLength => strings.pinWrongLength(digits),
      PinProblem.tooEasy => strings.pinTooEasy,
      null => null,
    };
    final againError = westernDigits(_pinAgain.text) == pin ? null : strings.pinsDiffer;
    final isGood = [shopNameError, ownerNameError, pinError, againError].every((error) => error == null);

    Future<void> create() async {
      setState(() => _tried = true);
      if (!isGood) return;
      final device = thisDevice(strings, isDesk: Look.of(context).isDesk);
      await work(() async {
        final shop = await widget.store.createShop(shopName: _shopName.text.trim(), ownerName: _ownerName.text.trim(), ownerPin: pin);
        await widget.onReady(shop, (await shop.people.watch().first).single);
      }, explain: (_) => strings.createShopFailedBody(device));
    }

    void changed(String _) => setState(() {});
    final pinFormat = [
      FilteringTextInputFormatter.allow(RegExp('[0-9\u0660-\u0669\u06F0-\u06F9]')),
      LengthLimitingTextInputFormatter(PinOwner.owner.length),
    ];
    return AppPage(
      title: strings.createShop,
      main: AppButton(strings.createShop, busy: working, busyLabel: strings.creatingShop, onPressed: create),
      children: [
        if (failure case final String failure) NoticeBand(title: strings.createShopFailedTitle, body: failure),
        AppField(
          key: const ValueKey('shopName'),
          label: strings.shopName,
          help: strings.shopNameHelp,
          error: _tried ? shopNameError : null,
          controller: _shopName,
          onChanged: changed,
          autofocus: true,
        ),
        AppField(
          key: const ValueKey('ownerName'),
          label: strings.ownerName,
          error: _tried ? ownerNameError : null,
          controller: _ownerName,
          onChanged: changed,
        ),
        AppField(
          key: const ValueKey('ownerPin'),
          label: strings.ownerPin,
          help: strings.ownerPinHelp(digits),
          error: _tried ? pinError : null,
          controller: _pin,
          onChanged: changed,
          keyboard: TextInputType.number,
          formatters: pinFormat,
          isIdentifier: true,
          isSecret: true,
        ),
        AppField(
          key: const ValueKey('ownerPinAgain'),
          label: strings.ownerPinAgain,
          help: strings.ownerPinAgainHelp,
          error: _tried && pinError == null ? againError : null,
          controller: _pinAgain,
          onChanged: changed,
          onSubmitted: (_) => create(),
          keyboard: TextInputType.number,
          formatters: pinFormat,
          isIdentifier: true,
          isSecret: true,
          action: TextInputAction.done,
        ),
      ],
    );
  }
}

/// The address of the server and a joining code, typed as they are shown elsewhere.
mixin ServerFields<T extends StatefulWidget> on Working<T> {
  final address = TextEditingController();
  final code = TextEditingController();
  var tried = false;

  Uri? get server => readServerAddress(address.text);
  String? get readCode => JoiningCode.read(code.text);
  bool get isComplete => server != null && readCode != null;

  @override
  void dispose() {
    address.dispose();
    code.dispose();
    super.dispose();
  }

  List<Widget> serverFields(BuildContext context, {required VoidCallback onDone}) {
    final strings = Strings.of(context);
    final letters = Writing.of(context).count(JoiningCode.length);
    void changed(String _) => setState(() {});
    return [
      AppField(
        key: const ValueKey('serverAddress'),
        label: strings.serverAddress,
        help: strings.serverAddressHelp,
        error: tried && server == null ? strings.serverAddressWrong : null,
        controller: address,
        onChanged: changed,
        keyboard: TextInputType.url,
        isIdentifier: true,
        autofocus: true,
      ),
      AppField(
        key: const ValueKey('joiningCode'),
        label: strings.joiningCode,
        help: strings.joiningCodeHelp(letters, ValueWriter.identifier(JoiningCode.show('K7QM4XRD'))),
        error: tried && readCode == null ? strings.joiningCodeWrong(letters) : null,
        controller: code,
        onChanged: changed,
        onSubmitted: (_) => onDone(),
        keyboard: TextInputType.visiblePassword,
        isIdentifier: true,
        action: TextInputAction.done,
      ),
    ];
  }
}

/// One more work device of a shop that exists. The only step that needs a connection.
final class JoinShopScreen extends StatefulWidget {
  const JoinShopScreen({required this.store, required this.onReady, super.key});

  final DeviceStore store;
  final OnReady onReady;

  @override
  State<JoinShopScreen> createState() => _JoinShopScreenState();
}

final class _JoinShopScreenState extends State<JoinShopScreen> with Working, ServerFields {
  Future<void> _join() async {
    setState(() => tried = true);
    if (!isComplete) return;
    await work(() async {
      final shop = await widget.store.joinShop(server: server!, code: readCode!);
      await widget.onReady(shop, null);
    }, explain: (error) => explainServer(context, error, bringsShop: false));
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    return AppPage(
      title: strings.joinShop,
      main: AppButton(strings.join, busy: working, busyLabel: strings.joining, onPressed: _join),
      children: [
        if (failure case final String failure) NoticeBand(title: strings.joinFailedTitle, body: failure),
        Text(strings.joinShopSteps(strings.addWorkDevice, strings.connectShop), style: Look.of(context).body),
        ...serverFields(context, onDone: _join),
      ],
    );
  }
}

/// Moves a shop from this one device to the server, so that other work devices can join it.
final class ConnectScreen extends StatefulWidget {
  const ConnectScreen({super.key});

  @override
  State<ConnectScreen> createState() => _ConnectScreenState();
}

final class _ConnectScreenState extends State<ConnectScreen> with Working, ServerFields {
  Future<void> _connect() async {
    setState(() => tried = true);
    if (!isComplete) return;
    final shop = ShopScope.of(context).shop;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final connected = Strings.of(context).connected;
    await work(() async {
      await shop.connect(server: server!, code: readCode!);
      navigator.pop();
      showMessage(messenger, connected);
    }, explain: (error) => explainServer(context, error, bringsShop: true));
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final strings = Strings.of(context);
    return AppPage(
      title: strings.connectShop,
      main: AppButton(strings.connect, busy: working, busyLabel: strings.connecting, onPressed: _connect),
      children: [
        Text(strings.connectShopAbout(thisDevice(strings, isDesk: look.isDesk)), style: look.body),
        if (failure case final String failure) NoticeBand(title: strings.connectFailedTitle, body: failure),
        ...serverFields(context, onDone: _connect),
      ],
    );
  }
}
