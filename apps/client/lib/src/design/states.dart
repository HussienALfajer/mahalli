import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'controls.dart';
import 'look.dart';
import 'tokens.g.dart';

enum BandKind { bad, warn }

/// What went wrong or needs attention: what, why, and what to do now. It never looks like the empty state.
final class NoticeBand extends StatelessWidget {
  const NoticeBand({
    required this.title,
    required this.body,
    this.kind = BandKind.bad,
    this.action,
    this.onAction,
    this.busyLabel,
    this.busy = false,
    super.key,
  });

  final String title;
  final String body;
  final BandKind kind;
  final String? action;
  final VoidCallback? onAction;

  /// What the button says while [busy].
  final String? busyLabel;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final (ink, soft, icon) = switch (kind) {
      BandKind.bad => (AppColor.bad, AppColor.badSoft, Icons.error_outline),
      BandKind.warn => (AppColor.warn, AppColor.warnSoft, Icons.warning_amber_outlined),
    };
    return Semantics(
      liveRegion: true,
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(color: soft, borderRadius: BorderRadius.circular(AppRadius.panel)),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpace.s12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpace.s12,
            children: [
              Icon(icon, color: ink),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: look.strong.colored(ink)),
                    // Several things that happened stand apart.
                    for (final line in body.split('\n'))
                      Padding(
                        padding: const EdgeInsetsDirectional.only(top: AppSpace.s4),
                        child: Text(line, style: look.body),
                      ),
                    if (action case final String action)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(top: AppSpace.s8),
                        child: AppButton(action, kind: ButtonKind.outlined, busy: busy, busyLabel: busyLabel, onPressed: onAction),
                      ),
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

/// A place with nothing in it yet: what will appear here, and how to make the first one.
final class EmptyState extends StatelessWidget {
  const EmptyState({required this.icon, required this.title, this.body, super.key});

  final IconData icon;
  final String title;
  final String? body;

  @override
  Widget build(BuildContext context) => _Middle(
    mark: Icon(icon, size: _markSize),
    title: title,
    body: body,
  );
}

/// Something that takes longer than a moment. The mark moves, so that nobody takes it for a frozen screen.
final class WaitingState extends StatelessWidget {
  const WaitingState({required this.title, required this.body, super.key});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => _Middle(
    mark: const SizedBox.square(dimension: _markSize, child: CircularProgressIndicator()),
    title: title,
    body: body,
  );
}

const _markSize = AppSpace.s32 + AppSpace.s12;

final class _Middle extends StatelessWidget {
  const _Middle({required this.mark, required this.title, required this.body});

  final Widget mark;
  final String title;
  final String? body;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.all(AppSpace.s32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            mark,
            const SizedBox(height: AppSpace.s12),
            Text(title, style: look.sectionTitle, textAlign: TextAlign.center),
            if (body case final String body) Text(body, style: look.body.muted, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

/// Grey bars in the shape of the rows to come. They appear only when loading takes longer than a third of a second.
final class LoadingRows extends StatefulWidget {
  const LoadingRows({super.key});

  @override
  State<LoadingRows> createState() => _LoadingRowsState();
}

final class _LoadingRowsState extends State<LoadingRows> {
  var _shown = false;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 333), () => setState(() => _shown = true));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_shown) return const SizedBox.shrink();
    Widget bar(double part, double height) => FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: part,
      child: Container(
        height: height,
        decoration: BoxDecoration(color: AppColor.line, borderRadius: BorderRadius.circular(AppSpace.s4)),
      ),
    );
    return Padding(
      padding: const EdgeInsetsDirectional.all(AppSpace.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final part in [0.6, 0.45, 0.55]) ...[
            bar(part, AppSpace.s16),
            const SizedBox(height: AppSpace.s8),
            bar(part / 2, AppSpace.s12),
            const SizedBox(height: AppSpace.s24),
          ],
        ],
      ),
    );
  }
}
