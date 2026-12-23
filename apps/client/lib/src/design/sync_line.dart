import 'dart:async';

import 'package:mahalli_data/mahalli_data.dart';
import 'package:material_ui/material_ui.dart';

import '../app/scope.dart';
import '../l10n/generated/strings.dart';
import 'look.dart';
import 'tokens.g.dart';
import 'writing.dart';

/// On every main screen: the last sync, or that there is no internet and work goes on (F-OFF-002).
final class SyncLine extends StatefulWidget {
  const SyncLine({super.key});

  @override
  State<SyncLine> createState() => _SyncLineState();
}

final class _SyncLineState extends State<SyncLine> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    // "Now" turns into a time without anything happening.
    _timer = Timer.periodic(const Duration(seconds: 20), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shop = ShopScope.of(context).shop;
    return StreamBuilder(
      stream: shop.sync.states,
      initialData: shop.sync.state,
      builder: (context, state) {
        final (icon, color, text) = _line(context, shop, state.requireData);
        return Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpace.s8,
          children: [
            Icon(icon, color: color, size: AppSpace.s16 + AppSpace.s4),
            Flexible(child: Text(text, style: Look.of(context).small.colored(color))),
          ],
        );
      },
    );
  }

  (IconData, Color, String) _line(BuildContext context, Shop shop, SyncState state) {
    final strings = Strings.of(context);
    final writer = Writing.of(context);
    if (!state.isConnected) {
      final device = thisDevice(strings, isDesk: Look.of(context).isDesk);
      return (Icons.save_outlined, AppColor.textMuted, strings.syncLocal(device));
    }
    if (state.stop != null) return (Icons.sync_problem_outlined, AppColor.bad, strings.syncStopped);
    if (!state.isReachable) return (Icons.cloud_off_outlined, AppColor.warn, strings.syncOffline);
    final last = state.lastComplete;
    if (last == null) return (Icons.cloud_sync_outlined, AppColor.textMuted, strings.syncNever);
    final now = shop.clock.now();
    final day = shop.zone.dateOf(last);
    final text = switch (now.difference(last)) {
      < const Duration(minutes: 1) => strings.syncNow,
      _ when day == shop.zone.dateOf(now) => strings.syncToday(writer.time(last, shop.zone)),
      _ => strings.syncOn(writer.date(day)),
    };
    return (Icons.cloud_done_outlined, AppColor.textMuted, text);
  }
}
