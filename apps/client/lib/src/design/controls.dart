import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/session.dart';
import '../l10n/generated/strings.dart';
import 'look.dart';
import 'tokens.g.dart';

enum ButtonKind { main, outlined, text }

/// A button. While [busy] it keeps its width, shows progress and cannot be pressed twice.
final class AppButton extends StatelessWidget {
  const AppButton(
    this.label, {
    required this.onPressed,
    this.kind = ButtonKind.main,
    this.icon,
    this.busy = false,
    this.busyLabel,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final ButtonKind kind;
  final IconData? icon;
  final bool busy;
  final String? busyLabel;

  @override
  Widget build(BuildContext context) {
    final child = Stack(
      alignment: AlignmentDirectional.center,
      children: [
        _face(!busy, icon == null ? null : Icon(icon, size: AppSpace.s24), label),
        if (busyLabel case final String busyLabel) _face(busy, const _Turning(), busyLabel),
      ],
    );
    // Busy is not disabled: it keeps its colours, and a press does nothing.
    final press = busy ? () {} : onPressed;
    return switch (kind) {
      ButtonKind.main => FilledButton(onPressed: press, child: child),
      ButtonKind.outlined => OutlinedButton(onPressed: press, child: child),
      ButtonKind.text => TextButton(onPressed: press, child: child),
    };
  }

  static Widget _face(bool shown, Widget? mark, String text) => Visibility(
    visible: shown,
    maintainSize: true,
    maintainAnimation: true,
    maintainState: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpace.s8,
      children: [
        ?mark,
        Flexible(child: Text(text, textAlign: TextAlign.center)),
      ],
    ),
  );
}

final class _Turning extends StatelessWidget {
  const _Turning();

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: AppSpace.s16,
    child: CircularProgressIndicator(strokeWidth: 2, color: DefaultTextStyle.of(context).style.color),
  );
}

/// A field with its label above it, one line of help below, and an error that takes the place of the help.
final class AppField extends StatelessWidget {
  const AppField({
    required this.label,
    required this.controller,
    this.help,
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

  static const _keyStyle = ButtonStyle(
    padding: WidgetStatePropertyAll(EdgeInsetsDirectional.zero),
    backgroundColor: WidgetStateProperty<Color?>.fromMap({WidgetState.disabled: AppColor.sunken, WidgetState.any: AppColor.surface}),
  );
}
