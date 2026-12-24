import 'dart:async';

import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:material_ui/material_ui.dart';

import '../app/scope.dart';
import '../design/controls.dart';
import '../design/look.dart';
import '../design/page.dart';
import '../design/rows.dart';
import '../design/states.dart';
import '../design/sync_line.dart';
import '../design/tokens.g.dart';
import '../design/values.dart';
import '../design/writing.dart';
import '../l10n/generated/strings.dart';
import 'attention.dart';
import 'entry_form.dart';

/// The list of trial entries of the walking skeleton. It leaves with the first real document (milestone M3).
final class EntriesScreen extends StatefulWidget {
  const EntriesScreen({super.key});

  @override
  State<EntriesScreen> createState() => _EntriesScreenState();
}

final class _EntriesScreenState extends State<EntriesScreen> {
  late final Stream<List<TrialEntry>> _entries = ShopScope.of(context).shop.entries.watch();

  void _open(Widget screen) => unawaited(Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen)));

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final strings = Strings.of(context);
    final scope = ShopScope.of(context);
    final newEntry = AppButton(strings.newEntry, icon: Icons.add, onPressed: () => _open(const EntryForm()));
    final today = scope.shop.zone.dateOf(scope.shop.clock.now());
    final who = Text('\u2068${scope.person.name}\u2069 · ${Writing.of(context).date(today)}', style: look.small.muted);
    final list = StreamBuilder(
      stream: _entries,
      builder: (context, entries) => switch (entries) {
        AsyncSnapshot(hasError: true) => Padding(
          padding: const EdgeInsetsDirectional.all(AppSpace.s16),
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: NoticeBand(title: strings.entriesFailedTitle, body: strings.entriesFailedBody),
          ),
        ),
        AsyncSnapshot(data: null) => const LoadingRows(),
        AsyncSnapshot(data: []) => EmptyState(
          icon: Icons.receipt_long_outlined,
          title: strings.entriesEmptyTitle,
          body: strings.entriesEmptyBody,
        ),
        AsyncSnapshot(:final data) => _EntryList(entries: data!),
      },
    );

    return PlacePage(
      title: strings.entries,
      about: who,
      sync: const SyncLine(),
      bands: const Attention(),
      main: newEntry,
      child: look.isDesk ? Panel(child: list) : ColoredBox(color: AppColor.surface, child: list),
    );
  }
}

/// Rows on a phone, a table on a desktop.
final class _EntryList extends StatelessWidget {
  const _EntryList({required this.entries});

  final List<TrialEntry> entries;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final strings = Strings.of(context);
    final writer = Writing.of(context);
    final zone = ShopScope.of(context).shop.zone;
    final decimals = ValueWriter.columnNeedsDecimals(entries.map((entry) => entry.amount));
    // One amount needs decimals, so every amount of the column shows them and the last digits stay in line.
    final longest = entries
        .map((entry) => writer.amountDigits(entry.amount, decimals: decimals))
        .reduce((a, b) => b.length > a.length ? b : a);
    final head = strings.columnAmount(writer.symbolOf(Currency.syp));
    return LayoutBuilder(
      builder: (context, space) {
        final wanted = [_widthOf(context, longest, look.strong), _widthOf(context, head, look.small)].reduce((a, b) => a > b ? a : b);
        final amountWidth = wanted.clamp(0, space.maxWidth * 0.45).ceilToDouble();
        final isTable = look.isDesk && space.maxWidth >= AppPage.panelWidth + 5 * AppSpace.s32;

        Widget amount(TrialEntry entry) => SizedBox(
          width: amountWidth,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Amount.inColumn(entry.amount, decimals: decimals),
            ),
          ),
        );
        Widget cells({
          required Widget number,
          required Widget what,
          required Widget by,
          required Widget date,
          required Widget time,
          required Widget amount,
        }) => Row(
          spacing: AppSpace.s16,
          children: [
            SizedBox(
              width: AppSpace.s32 * 3,
              child: Align(alignment: AlignmentDirectional.centerStart, child: number),
            ),
            Expanded(flex: 3, child: what),
            Expanded(child: by),
            SizedBox(
              width: AppSpace.s32 * 3,
              child: Align(alignment: AlignmentDirectional.centerStart, child: date),
            ),
            SizedBox(
              width: AppSpace.s24 * 2,
              child: Align(alignment: AlignmentDirectional.centerStart, child: time),
            ),
            SizedBox(
              width: amountWidth,
              child: Align(alignment: AlignmentDirectional.centerStart, child: amount),
            ),
          ],
        );
        Text one(String text, [TextStyle? style]) => Text(text, style: style ?? look.body, maxLines: 1, overflow: TextOverflow.ellipsis);
        Text title(String text) => one(text, look.small.muted);

        final header = isTable
            ? cells(
                number: title(strings.columnNumber),
                what: title(strings.columnDescription),
                by: title(strings.columnBy),
                date: title(strings.columnDate),
                time: title(strings.columnTime),
                amount: title(head),
              )
            : Row(
                spacing: AppSpace.s16,
                children: [
                  Expanded(child: title(strings.columnDescription)),
                  SizedBox(width: amountWidth, child: title(head)),
                ],
              );
        return Column(
          children: [
            ListHead(child: header),
            Expanded(
              child: ListView.separated(
                itemCount: entries.length,
                separatorBuilder: (_, _) => const Divider(),
                itemBuilder: (context, index) {
                  final entry = entries[index];
                  final number = Identifier('${entry.number}', style: isTable ? look.body : look.small.muted);
                  final when = '${writer.date(entry.date)}  ${writer.time(entry.madeAt, zone)}';
                  return ListRow(
                    child: isTable
                        ? cells(
                            number: number,
                            what: one(entry.description, look.strong),
                            by: one(entry.issuer),
                            date: one(writer.date(entry.date)),
                            time: one(writer.time(entry.madeAt, zone)),
                            amount: amount(entry),
                          )
                        : Row(
                            spacing: AppSpace.s16,
                            children: [
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpace.s8),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(entry.description, style: look.strong, maxLines: 2, overflow: TextOverflow.ellipsis),
                                      Wrap(
                                        spacing: AppSpace.s8,
                                        children: [
                                          number,
                                          Text(when, style: look.small.muted),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              amount(entry),
                            ],
                          ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  static double _widthOf(BuildContext context, String text, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final width = painter.width;
    painter.dispose();
    // Digits of equal width may be a little wider than the ones measured.
    return width + AppSpace.s4;
  }
}
