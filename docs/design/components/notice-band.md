# Notice band

Something went wrong, or needs attention before the work goes on.

Code: `NoticeBand`, `BandKind` in `apps/client/lib/src/design/states.dart`.

![On a phone](../../../apps/client/test/approved/components/notice-band-touch.png)

![On Windows](../../../apps/client/test/approved/components/notice-band-desk.png)

## When to use it

- `bad`: something was not done.
- `warn`: nothing is lost, but something has to be set right.
- When the band says why the main button of the screen was refused, that button becomes the way out: «لم تُحفظ الحركة» above, «ضبط الوقت» as the black button. The band then has no button of its own.

## When not to

- For good news: a [short message](short-message.md).
- For being offline: the [sync line](sync-line.md). Nothing is wrong, and work goes on.
- For the mistake in one field: the field says it.

## Properties

| Property | What it does |
|---|---|
| `title` | What happened |
| `body` | Why, and what to do now. Several things that happened are lines, with a small space between them |
| `kind` | `bad` or `warn` |
| `action`, `onAction` | The button that does it, outlined |
| `busy`, `busyLabel` | While that runs |

## States

| State | Looks and behaves |
|---|---|
| Error | Pale red, a red icon, a red title, dark text |
| Something was not saved | The form scrolls up to the band: it stands first on the page, and whoever pressed save may be far below it |
| Attention | Amber, with a triangle |
| Trying again | The button shows progress and keeps its width |

## Words

- The title says what happened in the past tense: «لم تُحفظ الحركة». Not «خطأ».
- The body ends with what to do: «تأكد من وجود مساحة فارغة، ثم حاول مجددًا.»
- It says what was not lost: «بياناتك لم تُحذف.»

## How it is checked

- Its images above, in both sizes, are compared on every run of `apps/client/test/component_sheet_test.dart`.
- A screen reader is told when a band appears.
- `join-unreachable`, `entry-form-clock`, `opening-failed` among the images of the screens.
