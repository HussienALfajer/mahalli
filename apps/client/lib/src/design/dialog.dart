import 'package:material_ui/material_ui.dart';

import '../l10n/generated/strings.dart';
import 'controls.dart';
import 'look.dart';
import 'tokens.g.dart';

/// A question before something that cannot be undone. The title is the question and the buttons are the answers.
final class QuestionDialog extends StatelessWidget {
  const QuestionDialog({
    required this.question,
    required this.explanation,
    required this.yes,
    this.no,
    this.isDestructive = false,
    this.isLikelyMistake = false,
    super.key,
  });

  final String question;

  /// What the answer changes, and what stays.
  final String explanation;

  /// The answer that goes on. It names what it does, because "yes" alone says nothing.
  final String yes;

  /// The answer that changes nothing, where «back» does not say it.
  final String? no;

  /// Something is cancelled or deleted.
  final bool isDestructive;

  /// Going on would probably save a mistake, so the answer that changes nothing is the black one. Both keep their places.
  final bool isLikelyMistake;

  static const _width = 440.0;

  @override
  Widget build(BuildContext context) {
    final goesOn = AppButton(
      yes,
      kind: isLikelyMistake
          ? ButtonKind.outlined
          : isDestructive
          ? ButtonKind.dangerConfirm
          : ButtonKind.main,
      onPressed: () => Navigator.of(context).pop(true),
    );
    final stays = AppButton(
      no ?? Strings.of(context).back,
      kind: isLikelyMistake ? ButtonKind.main : ButtonKind.outlined,
      onPressed: () => Navigator.of(context).pop(false),
    );
    final isDesk = Look.of(context).isDesk;
    return AlertDialog(
      constraints: isDesk ? const BoxConstraints(minWidth: _width, maxWidth: _width) : null,
      title: Text(question),
      content: Text(explanation),
      actionsOverflowButtonSpacing: AppSpace.s8,
      actions: isDesk
          ? [stays, goesOn]
          // On a phone both are as wide as the question and stand in the same place in every question.
          : [
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: AppSpace.s8, children: [goesOn, stays]),
            ],
    );
  }
}

/// Shows [dialog] and says whether the person goes on. A tap beside it means no.
Future<bool> askFirst(BuildContext context, QuestionDialog dialog) async =>
    await showDialog<bool>(context: context, builder: (_) => dialog) ?? false;
