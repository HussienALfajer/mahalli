# Status chip

Where something stands, in an icon and one or two words.

Code: `StatusChip`, `StatusKind` in `apps/client/lib/src/design/status.dart`.

![On a phone](../../../apps/client/test/approved/components/status-chip-touch.png)

![On Windows](../../../apps/client/test/approved/components/status-chip-desk.png)

## When to use it

- In a row, when the status is not the usual one.
- At the top of a document or a ticket, always.

## When not to

- On every row of a list. When all devices are in stock, none says so.
- For something that can be pressed. A chip has no edge that says "press me", and does nothing.
- For a message: a sentence, or what to do: a [notice band](notice-band.md).

## Properties

| Property | What it does |
|---|---|
| `label` | The word |
| `kind` | What the status asks of the reader, see below |
| `icon` | Another icon, where the one of the kind says too little: a truck for «عند ورشة خارجية» |

## States

| State | Looks and behaves |
|---|---|
| `quiet` | Muted icon and word, no box: the usual state, or nothing begun: «مستلَم» |
| `work` | White with a black edge: somebody works on it, or a fact worth knowing: «قيد الإصلاح», «برسم الأمانة» |
| `waiting` | Amber: it waits for a person or a part: «بانتظار قطعة» |
| `done` | Green: finished, ready, paid: «جاهز للتسليم» |
| `bad` | Red: late, missing, cancelled: «متأخر» |

## Words

- A state, not an action: «جاهز للتسليم», not «سلّم الجهاز».
- The same word everywhere for the same state; the words are in `GLOSSARY.md`.

## How it is checked

- Its images above, in both sizes, are compared on every run of `apps/client/test/component_sheet_test.dart`.
- The colours are checked for contrast in `docs/design/tokens.json`.
- No screen uses it yet. The first will be a screen of M1.
