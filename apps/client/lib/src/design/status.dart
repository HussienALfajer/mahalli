import 'package:material_ui/material_ui.dart';

import 'look.dart';
import 'tokens.g.dart';

/// What a status asks of the person who reads it. Only the last three have a colour.
enum StatusKind {
  /// The usual state, or nothing begun yet: plain words.
  quiet,

  /// Somebody is working on it, or something worth knowing without hurry.
  work,

  /// It waits for a person or a thing.
  waiting,
  done,

  /// Late, missing, cancelled.
  bad;

  /// The colour of its words and its icon.
  Color get ink => switch (this) {
    quiet => AppColor.textMuted,
    work => AppColor.text,
    waiting => AppColor.warn,
    done => AppColor.ok,
    bad => AppColor.bad,
  };
}

/// A status in one or two words. It is never told by its colour alone: the icon and the word say it too.
final class StatusChip extends StatelessWidget {
  const StatusChip(this.label, {required this.kind, this.icon, super.key});

  final String label;
  final StatusKind kind;

  /// Where the icon of the [kind] says too little: a truck for a device at another workshop.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final ink = kind.ink;
    final (fill, edge, usual) = switch (kind) {
      StatusKind.quiet => (null, null, Icons.circle_outlined),
      StatusKind.work => (AppColor.surface, AppColor.text, Icons.build_outlined),
      StatusKind.waiting => (AppColor.warnSoft, AppColor.warnSoft, Icons.schedule_outlined),
      StatusKind.done => (AppColor.okSoft, AppColor.okSoft, Icons.check),
      StatusKind.bad => (AppColor.badSoft, AppColor.badSoft, Icons.error_outline),
    };
    return Container(
      padding: edge == null ? null : const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s8, vertical: 2),
      decoration: edge == null
          ? null
          : BoxDecoration(
              color: fill,
              border: Border.all(color: edge),
              borderRadius: BorderRadius.circular(AppRadius.chip),
            ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpace.s4,
        children: [
          Icon(icon ?? usual, size: AppSpace.s16, color: ink),
          Flexible(child: Text(label, style: Look.of(context).small.colored(ink))),
        ],
      ),
    );
  }
}
