import 'dart:async';

import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_sync/mahalli_sync.dart';
import 'package:material_ui/material_ui.dart';

import '../app/scope.dart';
import '../design/controls.dart';
import '../design/look.dart';
import '../design/page.dart';
import '../design/states.dart';
import '../design/values.dart';
import '../design/writing.dart';
import '../l10n/generated/strings.dart';
import 'form_support.dart';

/// The address and the code that one more work device joins with. The QR code of decision 0011 comes with D-09, which
/// chooses the library that draws it.
final class JoiningCodeScreen extends StatefulWidget {
  const JoiningCodeScreen({super.key});

  @override
  State<JoiningCodeScreen> createState() => _JoiningCodeScreenState();
}

final class _JoiningCodeScreenState extends State<JoiningCodeScreen> with Working {
  late final _shop = ShopScope.of(context).shop;
  late final Timer _tick;
  String? _code;
  var _hadOne = false;
  Uri? _server;

  /// When the code came, as uptime: it goes on while a phone sleeps.
  Duration _since = Duration.zero;

  Duration get _left => JoiningCode.validFor - (_shop.clock.uptime() - _since);

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_ask()));
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  Future<void> _ask() => work(
    () async {
      _code = null;
      final code = await _shop.newJoiningCode();
      _server = await _shop.server();
      _code = code;
      _since = _shop.clock.uptime();
      _hadOne = true;
    },
    explain: (error) => switch (error) {
      // The address was typed long ago and works, so only the connection can be the matter.
      Unreachable() => Strings.of(context).codeUnreachable,
      _ => explainServer(context, error, bringsShop: true),
    },
  );

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final strings = Strings.of(context);
    final code = _code;
    final isValid = code != null && _left > Duration.zero;
    return AppPage(
      title: strings.addWorkDevice,
      main: isValid
          ? null
          : AppButton(
              _hadOne || failure == null ? strings.newCode : strings.tryAgain,
              busy: working,
              busyLabel: strings.makingCode,
              onPressed: _ask,
            ),
      children: [
        if (failure case final String failure) FailureBand(title: strings.codeFailedTitle, body: failure),
        if (code != null && !isValid) NoticeBand(kind: BandKind.warn, title: strings.codeExpiredTitle, body: strings.codeExpiredBody),
        if (isValid) ...[
          Text(strings.addWorkDeviceSteps(strings.appName), style: look.body),
          ShownValue(label: strings.serverAddress, value: '$_server'.replaceFirst('https://', ''), style: look.strong),
          ShownValue(label: strings.joiningCode, value: JoiningCode.show(code), style: look.amount),
          Text(strings.codeValidFor(Writing.of(context).countdown(_left)), style: look.small.muted),
        ],
      ],
    );
  }
}
