import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:mahalli_sync/mahalli_sync.dart';

import '../app/scope.dart';
import '../design/controls.dart';
import '../design/look.dart';
import '../design/states.dart';
import '../l10n/generated/strings.dart';

/// One thing at a time: a form that is working takes no second press.
mixin Working<T extends StatefulWidget> on State<T> {
  bool working = false;

  /// What to tell the person when the work failed; null while there is nothing to tell.
  String? failure;

  Future<void> work(Future<void> Function() job, {required String Function(Object error) explain}) async {
    if (working) return;
    setState(() {
      working = true;
      failure = null;
    });
    String? problem;
    try {
      await job();
    } on Object catch (error) {
      problem = explain(error);
    }
    if (!mounted) return;
    setState(() {
      working = false;
      failure = problem;
    });
  }
}

/// Says at the top of a form that it was not saved. Whoever pressed the button may stand far below, so the form scrolls up.
final class FailureBand extends StatefulWidget {
  const FailureBand({required this.title, required this.body, super.key});

  final String title;
  final String body;

  @override
  State<FailureBand> createState() => _FailureBandState();
}

final class _FailureBandState extends State<FailureBand> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Scrollable.maybeOf(context)?.position.jumpTo(0);
    });
  }

  @override
  Widget build(BuildContext context) => NoticeBand(title: widget.title, body: widget.body);
}

/// Why the server, or the way to it, said no, and what to do now.
String explainServer(BuildContext context, Object error, {required bool bringsShop}) {
  final strings = Strings.of(context);
  return switch (error) {
    JoinRefusedByServer(:final reason) => switch (reason) {
      JoinRefusal.unknownCode => strings.refusedUnknownCode,
      JoinRefusal.usedCode => strings.refusedUsedCode,
      JoinRefusal.expiredCode => strings.refusedExpiredCode,
      JoinRefusal.codeIsForAFirstDevice => strings.refusedFirstDeviceCode,
      JoinRefusal.deviceHasAShop => bringsShop ? strings.refusedNotForFirstDevice : strings.refusedHasShop,
    },
    NotADevice() => strings.syncNotADeviceBody,
    Unreachable() => strings.serverUnreachable,
    ServerProblem() || FormatException() || MalformedMessage() || TypeError() => strings.serverAnsweredWrongly(strings.appName),
    _ => strings.notSaved(thisDevice(strings, isDesk: Look.of(context).isDesk)),
  };
}

/// Why a change of the staff was not saved.
String explainStaff(Strings strings, Object error, String device) => switch (error) {
  NotAllowed() => strings.noPermissionBody,
  NameRefused(problem: NameProblem.taken) => strings.employeeNameTaken,
  _ => strings.notSaved(device),
};

/// Digits only, in any of the three sets, and no more than the PIN has.
List<TextInputFormatter> pinFormatters(PinOwner owner) => [
  FilteringTextInputFormatter.allow(RegExp('[0-9\u0660-\u0669\u06F0-\u06F9]')),
  LengthLimitingTextInputFormatter(owner.length),
];

AppField pinField({
  required String key,
  required String label,
  required TextEditingController controller,
  required PinOwner owner,
  required VoidCallback onChanged,
  VoidCallback? onDone,
  String? help,
  String? error,
  bool autofocus = false,
}) => AppField(
  key: ValueKey(key),
  label: label,
  help: help,
  controller: controller,
  error: error,
  onChanged: (_) => onChanged(),
  onSubmitted: onDone == null ? null : (_) => onDone(),
  keyboard: TextInputType.number,
  formatters: pinFormatters(owner),
  isIdentifier: true,
  isSecret: true,
  autofocus: autofocus,
  action: onDone == null ? TextInputAction.next : TextInputAction.done,
);

/// The wait after too many wrong PINs, counted down on the screen.
mixin PinWait<T extends StatefulWidget> on State<T> {
  Timer? _waiting;
  Duration waitLeft = Duration.zero;

  @override
  void dispose() {
    _waiting?.cancel();
    super.dispose();
  }

  void startWait(Duration left) {
    _waiting?.cancel();
    setState(() => waitLeft = left);
    _waiting = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => waitLeft -= const Duration(seconds: 1));
      if (waitLeft > Duration.zero) return;
      timer.cancel();
      setState(() => waitLeft = Duration.zero);
    });
  }

  void endWait() {
    _waiting?.cancel();
    setState(() => waitLeft = Duration.zero);
  }
}
