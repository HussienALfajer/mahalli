import 'dart:async';

import 'package:flutter/services.dart';
import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:material_ui/material_ui.dart';

import '../app/facts.dart';
import '../app/keys.dart';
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
import 'columns.dart';
import 'form_support.dart';
import 'frame.dart';
import 'new_rate_screen.dart';
import 'words.dart';

extension RatesOf on Employee {
  CurrencyRights get currencyRights => CurrencyRights(role, permissions);
}

/// `157.50 ل.س`: a rate always shows its two decimals.
String rateWithCurrency(ValueWriter writer, ExchangeRate rate) => writer.amount(rate.ofOneDollar, decimals: true);

/// The USD amount that examples are told with.
const exampleBase = Money(10000, Currency.usd);

/// What [exampleBase] costs in pounds at [rate].
String examplePrice(ValueWriter writer, ExchangeRate rate) => writer.amount(convert(exampleBase, rate).amount);

/// «The rate has not changed», on the home and on the page of the rate.
mixin ConfirmsRate<T extends StatefulWidget> on Working<T> {
  /// Whether the last press was refused because of the clock.
  bool _wasRefusedByClock = false;

  /// The rates at the last press. Whatever was recorded since, here or elsewhere, is newer than what became of it.
  Object? _ratesThen;

  Object _ratesOf(ShopFacts facts) => (facts.currency?.latest[RateKind.market]?.id, facts.currency?.latest[RateKind.official]?.id);

  Future<void> confirmRate(Employee person) async {
    final currency = ShopScope.of(context).shop.currency;
    final strings = Strings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final device = thisDevice(strings, isDesk: Look.of(context).isDesk);
    _wasRefusedByClock = false;
    _ratesThen = _ratesOf(ShopScope.of(context).facts);
    await work(() async {
      try {
        // A rate for today that arrived a moment ago is enough, and then nothing is recorded.
        if (await currency.confirm(by: person)) showMessage(messenger, strings.rateUnchangedSaved);
      } on WrongClock {
        _wasRefusedByClock = true;
      }
    }, explain: (error) => explainRate(strings, error, device));
  }

  /// The bands of the page, with what became of the last press: always in the same place, whatever the reason.
  Widget rateAttention(Strings strings, ShopFacts facts) {
    final counts = _ratesThen == _ratesOf(facts);
    return Attention(
      refused: counts && _wasRefusedByClock ? strings.rateNotSavedTitle : null,
      failure: switch (failure) {
        final String why when counts => FailureBand(title: strings.rateNotSavedTitle, body: why),
        _ => null,
      },
    );
  }
}

/// Why a rate was not saved.
String explainRate(Strings strings, Object error, String device) =>
    error is NotAllowed ? strings.needsPermissionBody : strings.notSaved(device);

/// The rate that prices goods, the other one, and every rate that was ever recorded.
final class ExchangeRateScreen extends StatefulWidget {
  const ExchangeRateScreen({super.key});

  static Route<void> route() => MaterialPageRoute<void>(builder: (_) => const ExchangeRateScreen());

  @override
  State<ExchangeRateScreen> createState() => _ExchangeRateScreenState();
}

final class _ExchangeRateScreenState extends State<ExchangeRateScreen> with Working, ConfirmsRate {
  late final Stream<List<RecordedRate>> _history = ShopScope.of(context).shop.currency.watchHistory();

  void _open() => unawaited(Navigator.of(context).push(NewRateScreen.route()));

  @override
  Widget build(BuildContext context) => PersonBuilder(
    builder: (context, person, facts) {
      final rights = person.currencyRights;
      final strings = Strings.of(context);
      if (!rights.seesRates) return NoPermission(body: strings.needsPermissionBody);
      // While the rates cannot be read, nobody is invited to record them again.
      final records = rights.recordsRates && facts.currency != null && !facts.hasCurrencyFailed;
      final page = PlacePage(
        title: strings.exchangeRate,
        sync: const SyncLine(),
        bands: rateAttention(strings, facts),
        main: records ? AppButton(strings.newRate, icon: Icons.add, shortcut: 'F3', onPressed: _open) : null,
        child: StreamBuilder(stream: _history, builder: (context, history) => _content(context, person, facts, history)),
      );
      return records ? OnKey(LogicalKeyboardKey.f3, onPressed: _open, child: page) : page;
    },
  );

  Widget _content(BuildContext context, Employee person, ShopFacts facts, AsyncSnapshot<List<RecordedRate>> history) {
    final look = Look.of(context);
    final strings = Strings.of(context);
    final padding = look.isDesk ? EdgeInsetsDirectional.zero : const EdgeInsetsDirectional.all(AppSpace.s16);
    if (facts.hasCurrencyFailed || history.hasError) {
      return SingleChildScrollView(
        padding: padding,
        child: NoticeBand(title: strings.ratesFailedTitle, body: strings.ratesFailedBody),
      );
    }
    final (currency, rates) = (facts.currency, history.data);
    if (currency == null || rates == null) return const SingleChildScrollView(child: LoadingRows());
    final records = person.currencyRights.recordsRates;
    if (rates.isEmpty) {
      return EmptyState(icon: Icons.swap_horiz, title: strings.noRateYet, body: records ? strings.firstRateBody : strings.firstRateByOwner);
    }
    final present = _PresentRate(
      currency: currency,
      unchanged: records && currency.rateInUse != null && !facts.isRateOfToday
          ? AppButton(
              strings.rateUnchanged,
              kind: ButtonKind.outlined,
              busy: working,
              busyLabel: strings.saving,
              onPressed: () => confirmRate(person),
            )
          : null,
    );
    final about = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text(strings.rateHistory, style: look.sectionTitle)),
        Text(strings.rateHistoryAbout, style: look.small.muted),
      ],
    );
    return LayoutBuilder(
      builder: (context, space) {
        // Room for the rate and its history beside each other.
        if (look.isDesk && space.maxWidth >= 2 * AppPage.panelWidth) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpace.s24,
            children: [
              SizedBox(
                width: _presentWidth,
                child: SingleChildScrollView(child: present),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpace.s8,
                  children: [
                    about,
                    Flexible(
                      child: Panel(
                        child: CustomScrollView(shrinkWrap: rates.length <= _fewRates, slivers: _RateRows.slivers(context, rates)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }
        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: padding,
              sliver: SliverToBoxAdapter(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: AppSpace.s24, children: [present, about]),
              ),
            ),
            ..._RateRows.slivers(context, rates),
          ],
        );
      },
    );
  }

  static const _presentWidth = AppPage.panelWidth - 3 * AppSpace.s32;

  /// So few are laid out at once, and the panel is then no taller than they are.
  static const _fewRates = 50;
}

/// The rate in use as the number this page is about, what it means, and the other rate in one line.
final class _PresentRate extends StatelessWidget {
  const _PresentRate({required this.currency, required this.unchanged});

  final ShopCurrency currency;
  final Widget? unchanged;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final strings = Strings.of(context);
    final writer = Writing.of(context);
    final zone = ShopScope.of(context).shop.zone;
    final kind = strings.rateKind(currency.inUse);
    final otherKind = strings.rateKind(currency.inUse.other);
    String since(RecordedRate rate) => writer.date(zone.dateOf(rate.at));
    Widget part(List<Widget> children) => Padding(
      padding: const EdgeInsetsDirectional.all(AppSpace.s16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          part(switch (currency.rateInUse) {
            null => [Text(strings.rateInUseMissing(kind), style: look.strong)],
            final RecordedRate rate => [
              Wrap(
                spacing: AppSpace.s8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(kind, style: look.sectionTitle),
                  Text(strings.rateInUseMark, style: look.small.muted),
                ],
              ),
              Amount.total(rate.rate.ofOneDollar, decimals: true, inOldPounds: currency.showsOldPounds),
              Text(strings.perDollar(writer.amount(const Money(100, Currency.usd))), style: look.body),
              Text(strings.rateSince(since(rate), writer.time(rate.at, zone), named(rate.by)), style: look.small.muted),
              if (unchanged case final Widget unchanged)
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: AppSpace.s12),
                  child: unchanged,
                ),
            ],
          }),
          if (currency.rateInUse case final RecordedRate rate) ...[
            const Divider(),
            part([Text(strings.basePriceBecomes(writer.amount(exampleBase), examplePrice(writer, rate.rate)), style: look.body)]),
          ],
          const Divider(),
          part([
            Text(switch (currency.latest[currency.inUse.other]) {
              null => strings.otherRateMissing(otherKind),
              final RecordedRate rate => strings.otherRate(otherKind, rateWithCurrency(writer, rate.rate), since(rate)),
            }, style: look.body),
          ]),
        ],
      ),
    );
  }
}

/// The history: rows on a phone, a table where there is room for its columns.
abstract final class _RateRows {
  static const _tableFrom = AppPage.panelWidth + AppSpace.s32;

  static List<Widget> slivers(BuildContext context, List<RecordedRate> rates) {
    final look = Look.of(context);
    final strings = Strings.of(context);
    final writer = Writing.of(context);
    final zone = ShopScope.of(context).shop.zone;
    final title = strings.columnRate(writer.symbolOf(Currency.syp));
    // All of them show two decimals, so the largest is the longest.
    final largest = rates.reduce((a, b) => b.rate.millionths > a.rate.millionths ? b : a);
    final width = columnWidth(context, longest: writer.rate(largest.rate), title: title);

    Text one(String text, [TextStyle? style]) => Text(text, style: style ?? look.body, maxLines: 1, overflow: TextOverflow.ellipsis);
    Text head(String text) => one(text, look.small.muted);
    Widget rate(Widget child) => SizedBox(
      width: width,
      child: Align(alignment: AlignmentDirectional.centerStart, child: child),
    );
    Widget cells({required Widget date, required Widget time, required Widget kind, required Widget value, required Widget by}) => Row(
      spacing: AppSpace.s16,
      children: [
        SizedBox(
          width: AppSpace.s32 * 3,
          child: Align(alignment: AlignmentDirectional.centerStart, child: date),
        ),
        SizedBox(
          width: AppSpace.s24 * 2,
          child: Align(alignment: AlignmentDirectional.centerStart, child: time),
        ),
        Expanded(child: kind),
        rate(value),
        Expanded(child: by),
      ],
    );

    Widget byWidth(Widget Function({required bool isTable}) build) =>
        SliverLayoutBuilder(builder: (context, space) => build(isTable: look.isDesk && space.crossAxisExtent >= _tableFrom));
    return [
      byWidth(
        ({required isTable}) => SliverToBoxAdapter(
          child: ListHead(
            child: isTable
                ? cells(
                    date: head(strings.columnDate),
                    time: head(strings.columnTime),
                    kind: head(strings.columnKind),
                    value: head(title),
                    by: head(strings.columnRecordedBy),
                  )
                : Row(
                    spacing: AppSpace.s16,
                    children: [
                      Expanded(child: head(strings.columnKind)),
                      rate(head(title)),
                    ],
                  ),
          ),
        ),
      ),
      byWidth(
        ({required isTable}) => SliverList.separated(
          itemCount: rates.length,
          separatorBuilder: (_, _) => const Divider(),
          itemBuilder: (context, index) {
            final recorded = rates[index];
            final date = writer.date(zone.dateOf(recorded.at));
            final time = writer.time(recorded.at, zone);
            final kind = one(strings.rateKind(recorded.rate.kind), look.strong);
            final value = Amount.inColumn(recorded.rate.ofOneDollar, decimals: true);
            return ListRow(
              key: ValueKey(recorded.id),
              child: isTable
                  ? cells(date: one(date), time: one(time), kind: kind, value: value, by: one(recorded.by))
                  : Row(
                      spacing: AppSpace.s16,
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpace.s8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                kind,
                                Text('$date  $time · ${named(recorded.by)}', style: look.small.muted),
                              ],
                            ),
                          ),
                        ),
                        rate(value),
                      ],
                    ),
            );
          },
        ),
      ),
    ];
  }
}
