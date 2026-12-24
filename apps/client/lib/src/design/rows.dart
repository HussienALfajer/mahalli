import 'package:material_ui/material_ui.dart';

import '../l10n/generated/strings.dart';
import 'controls.dart';
import 'look.dart';
import 'status.dart';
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

/// A surface that can be pressed and has no edge of its own: a row, an entry of the menu. The ring of the keyboard stands
/// inside it, because a panel would cut it off outside.
final class PressArea extends StatefulWidget {
  const PressArea({required this.onTap, required this.child, this.isChosen = false, this.states, super.key});

  final VoidCallback onTap;
  final Widget child;
  final bool isChosen;

  /// Lets the component sheet show a state without a pointer or a keyboard.
  final WidgetStatesController? states;

  @override
  State<PressArea> createState() => _PressAreaState();
}

final class _PressAreaState extends State<PressArea> {
  static const _ring = 3.0;
  static final _fill = byState(AppColor.surface, hovered: AppColor.page, pressed: AppColor.selected);

  late final _states = widget.states ?? WidgetStatesController();

  @override
  void dispose() {
    if (widget.states == null) _states.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      selected: widget.isChosen,
      child: Material(
        color: AppColor.surface,
        child: InkWell(
          onTap: widget.onTap,
          statesController: _states,
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          child: ValueListenableBuilder(
            valueListenable: _states,
            builder: (context, states, child) => Container(
              color: widget.isChosen ? AppColor.selected : _fill.resolve(states),
              foregroundDecoration: BoxDecoration(
                border: states.contains(WidgetState.focused) && FocusManager.instance.highlightMode == FocusHighlightMode.traditional
                    ? Border.all(color: AppColor.primary, width: _ring)
                    : null,
              ),
              child: child,
            ),
            child: widget.child,
          ),
        ),
      ),
    ),
  );
}

/// A row that opens something: a line of the home, a person, a setting.
final class LinkRow extends StatelessWidget {
  const LinkRow({
    required this.title,
    required this.onTap,
    this.icon,
    this.kind = StatusKind.quiet,
    this.about,
    this.chips = const [],
    this.count,
    this.isAction = false,
    this.button,
    this.states,
    super.key,
  });

  final String title;
  final VoidCallback onTap;
  final IconData? icon;

  /// The colour of the icon: what the row asks of the person who reads it.
  final StatusKind kind;
  final String? about;
  final List<Widget> chips;

  /// How many there are, already written.
  final String? count;

  /// It does something at once instead of opening a page, so it has no arrow.
  final bool isAction;

  /// Below the words: what can be done about it without opening anything. The rest of the row still opens it.
  final AppButton? button;

  /// Lets the component sheet show a state without a pointer or a keyboard.
  final WidgetStatesController? states;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final marks = chips.isEmpty ? null : Wrap(spacing: AppSpace.s8, runSpacing: AppSpace.s4, children: chips);
    final row = PressArea(
      onTap: onTap,
      states: states,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: look.density.row),
        child: Padding(
          padding: _sides.add(const EdgeInsetsDirectional.symmetric(vertical: AppSpace.s8)),
          child: Row(
            spacing: AppSpace.s16,
            children: [
              if (icon case final IconData icon) Icon(icon, color: kind.ink),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: look.strong),
                    if (about case final String about) Text(about, style: look.small.muted),
                    if (marks != null && !look.isDesk)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(top: AppSpace.s4),
                        child: marks,
                      ),
                  ],
                ),
              ),
              if (marks != null && look.isDesk) marks,
              if (count case final String count) Text(count, style: look.strong),
              // The arrow turns by itself in a right-to-left screen.
              if (!isAction) const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
    if (button == null) return row;
    return ColoredBox(
      color: AppColor.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          row,
          Padding(
            // Under the words, not under the icon.
            padding: EdgeInsetsDirectional.fromSTEB(
              AppSpace.s16 + (icon == null ? 0 : AppSpace.s24 + AppSpace.s16),
              0,
              AppSpace.s16,
              AppSpace.s12,
            ),
            child: button,
          ),
        ],
      ),
    );
  }
}

/// Something that is on or off, or what it is for somebody who may not change it.
final class SwitchRow extends StatelessWidget {
  const SwitchRow({required this.label, required this.value, required this.onChanged, this.note, super.key});

  final String label;
  final bool value;

  /// Null: the value stands there as a word.
  final ValueChanged<bool>? onChanged;

  /// Below the label: why it cannot be changed, or what it does. The label of one that can be changed is then as strong as
  /// the title of a [LinkRow] with two lines.
  final String? note;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final strings = Strings.of(context);
    final change = onChanged;
    final row = ConstrainedBox(
      constraints: BoxConstraints(minHeight: look.density.row),
      child: Padding(
        padding: _sides.add(const EdgeInsetsDirectional.symmetric(vertical: AppSpace.s8)),
        child: Row(
          spacing: AppSpace.s16,
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: note != null && change != null ? look.strong : look.body),
                  if (note case final String note) Text(note, style: look.small.muted),
                ],
              ),
            ),
            if (change == null)
              Text(value ? strings.yes : strings.no, style: look.strong)
            else
              // The whole row is the target; the switch only shows the value.
              ExcludeFocus(
                child: IgnorePointer(
                  child: Switch(value: value, onChanged: change),
                ),
              ),
          ],
        ),
      ),
    );
    if (change == null) return MergeSemantics(child: row);
    return PressArea(onTap: () => change(!value), child: row);
  }
}
