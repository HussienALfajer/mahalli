# Design system

How every screen of Mahalli looks. Read it before building or reviewing a screen. The values are in `docs/design/tokens.json`; the reasons are in decision 0013, and the rules for Arabic, direction and digits are in decision 0012. Nothing here says what a screen contains: that is the slice spec.

Part one (colours, type, basic components) is decided. The owner has seen it on the first screens and wants changes, so a second session on D-13 comes before M1; until then this file holds. Navigation and the home screen are not decided: they are decision D-16, made before M1, and until then no screen settles them. The rest comes with the screens that need it: charts, printed paper (D-09), the logo and icon (after the name check of Q-11), a dark theme if one is ever asked for.

## Who it is for

A seller at the counter with a customer waiting, a technician with one free hand, an owner who looks at numbers once a day. Cheap phones, old monitors, a bright shop. So: large targets, dark text, few colours, no decoration, and nothing that moves without a reason.

## Colour

A colour has one job.

| Role | Used for | Never for |
|---|---|---|
| `primary` | The one main action of a screen, the current place in the menu, the field being typed in | A status |
| `selected` | The chosen row, name or menu entry | Emphasis |
| `work` | Something is being done: under inspection, under repair | |
| `ok` | Finished, ready, paid | A button |
| `warn` | Waiting for somebody or something; offline | An error |
| `bad` | An error, late, reported; the button that cancels a document | Decoration |
| `lineStrong` | The edge of everything that can be tapped or typed in | |
| `line` | Separating rows and panels | The edge of a button or a field |

- A status is never shown by colour alone: it has an icon and a word.
- A status that has not started («مستلَم») is an outlined chip with no fill.
- One main button per screen or dialog. The second is outlined, the third is text only.

## Type

One family, three weights (400, 500, 600). Sizes are in `tokens.json`; 13 is the smallest anywhere. The largest size on a screen belongs to the number people came for: the amount to pay, the balance.

## Amounts

- Alone: `25,510 ل.س`, the currency smaller and muted, on the left of the number.
- In a column: digits only, aligned on the last digit, the currency in the column's title.
- Piastres are hidden when there are none. When one amount of an invoice or a column has them, all of them show two decimals.
- "Not priced yet" is written in words («لم يُسعَّر»), never as 0.

## Two densities

The same components in two sizes: `touch` for phones and `desk` for Windows. Windows screens use tables; phones use list rows. On both, the main action is always visible without scrolling.

## Components of part one

Built from Flutter's Material components through the theme, except those marked "own". Since Flutter 3.47 they come from the Flutter team's own package `material_ui`; `package:flutter/material.dart` is deprecated and not used. The components are in `apps/client/lib/src/design/`, the approved images of the screens in `apps/client/test/approved/`. All components on one sheet, in both densities: `components-touch.png` and `components-desk.png` there, drawn by `apps/client/test/component_sheet_test.dart`.

| Component | Rules |
|---|---|
| Button | Main, outlined, cancelling (red), text. While saving, it keeps its width, shows progress and cannot be pressed twice |
| Text field | Label above, never inside. One line of help below. An error replaces the help and says what to do |
| Search with barcode | The barcode button carries its word, because scanning is the fastest way to sell |
| Status chip (own) | Icon and word; colours above |
| Amount (own) | The only component that shows money |
| Identifier (own) | IMEI, phone and document numbers: always left to right, always Western digits, can be copied |
| List row and table row | The chosen one has the `selected` fill and a bar at its start |
| Dialog | Title is the question, buttons are the answers («إلغاء الفاتورة»، «رجوع»), never yes and no |
| Digit pad (own) | 1 2 3 on top, never mirrored |
| Short message | Says what has just been done and goes by itself. It replaces the one before it (`showMessage`), and never covers the main button |
| Sync line (own) | On every main screen: the last sync, or that there is no internet and work goes on (F-OFF-002) |

## States every screen has

| State | Shows |
|---|---|
| Empty | What will appear here, and the button that creates the first one |
| Loading | Grey bars in the shape of the content. Only when it takes longer than a third of a second |
| Error | A pale red band with a red icon: what was not done, why, what to do now. It never looks like the empty state |
| Offline | One line, not a dialog. Nothing is blocked, because everything works offline |
| No permission | What is not allowed, and who can allow it |

## Direction

- Layout uses "start" and "end". A distance written as "left" or "right" is a fault; the first draft of the samples had one.
- Mirrored: arrows that mean back and forward, progress, the menu's side.
- Not mirrored: digit pads, numbers, phone numbers, the check mark, the clock, logos.

## Samples

Drawn by Flutter with the real font on 2026-12-23, to choose the direction. They show the system, not the final screens, and the names and numbers in them are invented.

- `docs/design/samples/phone-invoice.png`
- `docs/design/samples/phone-sign-in.png`
- `docs/design/samples/desktop-repairs.png`
- `docs/design/samples/components.png`

## Changing it

A new colour, size or component is a change to this file and to `tokens.json` in the same commit, with the reason. A screen that needs something missing says so in its slice; it does not invent a value.
