# 0013 One look, kept as values in the repository and applied to Flutter's own components

- Status: superseded by 0014
- Date: 2026-12-23
- Decides: D-13, the first part: colours, type and basic components. The logo and icon (after Q-11), charts and printed paper stay open
- Accepted by: the owner, on 2026-12-23 (chose ink after seeing the same screens in the three colours)

## Context

Every screen from the walking skeleton on needs colours, sizes and components. If each session chooses its own, the product looks like many products, and the approved images of 0004 have nothing to be compared with.

The screens are used in bright shops on cheap phones and old monitors (Q-10), by people who are not computer experts, all day. Much of what they show is status: ready, waiting, late, paid, owed. The interface is Arabic, in one font, with the number rules of 0012.

## Options considered

Components:

- **A. Flutter's Material components, restyled by one theme**, and a few of our own where Material has nothing: amount, status chip, identifier, digit pad, sync line. Focus, keyboard, screen reader and right-to-left behaviour come with them.
- **B. Our own components throughout.** Full control. Every detail of focus, keyboard and selection must be built and tested here.
- **C. A Windows-style package for Windows and Material for Android.** At home on each system. Every screen is then designed and approved twice, against 0003.

Where the design lives:

- **D. One file of values in the repository** (`docs/design/tokens.json`) with a page of rules. Readable by a check, by Claude Code and by a person.
- **E. A design tool such as Figma as the source.** Better for exploring. A second place that can disagree with the code, behind an account with a foreign service (C-09).

Main colour: **ink** (dark blue), **petrol** (blue-green), **violet**. All three pass the contrast check.

None of A, B and D needs anything from outside, so Syria does not separate them. A and D were seen working here without a window.

### Trial in throwaway code

| Tried | Seen |
|---|---|
| A phone invoice, sign-in, a Windows table and a sheet of components, in the three colours | All drawn by Flutter with the real font; the ink ones are kept in `docs/design/samples/` |
| The same look on Material's own buttons, fields, table, dialog and date picker, by theme only | Reached, apart from small corner and size differences. The chosen date in the wide date picker cut off the long month name «كانون الأول» |
| A review by a separate session that had not made them | Twelve findings. The serious ones: the main colour was also the colour of «قيد الإصلاح»; amounts were drawn without piastres and would not have fitted; key edges were too faint for a bright shop; the error looked like an empty list. All corrected |
| Colour of "ready" against the main colour | Petrol is close to the green of «جاهز للتسليم». Ink and violet are not |
| Contrast of every pair that is used together | 25 text pairs at 4.5 or more, 5 edges at 3 or more |

## Decision

We will use A and D, with **ink** as the main colour.

1. `docs/design/tokens.json` is the only source of colours, sizes and spacing. The Dart theme is generated from it. A colour or a font size written in a screen is a fault.
2. `docs/design/README.md` holds the rules: one job for each colour, status by icon and word and not by colour alone, two densities (touch and desk), and five states for every screen.
3. **Status colours are fixed** and separate from the main colour, so a change of the brand later changes no meaning.
4. **One light theme.** No dark one: the scope has none, and it would double the approved images. The values are named by their job, so one can be added.
5. Motion only where it explains something, and never in the way of the next tap.

## Consequences

- The product will not look like a Windows program on Windows. Keyboard use, right-click and dense tables must be designed on purpose (already said in 0003).
- Material changes its look between Flutter versions. The approved images show it; an update may cost a day of correcting the theme.
- Blue is the most common colour for work software. The product is recognised by its name and later its logo, not by its colour.
- Rules on a page are followed only as far as something checks them. Contrast and stray values are checked by a script; "one main button" is checked by a reviewer.
- The samples are not a promise about the layout of any screen.
- The logo will have to live with this colour, or the colour changes with it. Point 3 keeps that cheap.
- Not tried: a real cheap phone, an old monitor, sunlight, large system text, an open keyboard, focus by keyboard.

## Confirmation

- `node scripts/verify.mjs` reads `docs/design/tokens.json` and fails when a listed pair has too little contrast. In place with this record.
- With the walking skeleton: the same script fails when the generated Dart theme differs from the file, and when a screen contains a colour value or a font size of its own.
- In step 3 of M0: an approved image of the component sheet, at both densities, in layer 2 of 0004.
- The low-end phone gate of 0003 includes looking at the samples on that phone in daylight.

## Revisit when

- The logo is designed (Q-11), and the colour does not fit it.
- The pilot shop cannot read something, or takes one status for another.
- Restyling Material costs more than building the component: then that one component becomes our own.
