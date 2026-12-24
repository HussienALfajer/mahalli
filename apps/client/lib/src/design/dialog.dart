import 'package:material_ui/material_ui.dart';

import '../l10n/generated/strings.dart';
import 'controls.dart';
import 'tokens.g.dart';

/// A question before something that cannot be undone. The title is the question and the buttons are the answers.
final class QuestionDialog extends StatelessWidget {
  const QuestionDialog({
    required this.question,
    required this.explanation,
    required this.yes,
    this.no,
    this.isDestructive = false,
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

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(question),
    content: Text(explanation),
    actionsOverflowButtonSpacing: AppSpace.s8,
    actions: [
      AppButton(no ?? Strings.of(context).back, kind: ButtonKind.outlined, onPressed: () => Navigator.of(context).pop(false)),
      AppButton(yes, kind: isDestructive ? ButtonKind.dangerConfirm : ButtonKind.main, onPressed: () => Navigator.of(context).pop(true)),
    ],
  );
}

/// Shows [dialog] and says whether the person goes on. A tap beside it means no.
Future<bool> askFirst(BuildContext context, QuestionDialog dialog) async =>
    await showDialog<bool>(context: context, builder: (_) => dialog) ?? false;
