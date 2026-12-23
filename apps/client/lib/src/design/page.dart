import 'package:material_ui/material_ui.dart';

import '../l10n/generated/strings.dart';
import 'controls.dart';
import 'look.dart';
import 'tokens.g.dart';

/// The frame of a form or a message. On a phone the main button stays at the bottom, above the keyboard; on a desktop
/// everything stands in one panel.
final class AppPage extends StatelessWidget {
  const AppPage({required this.title, required this.children, this.main, super.key});

  static const panelWidth = 480.0;

  final String title;
  final List<Widget> children;
  final Widget? main;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final heading = ConstrainedBox(
      constraints: BoxConstraints(minHeight: look.density.smallestTarget),
      child: Row(
        spacing: AppSpace.s4,
        children: [
          if (Navigator.of(context).canPop())
            IconButton(
              onPressed: () => Navigator.of(context).maybePop(),
              // The arrow turns by itself in a right-to-left screen.
              icon: const Icon(Icons.arrow_back),
              tooltip: Strings.of(context).back,
            ),
          Expanded(
            child: Semantics(header: true, child: Text(title, style: look.screenTitle)),
          ),
        ],
      ),
    );
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpace.s16,
      children: [
        ...children,
        if (look.isDesk)
          if (main case final Widget main) FinishArea(child: main),
      ],
    );
    if (look.isDesk) {
      return Scaffold(
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.all(AppSpace.s24),
            child: SizedBox(
              width: panelWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpace.s12,
                children: [
                  heading,
                  Panel(
                    child: Padding(padding: const EdgeInsetsDirectional.all(AppSpace.s24), child: content),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Bar(
              padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s16, vertical: AppSpace.s8),
              child: heading,
            ),
            Expanded(
              child: SingleChildScrollView(padding: const EdgeInsetsDirectional.all(AppSpace.s16), child: content),
            ),
          ],
        ),
      ),
      bottomNavigationBar: main == null ? null : MainBar(child: main!),
    );
  }
}

/// The main button of a phone's screen, at the bottom and above the keyboard. It belongs outside the body of the
/// scaffold: a short message then stands above the button instead of covering it for four seconds.
final class MainBar extends StatelessWidget {
  const MainBar({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      top: false,
      child: Bar(
        atTop: false,
        padding: const EdgeInsetsDirectional.all(AppSpace.s16),
        child: FinishArea(child: child),
      ),
    ),
  );
}

/// A white surface with a thin edge, on the grey page.
final class Panel extends StatelessWidget {
  const Panel({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColor.surface,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.panel),
      side: const BorderSide(color: AppColor.line),
    ),
    child: child,
  );
}

/// A white bar along the top or the bottom of a phone's screen.
final class Bar extends StatelessWidget {
  const Bar({required this.child, required this.padding, this.atTop = true, super.key});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool atTop;

  @override
  Widget build(BuildContext context) {
    const line = BorderSide(color: AppColor.line);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColor.surface,
        border: atTop ? const BorderDirectional(bottom: line) : const BorderDirectional(top: line),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}
