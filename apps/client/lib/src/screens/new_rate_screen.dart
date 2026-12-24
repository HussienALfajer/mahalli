import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:material_ui/material_ui.dart';

import '../app/scope.dart';
import '../design/controls.dart';
import '../design/dialog.dart';
import '../design/look.dart';
import '../design/page.dart';
import '../design/values.dart';
import '../design/writing.dart';
import '../l10n/generated/strings.dart';
import 'attention.dart';
import 'exchange_rate_screen.dart';
import 'form_support.dart';
import 'frame.dart';
import 'words.dart';

/// A rate of one kind or of both. It counts from the moment it is saved.
final class NewRateScreen extends StatefulWidget {
  const NewRateScreen({super.key});

  static Route<void> route() => MaterialPageRoute<void>(builder: (_) => const NewRateScreen());

  @override
  State<NewRateScreen> createState() => _NewRateScreenState();
}

final class _NewRateScreenState extends State<NewRateScreen> with Working {
  final _typed = {for (final kind in RateKind.values) kind: TextEditingController()};
  var _tried = false;
  ClockProblem? _clockProblem;

  /// The kind in use, as it was when the form opened: the fields do not change places while somebody types.
  RateKind? _first;
  List<RateKind> get _kinds => [_first ?? RateKind.market, (_first ?? RateKind.market).other];

  @override
  void dispose() {
    for (final typed in _typed.values) {
      typed.dispose();
    }
    super.dispose();
  }

  RateReading _reading(RateKind kind) => readRate(_typed[kind]!.text, kind);
  bool get _isEmpty => _typed.values.every((typed) => typed.text.trim().isEmpty);

  Future<void> _save(Employee person) async {
    if (_isEmpty) return;
    setState(() {
      _tried = true;
      _clockProblem = null;
    });
    final rates = <ExchangeRate>[];
    for (final kind in _kinds) {
      switch (_reading(kind)) {
        case RateRead(:final rate):
          rates.add(rate);
        case RateRefused(problem: RateProblem.empty):
          break;
        case RateRefused():
          return;
      }
    }
    final currency = ShopScope.of(context).shop.currency;
    final strings = Strings.of(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final device = thisDevice(strings, isDesk: Look.of(context).isDesk);
    List<RateDoubt>? doubts;
    do {
      final accepted = doubts ?? const <RateDoubt>[];
      doubts = null;
      await work(() async {
        try {
          await currency.record(by: person, rates: rates, accepted: accepted);
          // Signed out, or without the permission, somebody has left this page already.
          if (mounted) navigator.pop();
          showMessage(messenger, strings.rateSaved);
        } on RatesInDoubt catch (inDoubt) {
          doubts = inDoubt.doubts;
        } on WrongClock catch (wrong) {
          _clockProblem = wrong.problem;
        }
      }, explain: (error) => explainRate(strings, error, device));
      // A rate that arrives while the question stands may be a new reason to ask.
    } while (mounted && doubts != null && await _isSure(doubts!) && mounted);
  }

  Future<bool> _isSure(List<RateDoubt> doubts) {
    final strings = Strings.of(context);
    return askFirst(
      context,
      QuestionDialog(
        question: strings.rateDoubtful,
        explanation: [for (final doubt in doubts) ..._sentences(doubt)].join('\n'),
        yes: strings.saveRate,
        no: strings.editRate,
        isLikelyMistake: doubts.any((doubt) => doubt is FarFromLatest && doubt.inNewPounds != null),
      ),
    );
  }

  List<String> _sentences(RateDoubt doubt) {
    final strings = Strings.of(context);
    final writer = Writing.of(context);
    final kind = strings.rateKind(doubt.entered.kind);
    final entered = writer.rate(doubt.entered);
    return switch (doubt) {
      FirstOfItsKind() => [strings.rateFirstOfKind(kind, entered, writer.count(inOldPounds(doubt.entered.ofOneDollar)))],
      FarFromLatest(:final latest, :final percent, :final isHigher, :final inNewPounds) => [
        (isHigher ? strings.rateHigher : strings.rateLower)(kind, writer.rate(latest), entered, writer.percent(percent)),
        if (inNewPounds != null) strings.ratePerhapsOld(writer.amountDigits(inNewPounds, decimals: true)),
      ],
    };
  }

  /// Nothing can be saved before the time is right, so what was typed is saved as soon as it is.
  Future<void> _setClock(Employee person) async {
    // It may have been set right outside the application meanwhile.
    if (ShopScope.of(context).shop.clock.problem != null) await ClockBand.setClock(context);
    if (mounted) await _save(person);
  }

  @override
  Widget build(BuildContext context) => PersonBuilder(
    builder: (context, person, facts) {
      final strings = Strings.of(context);
      if (!person.currencyRights.recordsRates) return NoPermission(body: strings.needsPermissionBody);
      final writer = Writing.of(context);
      _first ??= facts.currency?.inUse;
      AppField field(RateKind kind, {required bool isFirst}) {
        final latest = facts.currency?.latest[kind];
        final reading = _reading(kind);
        return AppField(
          key: ValueKey('rate-${kind.name}'),
          label: strings.rateField(strings.rateKind(kind), writer.symbolOf(Currency.syp), writer.amount(const Money(100, Currency.usd))),
          help: latest == null ? strings.rateFieldFirst : strings.rateFieldHelp(writer.rate(latest.rate)),
          reading: switch (reading) {
            RateRead(:final rate) => oldPounds(context, rate.ofOneDollar),
            RateRefused() => null,
          },
          error: switch (reading) {
            RateRefused(:final problem) when _tried => _explain(problem, strings, writer),
            _ => null,
          },
          controller: _typed[kind]!,
          onChanged: (_) => setState(() {}),
          onSubmitted: isFirst ? null : (_) => _save(person),
          keyboard: const TextInputType.numberWithOptions(decimal: true),
          isIdentifier: true,
          autofocus: isFirst,
          action: isFirst ? TextInputAction.next : TextInputAction.done,
        );
      }

      return LeaveGuard(
        isDirty: !_isEmpty,
        child: AppPage(
          title: strings.newRate,
          main: AppButton(
            _clockProblem == null ? strings.saveRate : strings.setClock,
            busy: working,
            busyLabel: strings.saving,
            whyNot: strings.rateMissing,
            onPressed: _isEmpty ? null : () => _clockProblem == null ? _save(person) : _setClock(person),
          ),
          children: [
            if (failure case final String failure) FailureBand(title: strings.rateNotSavedTitle, body: failure),
            if (_clockProblem case final ClockProblem problem) ClockBand(problem: problem, refused: strings.rateNotSavedTitle),
            field(_kinds.first, isFirst: true),
            field(_kinds.last, isFirst: false),
          ],
        ),
      );
    },
  );

  static const _example = Money(15750, Currency.syp);

  static String? _explain(RateProblem problem, Strings strings, ValueWriter writer) {
    final example = writer.amountDigits(_example, decimals: true, grouped: false);
    return switch (problem) {
      // The other one may be the one that changed.
      RateProblem.empty => null,
      RateProblem.notANumber => strings.amountNotANumber(example),
      RateProblem.ambiguous => strings.amountAmbiguous(example),
      RateProblem.tooManyDecimals => strings.rateTooManyDecimals(example),
      RateProblem.zero => strings.rateZero,
      RateProblem.tooLarge => strings.rateTooLarge,
    };
  }
}
