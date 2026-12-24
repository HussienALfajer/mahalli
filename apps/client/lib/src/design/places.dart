import 'package:material_ui/material_ui.dart';

import '../l10n/generated/strings.dart';
import 'look.dart';
import 'rows.dart';
import 'tokens.g.dart';

/// One entry of the side menu or the bar.
final class PlaceEntry {
  const PlaceEntry({required this.label, required this.icon, required this.onTap, this.isOpen = false});

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool isOpen;
}

/// The arrow leaves towards the end of the line, as in every right-to-left screen. The one of Material does not turn.
const signOutIcon = IconData(0xe3b3, fontFamily: 'MaterialIcons', matchTextDirection: true);

const _openBar = BorderSide(color: AppColor.primary, width: 4);

/// The places of the application on Windows, at the start of every screen, and below them the person who is working.
final class SideMenu extends StatelessWidget {
  const SideMenu({
    required this.shopName,
    required this.entries,
    required this.person,
    required this.role,
    required this.onPerson,
    required this.onSignOut,
    required this.sync,
    super.key,
  });

  static const width = 232.0;

  final String shopName;
  final List<PlaceEntry> entries;
  final String person;
  final String role;

  /// Opens the page about the person themselves.
  final VoidCallback onPerson;
  final VoidCallback onSignOut;

  /// The sync line.
  final Widget sync;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Container(
      width: width,
      foregroundDecoration: const BoxDecoration(
        border: BorderDirectional(end: BorderSide(color: AppColor.line)),
      ),
      child: Material(
        color: AppColor.surface,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.s16, AppSpace.s24, AppSpace.s16, AppSpace.s12),
                child: Text(shopName, style: look.strong, maxLines: 2, overflow: TextOverflow.ellipsis),
              ),
              // In a low window the places scroll and the person below stays.
              Expanded(
                child: SingleChildScrollView(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [for (final entry in entries) _MenuEntry(entry)]),
                ),
              ),
              const Divider(),
              Row(
                children: [
                  Expanded(
                    child: PressArea(
                      onTap: onPerson,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.s16, AppSpace.s8, AppSpace.s8, AppSpace.s8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(person, style: look.strong, maxLines: 1, overflow: TextOverflow.ellipsis),
                            Text(role, style: look.small.muted),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s8),
                    child: IconButton(onPressed: onSignOut, icon: const Icon(signOutIcon), tooltip: Strings.of(context).signOut),
                  ),
                ],
              ),
              Padding(padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.s16, AppSpace.s4, AppSpace.s16, AppSpace.s16), child: sync),
            ],
          ),
        ),
      ),
    );
  }
}

final class _MenuEntry extends StatelessWidget {
  const _MenuEntry(this.entry);

  final PlaceEntry entry;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return PressArea(
      onTap: entry.onTap,
      isChosen: entry.isOpen,
      child: Container(
        height: look.density.row,
        padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s16),
        foregroundDecoration: entry.isOpen ? const BoxDecoration(border: BorderDirectional(start: _openBar)) : null,
        child: Row(
          spacing: AppSpace.s12,
          children: [
            Icon(entry.icon, color: entry.isOpen ? AppColor.text : AppColor.textMuted),
            Expanded(child: Text(entry.label, style: entry.isOpen ? look.strong : look.body, maxLines: 1)),
          ],
        ),
      ),
    );
  }
}

/// The places of the application on a phone, along the bottom of every place.
final class PlaceBar extends StatelessWidget {
  const PlaceBar({required this.entries, super.key});

  final List<PlaceEntry> entries;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Material(
      color: AppColor.surface,
      child: SafeArea(
        top: false,
        child: Container(
          decoration: const BoxDecoration(
            border: BorderDirectional(top: BorderSide(color: AppColor.line)),
          ),
          child: Row(
            children: [
              for (final entry in entries)
                Expanded(
                  child: PressArea(
                    onTap: entry.onTap,
                    isChosen: entry.isOpen,
                    child: Container(
                      constraints: BoxConstraints(minHeight: look.density.row),
                      padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s8),
                      foregroundDecoration: entry.isOpen ? const BoxDecoration(border: BorderDirectional(top: _openBar)) : null,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(entry.icon, color: entry.isOpen ? AppColor.text : AppColor.textMuted),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(entry.label, style: entry.isOpen ? look.small : look.small.muted, maxLines: 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
