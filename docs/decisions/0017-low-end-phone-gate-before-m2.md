# 0017 The low-end phone gate of 0003 is due before M2, not before M1

- Status: accepted
- Date: 2026-12-24
- Decides: when the gate in "Confirmation" of 0003 is due. Everything else in 0003 stays
- Accepted by: the owner, on 2026-12-24 (chose "measure here, then build" when told that the connected phone is not a low-end one)

## Context

0003 asks for a measurement on a real low-end phone with 2 to 3 GB of memory before the first features are built. The phone at hand is a Samsung Galaxy A56 (SM-A566B, Android 17, 7.6 GB of memory reported, 64-bit only). A failure on it would settle the matter; a pass does not, because a cheap phone is several times slower.

### Measured on the Galaxy A56

Release build of the walking skeleton, 64-bit, installed over USB. The rows, the PIN check and the saves were timed by a throwaway program that starts the same application on a database of 1,000 entries. Typing and scrolling were touches sent to the real screen and Samsung's own keyboard.

| Asked by | Limit on a low-end phone | On the A56 | Room |
|---|---|---|---|
| 0003: opening | 3 s | 310 to 370 ms in eight cold starts; 417 to 752 ms in six right after installing; 372 to 422 ms in five with 1,000 entries | 8 times; 4 times at the worst |
| 0003: typing Arabic and digits in one field | behaves correctly | letters join, Arabic-Indic digits stand in order, deleting and typing in the middle of the text work | |
| 0003: scrolling 1,000 rows | smooth | 1,531 frames, none over 8.3 ms to build or to draw (99 of 100 under 5.4 ms) | 3 times against 60 frames a second |
| 0011: PIN check | 1 s | median 209 ms, longest 257 ms, in 12 | 4 to 5 times |
| 0006: a save | 0.1 s | median 11 to 15 ms, longest 48 ms | 7 times; 2 times at the worst |
| Memory at the sign-in screen | none set | 263 MB, of which 176 MB is graphics of a 1080 x 2340 screen | |

The session had set five times as the room it wanted to see before it measured. The opening and the median save have it. **The PIN check misses it by a little**, and is the figure most likely to fail on a cheap phone. It is a setting (0011), not a property of Flutter.

Found by the measurement and corrected the same day: every screen with a saving button redrew itself about 120 times a second while nobody touched it, because the hidden progress mark of the button kept turning.

## Options considered

- **A. Wait for a low-end phone.** What 0003 says. Nothing is built until one is found.
- **B. Build the first slices now and measure before M2.** Work goes on. If the cheap phone then fails, the screens built meanwhile are written again.

Both can be checked on this machine and need nothing from outside Syria.

## Decision

We will use **B**. The gate is **postponed, not passed**. The first milestone may be built; no slice of M2 starts before the gate of 0003, with the PIN check of 0011, was run on a real phone with 2 to 3 GB of memory.

## Consequences

- If the gate fails, what M1 built in Flutter is at risk, and 0003 is reopened with more to lose than today.
- The 32-bit build has not run on any real phone: this one runs 64-bit programs only.
- Daylight, a cheap touch screen and a slow memory chip stay untested until then.

## Confirmation

- Before M2: the same measurements on the low-end phone, recorded in the session log and in `docs/progress/STATUS.md`.
- `apps/client/test/behaviour_test.dart` fails when a form that nobody touches asks for another frame.

## Revisit when

- A low-end phone is at hand. It is measured then, whatever milestone is being built.
