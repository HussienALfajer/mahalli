import 'package:material_ui/material_ui.dart';

import '../l10n/generated/strings.dart';
import 'controls.dart';
import 'look.dart';
import 'tokens.g.dart';

/// Whether there is something behind this screen to go back to. Asked of the route itself: the navigator would answer for
/// whatever stands on top of a screen while that is drawn again.
bool _opensOnTop(BuildContext context) => ModalRoute.of(context)?.canPop ?? false;

/// The frame of a form or a message. On a phone the main button stays at the bottom, above the keyboard; on a desktop
/// everything stands in one panel, and its foot with the main button stays while the content scrolls.
final class AppPage extends StatelessWidget {
  const AppPage({required this.title, required this.children, this.main, this.aside, super.key});

  static const panelWidth = 480.0;

  /// Below the panel, where a short message appears.
  static const _messageRoom = 96.0;

  final String title;
  final List<Widget> children;
  final Widget? main;

  /// The way out that is not the main one. The keyboard reaches it last.
  final Widget? aside;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final heading = _Heading(title);
    final other = aside == null ? null : Align(alignment: AlignmentDirectional.centerStart, child: aside);
    if (look.isDesk) {
      // A page inside a place keeps its title where the place has it, whatever its height.
      final isOnTop = _opensOnTop(context);
      return Scaffold(
        body: Align(
          alignment: isOnTop ? Alignment.topCenter : Alignment.center,
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(AppSpace.s24, AppSpace.s24, AppSpace.s24, isOnTop ? _messageRoom : AppSpace.s24),
            child: SizedBox(
              width: panelWidth,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpace.s12,
                children: [
                  heading,
                  Flexible(
                    child: Panel(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Flexible(
                            child: SingleChildScrollView(
                              padding: const EdgeInsetsDirectional.all(AppSpace.s24),
                              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: AppSpace.s16, children: children),
                            ),
                          ),
                          if (main case final Widget main) ...[
                            const Divider(),
                            Padding(
                              padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s24, vertical: AppSpace.s16),
                              child: FinishArea(child: main),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  ?other,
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
              child: SingleChildScrollView(
                padding: const EdgeInsetsDirectional.all(AppSpace.s16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: AppSpace.s16, children: [...children, ?other]),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: main == null ? null : MainBar(child: main!),
    );
  }
}

/// Rows inside an [AppPage]: a panel on a phone, and between two lines on Windows, where the page is a panel itself.
final class RowGroup extends StatelessWidget {
  const RowGroup({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Look.of(context).isDesk
      ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [const Divider(), child, const Divider()])
      : Panel(child: child);
}

/// The frame of a place, or of a list that is opened from one. The content scrolls by itself.
final class PlacePage extends StatelessWidget {
  const PlacePage({required this.title, required this.child, this.about, this.sync, this.bands, this.main, this.bar, super.key});

  final String title;

  /// Below the title.
  final Widget? about;

  /// The sync line. On Windows the side menu has it.
  final Widget? sync;

  /// What needs attention, above the content.
  final Widget? bands;
  final Widget child;

  /// The main button: beside the title on Windows, at the bottom of a phone.
  final Widget? main;

  /// The bar of the places, on a phone.
  final Widget? bar;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    if (look.isDesk) {
      return Scaffold(
        body: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpace.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                spacing: AppSpace.s8,
                children: [
                  Expanded(child: _Heading(title)),
                  ?main,
                ],
              ),
              ?about,
              ?bands,
              const SizedBox(height: AppSpace.s16),
              Expanded(child: child),
            ],
          ),
        ),
      );
    }
    final foot = [
      // The bar keeps clear of the edge of the phone for both.
      if (main case final Widget main)
        MediaQuery.removePadding(
          context: context,
          removeBottom: bar != null,
          child: MainBar(child: main),
        ),
      ?bar,
    ];
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Bar(
              padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s16, vertical: AppSpace.s8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Heading(title),
                  if (about != null || sync != null)
                    Wrap(
                      // The sync line stands at the same end on every place.
                      alignment: about == null ? WrapAlignment.end : WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpace.s12,
                      children: [?about, ?sync],
                    ),
                ],
              ),
            ),
            ?bands,
            Expanded(child: child),
          ],
        ),
      ),
      bottomNavigationBar: foot.isEmpty
          ? null
          : Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: foot),
    );
  }
}

/// The title of a screen, after an arrow that goes back when there is something behind it.
final class _Heading extends StatelessWidget {
  const _Heading(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: look.density.smallestTarget),
      child: Row(
        spacing: AppSpace.s4,
        children: [
          if (_opensOnTop(context))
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
