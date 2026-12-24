import 'dart:async';

import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:material_ui/material_ui.dart';

import '../app/scope.dart';
import '../design/controls.dart';
import '../design/dialog.dart';
import '../design/look.dart';
import '../design/page.dart';
import '../design/rows.dart';
import '../design/states.dart';
import '../design/tokens.g.dart';
import '../design/values.dart';
import '../design/writing.dart';
import '../l10n/generated/strings.dart';
import 'exchange_rate_screen.dart';
import 'form_support.dart';
import 'words.dart';

String customerChoice(Strings strings, CustomerSees sees) => sees == CustomerSees.poundsOnly ? strings.poundsOnly : strings.poundsAndUsd;

String cashRounding(BuildContext context, CashRounding rounding) {
  final strings = Strings.of(context);
  final step = Writing.of(context).count(rounding.step);
  return switch (rounding.direction) {
    RoundingDirection.nearest => strings.roundedNearest(step),
    RoundingDirection.up => strings.roundedUp(step),
    RoundingDirection.down => strings.roundedDown(step),
    RoundingDirection.off => strings.roundOff,
  };
}

/// One page about the currency: loading, not read, or its content. What is chosen on it is saved at once.
final class _CurrencyPage extends StatefulWidget {
  const _CurrencyPage({required this.title, required this.builder});

  final String title;
  final List<Widget> Function(BuildContext context, Employee person, ShopCurrency currency, _Save save) builder;

  @override
  State<_CurrencyPage> createState() => _CurrencyPageState();
}

typedef _Save = Future<void> Function(Future<void> Function(CurrencyBook book) change);

final class _CurrencyPageState extends State<_CurrencyPage> with Working {
  Future<void> _save(Future<void> Function(CurrencyBook book) change) async {
    if (!mounted) return;
    final book = ShopScope.of(context).shop.currency;
    final strings = Strings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final device = thisDevice(strings, isDesk: Look.of(context).isDesk);
    await work(() async {
      await change(book);
      showMessage(messenger, strings.saved);
    }, explain: (error) => explainRate(strings, error, device));
  }

  @override
  Widget build(BuildContext context) => PersonBuilder(
    builder: (context, person, facts) {
      final strings = Strings.of(context);
      return AppPage(
        title: widget.title,
        children: [
          if (facts.hasCurrencyFailed)
            NoticeBand(title: strings.currencyFailedTitle, body: strings.currencyFailedBody)
          else if (facts.currency case final ShopCurrency currency) ...[
            if (failure case final String failure) FailureBand(title: strings.notSavedYet, body: failure),
            ...widget.builder(context, person, currency, _save),
          ] else
            const LoadingRows(),
        ],
      );
    },
  );
}

/// «العملة»: how the shop handles its two currencies. For the owner only.
final class CurrencyScreen extends StatelessWidget {
  const CurrencyScreen({super.key});

  @override
  Widget build(BuildContext context) => _CurrencyPage(
    title: Strings.of(context).currency,
    builder: (context, person, currency, save) {
      final strings = Strings.of(context);
      void open(Widget page) => unawaited(Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page)));
      final rows = [
        LinkRow(title: strings.rateInUse, about: strings.rateKind(currency.inUse), onTap: () => open(const RateInUseScreen())),
        LinkRow(
          title: strings.cashRounding,
          about: cashRounding(context, currency.rounding),
          onTap: () => open(const CashRoundingScreen()),
        ),
        LinkRow(
          title: strings.customerSees,
          about: customerChoice(strings, currency.customerSeesIn(person.branch)),
          onTap: () => open(const CustomerSeesScreen()),
        ),
        SwitchRow(
          label: strings.showOldPounds,
          note: strings.showOldPoundsAbout,
          value: currency.showsOldPounds,
          onChanged: (on) => save((book) => book.showOldPounds(by: person, on: on)),
        ),
      ];
      return [
        RowGroup(
          child: Column(
            children: [
              for (final (index, row) in rows.indexed) ...[if (index > 0) const Divider(), row],
            ],
          ),
        ),
      ];
    },
  );
}

/// Which rate turns a USD price into pounds.
final class RateInUseScreen extends StatelessWidget {
  const RateInUseScreen({super.key});

  @override
  Widget build(BuildContext context) => _CurrencyPage(
    title: Strings.of(context).rateInUse,
    builder: (context, person, currency, save) {
      final strings = Strings.of(context);
      final writer = Writing.of(context);
      Future<void> choose(RateKind kind) async {
        if (kind == currency.inUse) return;
        final facts = ShopScope.of(context).facts;
        final base = writer.amount(exampleBase);
        String question() {
          final now = facts.currency ?? currency;
          final price = examplePrice(writer, now.latest[kind]!.rate);
          return switch (now.rateInUse) {
            null => strings.putInUseFirstBody(base, price),
            final RecordedRate before => strings.putInUseBody(base, price, examplePrice(writer, before.rate)),
          };
        }

        String asked;
        do {
          asked = question();
          final dialog = QuestionDialog(
            question: strings.putInUseQuestion(strings.rateKind(kind)),
            explanation: asked,
            yes: strings.putInUse,
          );
          if (!await askFirst(context, dialog) || !context.mounted) return;
          // A rate that arrived while the question stood makes it another one.
        } while (question() != asked);
        await save((book) => book.putInUse(by: person, kind: kind));
      }

      return [
        Text(strings.rateInUseAbout, style: Look.of(context).body),
        _Options([
          for (final kind in [RateKind.market, RateKind.official])
            OptionTile(
              title: strings.rateKind(kind),
              about: switch (currency.latest[kind]) {
                null => null,
                final RecordedRate rate => rateWithCurrency(writer, rate.rate),
              },
              isChosen: kind == currency.inUse,
              onTap: switch (currency.latest[kind]) {
                null => null,
                _ => () => choose(kind),
              },
              whyNot: strings.recordRateFirst,
            ),
        ]),
      ];
    },
  );
}

/// Whether a customer sees the equivalent in USD beside the pounds (C-03).
final class CustomerSeesScreen extends StatelessWidget {
  const CustomerSeesScreen({super.key});

  static const _circular = BusinessDate(2026, 12, 16);

  @override
  Widget build(BuildContext context) => _CurrencyPage(
    title: Strings.of(context).customerSees,
    builder: (context, person, currency, save) {
      final strings = Strings.of(context);
      final writer = Writing.of(context);
      final present = currency.customerSeesIn(person.branch);
      final rate = currency.rateInUse?.rate ?? _sampleRate;
      final price = convert(exampleBase, rate).amount;
      Future<void> choose(CustomerSees sees) async {
        if (sees == present) return;
        final isSure =
            sees == CustomerSees.poundsOnly ||
            await askFirst(
              context,
              QuestionDialog(
                question: strings.showUsdQuestion,
                explanation: strings.showUsdBody(writer.longDate(_circular)),
                yes: strings.showUsd,
              ),
            );
        if (isSure) await save((book) => book.letCustomersSee(by: person, sees: sees));
      }

      return [
        Text(strings.customerSeesAbout, style: Look.of(context).body),
        _Options([
          for (final sees in CustomerSees.values)
            OptionTile(
              title: customerChoice(strings, sees),
              about: writer.forCustomer(price, rates: [rate], sees: sees),
              isChosen: sees == present,
              onTap: () => choose(sees),
            ),
        ]),
      ];
    },
  );

  /// Until the shop has a rate, the sample is told with this one.
  static final _sampleRate = ExchangeRate(Currency.syp, 157500000, RateKind.market);
}

/// How cash in pounds is rounded, with an example that follows the choice.
final class CashRoundingScreen extends StatelessWidget {
  const CashRoundingScreen({super.key});

  static const _example = Money(2106564, Currency.syp);

  @override
  Widget build(BuildContext context) => _CurrencyPage(
    title: Strings.of(context).cashRounding,
    builder: (context, person, currency, save) {
      final look = Look.of(context);
      final strings = Strings.of(context);
      final writer = Writing.of(context);
      final rounding = currency.rounding;
      final example = rounding.settle(_example);
      Widget heading(String text) => Semantics(header: true, child: Text(text, style: look.strong));
      Widget tile(String text, {required bool isChosen, required VoidCallback onTap}) => Expanded(
        child: ChoiceTile(
          isChosen: isChosen,
          onTap: isChosen ? () {} : onTap,
          child: Text(text, style: look.strong, textAlign: TextAlign.center),
        ),
      );
      Widget direction(RoundingDirection direction) => tile(
        switch (direction) {
          RoundingDirection.nearest => strings.roundNearest,
          RoundingDirection.up => strings.roundUp,
          RoundingDirection.down => strings.roundDown,
          RoundingDirection.off => strings.roundOff,
        },
        isChosen: direction == rounding.direction,
        onTap: () => save((book) => book.changeRounding(by: person, direction: direction)),
      );
      return [
        Text(strings.cashRoundingAbout, style: look.body),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpace.s8,
          children: [
            heading(strings.roundingDirection),
            Row(spacing: AppSpace.s8, children: [direction(RoundingDirection.nearest), direction(RoundingDirection.up)]),
            Row(spacing: AppSpace.s8, children: [direction(RoundingDirection.down), direction(RoundingDirection.off)]),
          ],
        ),
        if (!rounding.isOff)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpace.s8,
            children: [
              heading(strings.roundingStep(writer.symbolOf(Currency.syp))),
              Row(
                spacing: AppSpace.s8,
                children: [
                  for (final step in CashRounding.steps)
                    tile(
                      writer.count(step),
                      isChosen: step == rounding.step,
                      onTap: () => save((book) => book.changeRounding(by: person, step: step)),
                    ),
                ],
              ),
            ],
          ),
        Text(
          rounding.isOff
              ? strings.roundingExampleOff(writer.amount(example.due))
              : strings.roundingExample(
                  writer.amount(example.due),
                  writer.amount(example.paid),
                  writer.amount(example.difference, signed: true),
                ),
          style: look.body,
        ),
      ];
    },
  );
}

final class _Options extends StatelessWidget {
  const _Options(this.options);

  final List<Widget> options;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: AppSpace.s8, children: options);
}
