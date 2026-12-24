import 'dart:async';
import 'dart:convert';

import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:material_ui/material_ui.dart';

import '../app/scope.dart';
import '../design/controls.dart';
import '../design/look.dart';
import '../design/page.dart';
import '../design/rows.dart';
import '../design/values.dart';
import '../design/writing.dart';
import '../l10n/generated/strings.dart';
import 'attention.dart';
import 'form_support.dart';

/// A new trial entry. What is typed is kept as a draft of this person until it is saved.
final class EntryForm extends StatefulWidget {
  const EntryForm({super.key});

  @override
  State<EntryForm> createState() => _EntryFormState();
}

final class _EntryFormState extends State<EntryForm> with Working {
  late final _shop = ShopScope.of(context).shop;
  late final Employee _person = ShopScope.of(context).person;
  final _description = TextEditingController();
  final _amount = TextEditingController();

  /// What stands in the field is counted in old pounds, as in a paper ledger (S-002, BR-21).
  var _isInOldPounds = false;

  var _tried = false;
  ClockProblem? _clockProblem;

  Timer? _draftTimer;

  /// Whether something typed is not yet in the draft.
  var _isDirty = false;

  @override
  void initState() {
    super.initState();
    unawaited(_readDraft());
  }

  @override
  void dispose() {
    _draftTimer?.cancel();
    // The screen also closes when the person is signed out after a while; what was typed stays theirs.
    unawaited(_keepDraft());
    _description.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _readDraft() async {
    final draft = await _shop.entries.draft(_person);
    if (draft == null || !mounted || _isDirty) return;
    if (jsonDecode(draft) case {'description': final String description, 'amount': final String amount} && final Map<String, Object?> all) {
      setState(() {
        _description.text = description;
        _amount.text = amount;
        // A draft of an earlier version does not say it.
        _isInOldPounds = all['old_pounds'] == true;
      });
    }
  }

  void _onChanged([String? _]) {
    _isDirty = true;
    _draftTimer?.cancel();
    _draftTimer = Timer(const Duration(milliseconds: 500), () => unawaited(_keepDraft()));
    setState(() {});
  }

  Future<void> _keepDraft() async {
    if (!_isDirty) return;
    _isDirty = false;
    final isEmpty = _description.text.isEmpty && _amount.text.isEmpty;
    final content = isEmpty
        ? null
        : jsonEncode({'description': _description.text, 'amount': _amount.text, if (_isInOldPounds) 'old_pounds': true});
    try {
      await _shop.entries.saveDraft(_person, content);
    } on Object {
      // Only the draft is at stake. Saving the entry itself reports what is wrong with the storage.
      _isDirty = true;
    }
  }

  static const _currency = Currency.syp;

  /// The amount as it is typed at this moment. Saving reads it again: the one that the screen was last drawn with may lack
  /// the last digits when Enter follows them quickly.
  AmountReading get _typedAmount => _isInOldPounds ? readOldPounds(_amount.text) : readAmount(_amount.text, _currency);

  Future<void> _save() async {
    setState(() {
      _tried = true;
      _clockProblem = null;
    });
    final description = _description.text.trim();
    final typed = _typedAmount;
    if (typed is! AmountRead || description.isEmpty) return;
    final strings = Strings.of(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final device = thisDevice(strings, isDesk: Look.of(context).isDesk);
    _draftTimer?.cancel();
    await work(() async {
      try {
        final number = await _shop.entries.issue(by: _person, description: description, amount: typed.money);
        _isDirty = false;
        navigator.pop();
        showMessage(messenger, strings.entrySaved(ValueWriter.identifier('$number')));
      } on WrongClock catch (wrong) {
        _clockProblem = wrong.problem;
      }
    }, explain: (_) => strings.notSaved(device));
  }

  /// Nothing can be saved before the time is right, so what was typed is saved as soon as it is.
  Future<void> _setClock() async {
    // It may have been set right outside the application meanwhile.
    if (_shop.clock.problem != null) await ClockBand.setClock(context);
    if (mounted) await _save();
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final writer = Writing.of(context);
    final amountError = switch (_typedAmount) {
      AmountRead() => null,
      AmountRefused(:final problem) => _explain(problem, strings, writer, isOld: _isInOldPounds),
    };
    return AppPage(
      title: strings.newEntry,
      main: AppButton(
        _clockProblem == null ? strings.saveEntry : strings.setClock,
        busy: working,
        busyLabel: strings.saving,
        onPressed: _clockProblem == null ? _save : _setClock,
      ),
      children: [
        if (failure case final String failure) FailureBand(title: strings.entryNotSavedTitle, body: failure),
        if (_clockProblem case final ClockProblem problem) ClockBand(problem: problem, refused: strings.entryNotSavedTitle),
        AppField(
          key: const ValueKey('entryDescription'),
          label: strings.entryDescription,
          help: strings.entryDescriptionHelp,
          error: _tried && _description.text.trim().isEmpty ? strings.entryDescriptionMissing : null,
          controller: _description,
          onChanged: _onChanged,
          autofocus: true,
        ),
        AppField(
          key: const ValueKey('entryAmount'),
          label: _isInOldPounds ? strings.entryAmountOldPounds : strings.entryAmount(writer.symbolOf(_currency)),
          help: strings.entryAmountHelp(_isInOldPounds ? _typedOld(writer, _example) : _typed(writer, _example)),
          reading: switch (_typedAmount) {
            AmountRead(:final money) when _isInOldPounds => strings.willBeSavedAs(writer.amount(money)),
            _ => null,
          },
          error: _tried ? amountError : null,
          controller: _amount,
          onChanged: _onChanged,
          onSubmitted: (_) => _save(),
          keyboard: const TextInputType.numberWithOptions(decimal: true),
          isIdentifier: true,
          action: TextInputAction.done,
        ),
        RowGroup(
          child: SwitchRow(
            label: strings.amountIsInOldPounds,
            value: _isInOldPounds,
            onChanged: (on) {
              _isInOldPounds = on;
              _onChanged();
            },
          ),
        ),
      ],
    );
  }

  static const _example = Money(2551000, Currency.syp);

  /// An amount as a person types it. Without a thousands mark it can be read in one way only.
  static String _typed(ValueWriter writer, Money money) => writer.amountDigits(money, grouped: false);

  /// The same amount as it stands in a paper ledger.
  static String _typedOld(ValueWriter writer, Money money) => writer.count(inOldPounds(money), grouped: false);

  static String _explain(AmountProblem problem, Strings strings, ValueWriter writer, {required bool isOld}) {
    final example = isOld ? _example : const Money(150000, Currency.syp);
    final plain = isOld ? _typedOld(writer, example) : _typed(writer, example);
    return switch (problem) {
      AmountProblem.empty => strings.amountMissing,
      AmountProblem.notANumber => strings.amountNotANumber(plain),
      AmountProblem.ambiguous => strings.amountAmbiguous(plain),
      AmountProblem.tooManyDecimals when isOld => strings.oldPoundsWithDecimals(plain),
      AmountProblem.tooManyDecimals => strings.amountTooManyDecimals(_typed(writer, const Money(150050, Currency.syp))),
      AmountProblem.tooLarge => strings.amountTooLarge,
    };
  }
}
