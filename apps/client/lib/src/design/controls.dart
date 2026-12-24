import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/session.dart';
import '../l10n/generated/strings.dart';
import 'look.dart';
import 'tokens.g.dart';

/// [main] is the next step and stands once on a screen. [danger] cancels or deletes; [dangerConfirm] is its answer inside
/// the question that follows, and stands nowhere else.
enum ButtonKind { main, outlined, text, danger, dangerConfirm }

/// Inside it, a button has the size of the one that finishes the work of a screen.
final class FinishArea extends InheritedWidget {
  const FinishArea({required super.child, super.key});

  static bool _isAround(BuildContext context) => context.dependOnInheritedWidgetOfExactType<FinishArea>() != null;

  @override
  bool updateShouldNotify(FinishArea old) => false;
}

/// A button. While [busy] it keeps its width, shows progress and cannot be pressed twice.
final class AppButton extends StatelessWidget {
  const AppButton(
    this.label, {
    required this.onPressed,
    this.kind = ButtonKind.main,
    this.icon,
    this.busy = false,
    this.busyLabel,
    this.whyNot,
    this.shortcut,
    this.states,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final ButtonKind kind;
  final IconData? icon;
  final bool busy;
  final String? busyLabel;

  /// What is missing before it can be pressed. It stands below the button for as long as [onPressed] is null.
  final String? whyNot;

  /// The key of a keyboard that does the same. It is shown on Windows only, and the screen listens for it.
  final String? shortcut;

  /// Lets the component sheet show a state without a pointer or a keyboard.
  final WidgetStatesController? states;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final child = Stack(
      alignment: AlignmentDirectional.center,
      children: [
        _face(!busy, icon == null ? null : Icon(icon, size: AppSpace.s24), label, look.isDesk ? shortcut : null),
        if (busyLabel case final String busyLabel) _face(busy, const _Turning(), busyLabel, null),
      ],
    );
    // Busy is not disabled: it keeps its colours, and a press does nothing.
    final press = busy ? () {} : onPressed;
    final size = FinishArea._isAround(context)
        ? ButtonStyle(minimumSize: WidgetStatePropertyAll(Size(look.density.smallestTarget, look.density.finish)))
        : const ButtonStyle();
    final button = switch (kind) {
      ButtonKind.main => FilledButton(onPressed: press, statesController: states, style: size, child: child),
      ButtonKind.outlined => OutlinedButton(onPressed: press, statesController: states, style: size, child: child),
      ButtonKind.text => TextButton(onPressed: press, statesController: states, style: size, child: child),
      ButtonKind.danger => TextButton(
        onPressed: press,
        statesController: states,
        style: size.merge(
          ButtonStyle(
            textStyle: underlined(look, AppColor.bad),
            shape: buttonShape(ring: AppColor.bad),
            backgroundColor: byState(Colors.transparent, hovered: AppColor.badSoft),
            foregroundColor: byState(AppColor.bad, pressed: AppColor.badPressed, disabled: AppColor.textMuted),
          ),
        ),
        child: child,
      ),
      ButtonKind.dangerConfirm => FilledButton(
        onPressed: press,
        statesController: states,
        style: size.merge(
          ButtonStyle(
            shape: buttonShape(ring: AppColor.bad),
            backgroundColor: byState(AppColor.bad, hovered: AppColor.badPressed, disabled: AppColor.sunken),
            foregroundColor: byState(AppColor.onBad, disabled: AppColor.textMuted),
          ),
        ),
        child: child,
      ),
    };
    if (whyNot case final String whyNot when press == null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpace.s8,
        children: [
          button,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpace.s8,
            children: [
              const Icon(Icons.info_outline, size: AppSpace.s16 + AppSpace.s4),
              Expanded(child: Text(whyNot, style: look.small)),
            ],
          ),
        ],
      );
    }
    return button;
  }

  static Widget _face(bool shown, Widget? mark, String text, String? key) => Visibility(
    visible: shown,
    maintainSize: true,
    maintainAnimation: true,
    maintainState: true,
    // The hidden face keeps its size and stands still: a turning mark that nobody sees would redraw the screen for ever.
    child: TickerMode(
      enabled: shown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpace.s8,
        children: [
          ?mark,
          Flexible(child: Text(text, textAlign: TextAlign.center)),
          if (key != null) _Key(key),
        ],
      ),
    ),
  );
}

/// The name of a key, in an outline of the colour around it.
final class _Key extends StatelessWidget {
  const _Key(this.name);

  final String name;

  @override
  Widget build(BuildContext context) {
    final ink = DefaultTextStyle.of(context).style.color!;
    return ExcludeSemantics(
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s4),
        decoration: BoxDecoration(
          border: Border.all(color: ink),
          borderRadius: BorderRadius.circular(AppRadius.chip),
        ),
        child: Text(name, style: Look.of(context).small.colored(ink)),
      ),
    );
  }
}

final class _Turning extends StatelessWidget {
  const _Turning();

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: AppSpace.s16,
    child: CircularProgressIndicator(strokeWidth: 2, color: DefaultTextStyle.of(context).style.color),
  );
}

/// Something to choose, larger than a button: a person's name, one of two ways to begin.
final class ChoiceTile extends StatelessWidget {
  const ChoiceTile({required this.onTap, required this.child, this.isChosen = false, this.states, super.key});

  /// Null: it cannot be chosen now, and what stands inside says why.
  final VoidCallback? onTap;
  final bool isChosen;
  final Widget child;

  /// Lets the component sheet show a state without a pointer or a keyboard.
  final WidgetStatesController? states;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      selected: isChosen,
      child: OutlinedButton(
        onPressed: onTap,
        statesController: states,
        style: ButtonStyle(
          minimumSize: WidgetStatePropertyAll(Size.fromHeight(Look.of(context).density.row)),
          padding: const WidgetStatePropertyAll(EdgeInsetsDirectional.zero),
          backgroundColor: isChosen ? const WidgetStatePropertyAll(AppColor.selected) : outlinedFill,
          side: isChosen ? const WidgetStatePropertyAll(chosenEdge) : null,
        ),
        child: child,
      ),
    ),
  );
}

/// A tile across the page with a mark on the chosen one: a setting that has a few values.
final class OptionTile extends StatelessWidget {
  const OptionTile({required this.title, required this.isChosen, required this.onTap, this.about, this.whyNot, super.key});

  final String title;

  /// Below the title: what it means, or an example of it.
  final String? about;
  final bool isChosen;
  final VoidCallback? onTap;

  /// What is missing before it can be chosen. It stands in the place of [about] for as long as [onTap] is null.
  final String? whyNot;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final canChoose = onTap != null;
    final second = canChoose ? about : whyNot ?? about;
    return ChoiceTile(
      isChosen: isChosen,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s16, vertical: AppSpace.s8),
        child: Row(
          spacing: AppSpace.s16,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // The one that counts now is never pale, even when nothing can be done with it yet.
                  Text(title, style: canChoose || isChosen ? look.strong : look.strong.muted),
                  if (second != null) Text(second, style: look.small.muted),
                ],
              ),
            ),
            if (isChosen) const Icon(Icons.check, color: AppColor.text),
          ],
        ),
      ),
    );
  }
}

/// A field with its label above it, one line of help below, and an error that takes the place of the help.
final class AppField extends StatelessWidget {
  const AppField({
    required this.label,
    required this.controller,
    this.help,
    this.reading,
    this.error,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.keyboard,
    this.formatters,
    this.isIdentifier = false,
    this.isSecret = false,
    this.autofocus = false,
    this.action = TextInputAction.next,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final String? help;

  /// What the application makes of what is typed, above the help: the same amount in another money, for example.
  final String? reading;
  final String? error;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;
  final TextInputType? keyboard;
  final List<TextInputFormatter>? formatters;

  /// An address, a code or a number: typed left to right.
  final bool isIdentifier;
  final bool isSecret;
  final bool autofocus;
  final TextInputAction action;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(child: Text(label, style: look.strong)),
        const SizedBox(height: AppSpace.s4),
        Semantics(
          label: label,
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            onChanged: (text) {
              const TypedNotification().dispatch(context);
              onChanged?.call(text);
            },
            onSubmitted: onSubmitted,
            keyboardType: keyboard,
            inputFormatters: formatters,
            autofocus: autofocus,
            obscureText: isSecret,
            autocorrect: !isIdentifier && !isSecret,
            enableSuggestions: !isIdentifier && !isSecret,
            textInputAction: action,
            textDirection: isIdentifier ? TextDirection.ltr : null,
            textAlign: isIdentifier ? TextAlign.end : TextAlign.start,
            style: look.body,
            // The text itself stands below; this only turns the edge red.
            decoration: InputDecoration(error: error == null ? null : const SizedBox.shrink()),
          ),
        ),
        if (reading case final String reading)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: AppSpace.s4),
            child: Text(reading, style: look.strong),
          ),
        if (error case final String error)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: AppSpace.s4),
            child: Semantics(
              liveRegion: true,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpace.s8,
                children: [
                  const Icon(Icons.error_outline, color: AppColor.bad, size: AppSpace.s16),
                  Expanded(child: Text(error, style: look.small.colored(AppColor.bad))),
                ],
              ),
            ),
          )
        else if (help case final String help)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: AppSpace.s4),
            child: Text(help, style: look.small.muted),
          ),
      ],
    );
  }
}

/// The pad a PIN is typed on. 1 2 3 stay on top and nothing is mirrored.
final class DigitPad extends StatelessWidget {
  const DigitPad({required this.onDigit, required this.onDelete, this.enabled = true, super.key});

  final ValueChanged<String> onDigit;
  final VoidCallback onDelete;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    Widget key(Widget child, VoidCallback onPressed) => Expanded(
      child: SizedBox(
        height: look.density.control + AppSpace.s8,
        child: OutlinedButton(onPressed: enabled ? onPressed : null, style: _keyStyle, child: child),
      ),
    );
    Widget digit(String digit) =>
        key(Text(digit, style: look.screenTitle.colored(enabled ? AppColor.text : AppColor.textMuted)), () => onDigit(digit));
    Widget row(List<Widget> keys) => Row(spacing: AppSpace.s12, children: keys);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpace.s12,
        children: [
          row([digit('1'), digit('2'), digit('3')]),
          row([digit('4'), digit('5'), digit('6')]),
          row([digit('7'), digit('8'), digit('9')]),
          row([
            const Expanded(child: SizedBox.shrink()),
            digit('0'),
            key(
              Icon(
                Icons.backspace_outlined,
                color: enabled ? AppColor.text : AppColor.textMuted,
                semanticLabel: Strings.of(context).deleteDigit,
              ),
              onDelete,
            ),
          ]),
        ],
      ),
    );
  }

  static final _keyStyle = ButtonStyle(
    padding: const WidgetStatePropertyAll(EdgeInsetsDirectional.zero),
    backgroundColor: byState(AppColor.surface, hovered: AppColor.page, pressed: AppColor.selected, disabled: AppColor.sunken),
  );
}
