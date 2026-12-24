# Button

Does something, now.

Code: `AppButton`, `ButtonKind`, `FinishArea` in `apps/client/lib/src/design/controls.dart`; the look is in the theme, `apps/client/lib/src/design/look.dart`.

![On a phone](../../../apps/client/test/approved/components/button-touch.png)

![On Windows](../../../apps/client/test/approved/components/button-desk.png)

## When to use it

- `main`: the next step. Once on a screen, once in a dialog.
- `outlined`: everything else that is done often: print, set the time, go back in a dialog.
- `text`: something that leads aside and changes nothing.
- `danger`: cancels or deletes. It stands apart from the main button and always leads to a [dialog](dialog.md).
- `dangerConfirm`: the answer inside that dialog, and nowhere else.

## When not to

- To choose one of several things: a [choice tile](choice-tile.md).
- For a status, even if it is green or red: a [status chip](status-chip.md).
- Two black buttons side by side. If both seem equal, one of them is not the next step.

## Properties

`AppButton`

| Property | What it does |
|---|---|
| `label` | The words |
| `onPressed` | What happens. Null: it cannot be pressed now |
| `kind` | One of the five above; `main` when left out |
| `icon` | Before the words. For the actions a person looks for by shape: new, scan, print |
| `busy`, `busyLabel` | While the work runs: progress and other words, the same width |
| `whyNot` | What is missing, below the button while it cannot be pressed |
| `shortcut` | The key that does the same, such as F3, after the words. On Windows only |
| `states` | Shows a state in the component sheet without a pointer. No screen sets it |

`FinishArea`

| Property | What it does |
|---|---|
| `child` | Buttons inside it get the height `finish`. [Page and panel](page-and-panel.md) puts it around the main button, so a screen seldom needs it |

## States

| State | Looks and behaves |
|---|---|
| Usual | As in the picture |
| Under the pointer, and pressed | See the table below |
| Keyboard | A ring of 3 with a gap of 2; red around a red button. Enter and the space bar press it |
| Busy | Keeps its colour and its width. A second press does nothing, so nothing is saved twice |
| Cannot be pressed | See the table below. Says why with `whyNot`, unless the reason stands beside it already |

| Kind | Usual | Under the pointer | Pressed | Cannot be pressed |
|---|---|---|---|---|
| `main` | `primary` | `primaryHover` | `primaryPressed` | `sunken` |
| `outlined` | White, edge in `lineStrong` | `page` | `selected` | White, edge in `line` |
| `text` | Underlined words | `page` | `selected` | Muted words, no line below them |
| `danger` | Underlined words in `bad` | `badSoft` | `badSoft`, words in `badPressed` | Muted words, no line below them |
| `dangerConfirm` | `bad` | `badPressed` | `badPressed` | `sunken` |

## Sizes

Height `control`; `finish` for the button that finishes a screen. Never narrower than `smallestTarget`. Corners `control`, `s16` at the sides. The numbers are in chapter 6 of the [guide](../README.md#6-sizes-space-and-corners).

## Words

- A verb and what it acts on: «حفظ الحركة», not «موافق».
- The words while busy say the same action: «جارٍ الحفظ».
- `whyNot` says what to do: «اختر التاريخ والساعة أولًا.»

## How it is checked

- Its images above, in both sizes, are compared on every run of `apps/client/test/component_sheet_test.dart`.
- That a second press does nothing: `apps/client/test/behaviour_test.dart`.
- The ring under a real Tab key: `start-keyboard` among the images of the Windows screens.
