import 'package:mahalli_data/mahalli_data.dart';
import 'package:material_ui/material_ui.dart';

import '../app/scope.dart';
import '../design/look.dart';
import '../design/states.dart';
import '../design/tokens.g.dart';
import '../l10n/generated/strings.dart';
import 'clock_screen.dart';

/// What somebody has to do before all is well again: a clock that is wrong, or a sync that stopped. Nothing otherwise.
final class Attention extends StatelessWidget {
  const Attention({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final shop = ShopScope.of(context).shop;
    return StreamBuilder(
      stream: shop.sync.states,
      initialData: shop.sync.state,
      builder: (context, state) {
        final bands = [
          if (shop.clock.problem case final ClockProblem problem) ClockBand(problem: problem),
          if (state.requireData.stop case final SyncStop stop)
            NoticeBand(
              title: switch (stop) {
                SyncStop.needsUpdate => strings.syncNeedsUpdateTitle,
                SyncStop.cannotApply => strings.syncCannotApplyTitle,
                SyncStop.copiedDevice => strings.syncCopiedTitle,
                SyncStop.notADevice => strings.syncNotADeviceTitle,
              },
              body: switch (stop) {
                SyncStop.needsUpdate => strings.syncNeedsUpdateBody,
                SyncStop.cannotApply => strings.syncCannotApplyBody,
                SyncStop.copiedDevice => strings.syncCopiedBody,
                SyncStop.notADevice => strings.syncNotADeviceBody,
              },
              kind: stop == SyncStop.needsUpdate ? BandKind.warn : BandKind.bad,
            ),
        ];
        if (bands.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: Look.of(context).isDesk
              ? const EdgeInsetsDirectional.only(top: AppSpace.s16)
              : const EdgeInsetsDirectional.all(AppSpace.s12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: AppSpace.s8, children: bands),
        );
      },
    );
  }
}

/// The clock of this device is not believed. Nothing is issued until a person sets it right (decision 0008).
final class ClockBand extends StatelessWidget {
  const ClockBand({required this.problem, this.refused, super.key});

  final ClockProblem problem;

  /// What was not done because of it. The screen that was refused then offers the clock itself, as its main button.
  final String? refused;

  static Future<void> setClock(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ClockScreen()));

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final device = thisDevice(strings, isDesk: Look.of(context).isDesk);
    final (title, body) = switch (problem) {
      ClockProblem.behindOwnRecords => (strings.clockWrongTitle(device), strings.clockBehindBody),
      ClockProblem.differsFromServer => (strings.clockWrongTitle(device), strings.clockDiffersBody),
      ClockProblem.correctionOutdated => (strings.clockChangedTitle, strings.clockChangedBody(device)),
    };
    if (refused case final String refused) return NoticeBand(title: refused, body: '$title. $body');
    return NoticeBand(kind: BandKind.warn, title: title, body: body, action: strings.setClock, onAction: () => setClock(context));
  }
}
