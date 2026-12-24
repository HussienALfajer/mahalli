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
  const Attention({this.refused, this.failure, super.key});

  /// What was just not done on this page because of the clock.
  final String? refused;

  /// What was just not saved on this page for another reason.
  final Widget? failure;

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final shop = ShopScope.of(context).shop;
    return StreamBuilder(
      stream: shop.sync.states,
      initialData: shop.sync.state,
      builder: (context, state) {
        final bands = [
          ?failure,
          if (shop.clock.problem case final ClockProblem problem) ClockBand(problem: problem, refused: refused, offersClock: true),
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
              : const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s16, vertical: AppSpace.s12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: AppSpace.s8, children: bands),
        );
      },
    );
  }
}

/// The clock of this device is not believed. Nothing is issued until a person sets it right (decision 0008).
final class ClockBand extends StatelessWidget {
  const ClockBand({required this.problem, this.refused, this.offersClock = false, super.key});

  final ClockProblem problem;

  /// What was not done because of it.
  final String? refused;

  /// Whether the way to the clock stands in the band. A form that was refused offers it as its main button instead.
  final bool offersClock;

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
    return NoticeBand(
      kind: refused == null ? BandKind.warn : BandKind.bad,
      title: refused ?? title,
      body: refused == null ? body : '$title. $body',
      action: offersClock ? strings.setClock : null,
      onAction: offersClock ? () => setClock(context) : null,
    );
  }
}
