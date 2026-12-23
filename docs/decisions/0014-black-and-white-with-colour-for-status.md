# 0014 Black and white for the interface, colour only for status

- Status: accepted
- Date: 2026-12-23
- Decides: D-13, the first part again: colours, type and basic components. The logo and icon (after Q-11), charts and printed paper stay open
- Accepted by: the owner, on 2026-12-23 (asked for black and white, and chose it after seeing eight screens of a shop in it and the same screens in ink)

Supersedes 0013. What 0013 decided and nothing here changes is repeated below, so that this record stands alone.

## Context

The owner looked at the screens of the walking skeleton and wanted the look changed. They brought a design system taken from the Claude Desktop application as an inspiration, not as a source to copy, and asked for a system that is clear and easy for a phone shop, documented the way that one is.

The conditions of 0013 hold: bright shops, cheap phones, old monitors (Q-10), people who are not computer experts, all day, in Arabic. Most of what they look for on a screen is a number or a status.

In 0013 the main colour was ink, a dark blue. The blue marked the main button, the chosen row, the links and the field being typed in, so on every screen the strongest colour said nothing about the work.

## Options considered

- **A. Stay with ink**, and take over the other improvements only. Blue shows at once what can be pressed and what is chosen, and nothing has to replace it.
- **B. Black, white and greys for the interface, colour for status only.** A coloured thing on a screen is then always news: ready, waiting, late. It goes with any shop's logo. What blue did for nothing must be done by shape: an edge, a bar, an underline.
- **C. Take over the attached system.** 730 values, controls of 32 px, muted text at 3.6:1, field edges at 1.25:1, no Arabic font, no table and no rule for amounts. Made for reading and writing long texts on good screens.

All three are values in this repository, so Syria does not separate them, and all three can be drawn and checked here.

### Seen before choosing

| Looked at | Seen |
|---|---|
| Invoice, stock, repair tickets and one ticket, on Windows at 1366 x 720 and on a phone at 360 x 800, in A and in B | Kept in `docs/design/samples/`; the same invoice in both colours is `docs/design/samples/black-white-or-ink.png` |
| A review by a separate session that had not made them | Ten findings, all corrected. The ones that shaped the rules: the greys of "chosen", "being worked on" and "cannot be pressed" were too close, so a status in work is outlined and never a grey fill; amounts on the phone were not aligned on the last digit |
| [Microsoft's guidance on colour](https://learn.microsoft.com/en-us/windows/win32/uxguide/vis-color) | Design without colour first; never let colour alone carry a meaning |
| Shopify's change of its main button from green to black | Known from a search summary only; the page itself did not open |
| Studies that compare black and coloured main buttons | None found. That B is faster to read is a judgement, not a measurement |

## Decision

We will use **B**.

1. **Black acts, grey places, colour tells.** A black fill is the next step and stands once on a screen. A grey fill with a black bar or edge is what is chosen. Green, amber and red are a status, and red is also the button that cancels.
2. **What blue used to show is now shown by shape.** The chosen row has a bar at its start; a chosen tile has a black edge of 2 px; a text button is underlined; what the keyboard stands on has a black ring with a gap; the field being typed in has a black edge of 2 px.
3. **A usual state is quiet.** «في المخزون» and «مستلَم» are plain text. Work in progress is outlined. Only what waits, is late or is done has a coloured chip.
4. **The number people came for is the largest thing on the screen**: 44 on Windows, 36 on a phone. Nothing is smaller than 14, and reading text is 16 on both; Arabic letters look smaller than Latin ones at the same size.
5. From 0013, unchanged: `docs/design/tokens.json` is the only source of colours, sizes and spacing; Flutter's Material components, restyled by one theme, and own ones only where Material has nothing; two densities; status by icon and word; one light theme; motion only where it explains something.
6. **Documented like the system the owner brought**: numbered chapters in one guide, tables written from the values, and one page for each component with its properties and every state. Two things are added that it lacks: when to use a component and when not, and the job of every value. The pictures on those pages are drawn by the application itself.

## Consequences

- A status now stands out without competition. A screen with nothing to report is black, white and grey, which some will call plain.
- Blue is what people expect of something they can press. Underlines and edges replace it, and a control that forgets its edge is now invisible as a control. The rules in the guide and the approved images have to hold that.
- Greys look alike on an old monitor. No meaning may hang on the difference between two greys; `selected` therefore always comes with a bar or an edge.
- Every approved image changes at once, and is looked at once.
- The logo can have any colour (Q-11).
- The samples show screens that are not specified yet. Their menu, tabs and shortcut keys settle nothing: navigation is D-16.
- Not tried: a real cheap phone, an old monitor, sunlight, a colour-blind reader, a seller at work.

## Confirmation

- `node scripts/verify.mjs` fails when a pair of colours in `docs/design/tokens.json` has too little contrast, when a value does not say its job, when the Dart theme or the tables of the guide differ from the values, when a screen writes a colour or a text style of its own, and when a component has no page.
- An approved image of every component, in both densities and in every state it has, in `apps/client/test/approved/components/`.
- "One black button" and "no meaning by grey alone" are checked by a reviewer against the approved images.

## Revisit when

- The pilot shop does not find a button, or does not see which row is chosen.
- The logo is designed (Q-11) and a colour of the brand is wanted in the interface. It would replace `primary`, and nothing else.
- Restyling a Material component costs more than building it: then that one becomes our own.
