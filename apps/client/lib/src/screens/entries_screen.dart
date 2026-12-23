import 'dart:async';

import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:material_ui/material_ui.dart';

import '../app/scope.dart';
import '../design/controls.dart';
import '../design/look.dart';
import '../design/page.dart';
import '../design/states.dart';
import '../design/sync_line.dart';
import '../design/tokens.g.dart';
import '../design/values.dart';
import '../design/writing.dart';
import '../l10n/generated/strings.dart';
import 'attention.dart';
import 'entry_form.dart';
import 'joining_code_screen.dart';
import 'start_screen.dart';

/// The list of trial entries: the main screen of the walking skeleton. It settles no navigation (decision D-16).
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
    final title = Semantics(header: true, child: Text(strings.entries, style: look.screenTitle));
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
                  Expanded(child: title),
                  const _Menu(),
                  newEntry,
                ],
              ),
              Row(
                spacing: AppSpace.s24,
                children: [
                  who,
                  const Flexible(child: SyncLine()),
                ],
              ),
              const Attention(),
              const SizedBox(height: AppSpace.s16),
              Expanded(child: Panel(child: list)),
            ],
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
              padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.s16, AppSpace.s4, AppSpace.s4, AppSpace.s12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: title),
                      const _Menu(),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: AppSpace.s12),
                    child: Wrap(alignment: WrapAlignment.spaceBetween, spacing: AppSpace.s12, children: [who, const SyncLine()]),
                  ),
                ],
              ),
            ),
            const Attention(),
            Expanded(
              child: ColoredBox(color: AppColor.surface, child: list),
            ),
          ],
        ),
      ),
      bottomNavigationBar: MainBar(child: newEntry),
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
        const edges = EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s16);
        return Column(
          children: [
            Container(height: look.density.head, color: AppColor.sunken, padding: edges, child: header),
            Expanded(
              child: ListView.separated(
                itemCount: entries.length,
                separatorBuilder: (_, _) => const Divider(),
                itemBuilder: (context, index) {
                  final entry = entries[index];
                  final number = Identifier('${entry.number}', style: isTable ? null : look.small.muted);
                  final when = '${writer.date(entry.date)}  ${writer.time(entry.madeAt, zone)}';
                  return Container(
                    constraints: BoxConstraints(minHeight: look.density.row),
                    padding: edges,
                    alignment: AlignmentDirectional.center,
                    child: isTable
                        ? cells(
                            number: number,
                            what: one(entry.description),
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

enum _MenuChoice { connect, addWorkDevice, licences, signOut }

final class _Menu extends StatelessWidget {
  const _Menu();

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final scope = ShopScope.of(context);
    return PopupMenuButton<_MenuChoice>(
      tooltip: strings.menu,
      icon: const Icon(Icons.more_vert),
      onSelected: (choice) {
        void open(Widget screen) => unawaited(Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen)));
        switch (choice) {
          case _MenuChoice.connect:
            open(const ConnectScreen());
          case _MenuChoice.addWorkDevice:
            open(const JoiningCodeScreen());
          case _MenuChoice.licences:
            showLicensePage(context: context, applicationName: strings.appName);
          case _MenuChoice.signOut:
            scope.session.signOut();
        }
      },
      itemBuilder: (_) => [
        // Who may do these belongs to the permissions of F-EMP-002; until then only the owner sees them.
        if (scope.person.isOwner)
          scope.shop.sync.state.isConnected
              ? PopupMenuItem(value: _MenuChoice.addWorkDevice, child: Text(strings.addWorkDevice))
              : PopupMenuItem(value: _MenuChoice.connect, child: Text(strings.connectShop)),
        PopupMenuItem(value: _MenuChoice.licences, child: Text(strings.licences)),
        PopupMenuItem(value: _MenuChoice.signOut, child: Text(strings.signOut)),
      ],
    );
  }
}
