import 'package:flutter/widgets.dart';
import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_sync/mahalli_sync.dart';

import '../app/scope.dart';
import '../design/look.dart';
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
