import 'package:mahalli_data/mahalli_data.dart';
import 'package:material_ui/material_ui.dart';

import '../app/scope.dart';
import '../design/controls.dart';
import '../design/look.dart';
import '../design/page.dart';
import '../design/states.dart';
import '../l10n/generated/strings.dart';

/// Something other than a missing key kept the data from opening, such as a full or failing storage.
final class OpeningFailedScreen extends StatelessWidget {
  const OpeningFailedScreen({required this.onTryAgain, super.key});

  final VoidCallback onTryAgain;

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    return AppPage(
      title: strings.appName,
      main: AppButton(strings.tryAgain, onPressed: onTryAgain),
      children: [
        NoticeBand(
          title: strings.openingFailedTitle,
          body: strings.openingFailedBody(thisDevice(strings, isDesk: Look.of(context).isDesk)),
        ),
      ],
    );
  }
}

final class KeyMissingScreen extends StatelessWidget {
  const KeyMissingScreen({required this.onStartAfresh, super.key});

  final VoidCallback onStartAfresh;

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final look = Look.of(context);
    final device = thisDevice(strings, isDesk: look.isDesk);
    return AppPage(
      title: strings.appName,
      main: AppButton(strings.startAfresh, kind: ButtonKind.outlined, onPressed: () => _ask(context)),
      children: [
        NoticeBand(title: strings.keyMissingTitle, body: strings.keyMissingBody(device)),
        Text(strings.keyMissingElsewhere, style: look.body),
        Text(strings.keyMissingOnlyHere(device), style: look.body),
      ],
    );
  }

  /// Starting afresh is right for one of the two cases and wrong for the other, so the question is asked once more.
  Future<void> _ask(BuildContext context) async {
    final strings = Strings.of(context);
    final device = thisDevice(strings, isDesk: Look.of(context).isDesk);
    final isElsewhere = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.isShopElsewhere),
        content: Text(strings.keyMissingOnlyHere(device)),
        actions: [
          AppButton(strings.back, kind: ButtonKind.text, onPressed: () => Navigator.of(context).pop(false)),
          AppButton(strings.yesStartAfresh, kind: ButtonKind.text, onPressed: () => Navigator.of(context).pop(true)),
        ],
      ),
    );
    if (isElsewhere ?? false) onStartAfresh();
  }
}

/// The shop removed this work device. While [state] is there it still hands over; without it the data is erased.
final class RemovedScreen extends StatelessWidget {
  const RemovedScreen({required this.state, required this.onStartAfresh, super.key});

  final SyncState? state;
  final VoidCallback onStartAfresh;

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final device = thisDevice(strings, isDesk: Look.of(context).isDesk);
    return AppPage(
      title: strings.appName,
      main: state == null ? AppButton(strings.startAfresh, onPressed: onStartAfresh) : null,
      children: [
        NoticeBand(
          kind: BandKind.warn,
          title: strings.removedTitle,
          body: switch (state) {
            null => strings.removedErased,
            SyncState(isReachable: true) => strings.removedSending,
            _ => strings.removedOffline(device),
          },
        ),
      ],
    );
  }
}
