import 'package:material_ui/material_ui.dart';

import 'look.dart';
import 'tokens.g.dart';

const _sides = EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s16);

/// The titles above the columns of a list or a table: white, small, with a strong line below.
final class ListHead extends StatelessWidget {
  const ListHead({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(minHeight: Look.of(context).density.head),
    padding: _sides,
    alignment: AlignmentDirectional.center,
    decoration: const BoxDecoration(
      color: AppColor.surface,
      border: BorderDirectional(bottom: BorderSide(color: AppColor.lineStrong)),
    ),
    child: child,
  );
}

/// One row of a list or a table. The chosen one is grey and has a black bar at its start, so that it is found on a screen
/// that hardly shows the grey.
final class ListRow extends StatelessWidget {
  const ListRow({required this.child, this.isChosen = false, super.key});

  static const _bar = 4.0;

  final Widget child;
  final bool isChosen;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: isChosen,
    child: Container(
      constraints: BoxConstraints(minHeight: Look.of(context).density.row),
      padding: _sides,
      alignment: AlignmentDirectional.center,
      foregroundDecoration: isChosen
          ? const BoxDecoration(
              border: BorderDirectional(
                start: BorderSide(color: AppColor.primary, width: _bar),
              ),
            )
          : null,
      color: isChosen ? AppColor.selected : AppColor.surface,
      child: child,
    ),
  );
}
