import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Does something at a key of a keyboard, wherever the focus is, while nothing stands above the page.
final class OnKey extends StatefulWidget {
  const OnKey(this.trigger, {required this.onPressed, required this.child, super.key});

  final LogicalKeyboardKey trigger;
  final VoidCallback onPressed;
  final Widget child;

  @override
  State<OnKey> createState() => _OnKeyState();
}

final class _OnKeyState extends State<OnKey> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent || event.logicalKey != widget.trigger) return false;
    // A question or a picker stands on the outer navigator and answers for itself.
    if (!(ModalRoute.isCurrentOf(context) ?? true) || Navigator.of(context, rootNavigator: true).canPop()) return false;
    widget.onPressed();
    return true;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// The menu beside the page, for a keyboard. A page with nothing to press holds the focus itself, and Tab would never
/// leave it; from there it goes to the menu.
final class MenuBesidePage extends StatefulWidget {
  const MenuBesidePage({required this.menu, required this.page, super.key});

  final Widget menu;
  final Widget page;

  @override
  State<MenuBesidePage> createState() => _MenuBesidePageState();
}

final class _MenuBesidePageState extends State<MenuBesidePage> {
  final _menu = FocusNode(skipTraversal: true, canRequestFocus: false, debugLabel: 'side menu');

  @override
  void dispose() {
    _menu.dispose();
    super.dispose();
  }

  void _move({required bool isForward}) {
    final focus = FocusManager.instance.primaryFocus;
    if (focus == null || focus is FocusScopeNode && focus.traversalDescendants.isEmpty) {
      final entries = _menu.traversalDescendants;
      (isForward ? entries.firstOrNull : entries.lastOrNull)?.requestFocus();
    } else if (isForward) {
      focus.nextFocus();
    } else {
      focus.previousFocus();
    }
  }

  @override
  Widget build(BuildContext context) => Actions(
    actions: {
      NextFocusIntent: CallbackAction<NextFocusIntent>(onInvoke: (_) => _move(isForward: true)),
      PreviousFocusIntent: CallbackAction<PreviousFocusIntent>(onInvoke: (_) => _move(isForward: false)),
    },
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Focus(focusNode: _menu, child: widget.menu),
        Expanded(child: widget.page),
      ],
    ),
  );
}
