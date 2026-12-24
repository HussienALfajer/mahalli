# Dialog

A question before something that cannot be undone.

Code: `QuestionDialog`, `askFirst` in `apps/client/lib/src/design/dialog.dart`. The pickers of date and time are Material's, dressed by the theme: the chosen day is grey with a black edge, and the button that goes on is the black one.

![On a phone](../../../apps/client/test/approved/components/dialog-touch.png)

![On Windows](../../../apps/client/test/approved/components/dialog-desk.png)

## When to use it

- Before a document is cancelled, a draft deleted, a work device removed.
- Before a step that is right in one case and wrong in another.

## When not to

- For something that can be undone. Do it, and say so in a [short message](short-message.md).
- For news, or an error: they stand on the screen.
- After every save. A question that always comes is answered without being read.

## Properties

`QuestionDialog`

| Property | What it does |
|---|---|
| `question` | The title, a question |
| `explanation` | What changes and what stays |
| `yes` | The answer that goes on, in the words of the action |
| `no` | The answer that changes nothing; «رجوع» when left out |
| `isDestructive` | That answer is red |
| `isLikelyMistake` | What was typed is probably wrong, so the answer that changes nothing is the black one: «تعديل» when a rate looks like old pounds. Both keep their places |

`askFirst`

| Property | What it does |
|---|---|
| `dialog` | The question. It returns true only for the answer that goes on |

## States

| State | Looks and behaves |
|---|---|
| Open | The screen behind it is dimmed |
| Phone | Both answers as wide as the question, one below the other, the one that goes on first. So they stand in the same place in every question |
| Windows | 440 wide, the answers beside each other |
| The page it was asked on is taken away | The question goes with it |
| Closed by a tap beside it, or Escape | Means no |

## Words

- The buttons are answers: «رجوع», «حذف المسودة». Never «نعم» and «لا» alone.
- The words of an issued invoice are not «حذف»: it is reversed by «إشعار دائن».

## How it is checked

- Its images above, in both sizes, are compared on every run of `apps/client/test/component_sheet_test.dart`.
- `key-missing-question`, `clock-date`, `clock-time`, and `new-rate-question-old-pounds` with the black answer that changes nothing, among the images of the screens.
