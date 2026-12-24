# Design system

How every screen of Mahalli looks and answers. Read it before building or reviewing a screen, then the page of each component the screen uses. The reasons are in decision 0014; the rules for Arabic, direction and digits are in decision 0012. Nothing here says what a screen contains: that is the slice spec.

1. [Who it is for](#1-who-it-is-for)
2. [How it is put together](#2-how-it-is-put-together)
3. [Six rules](#3-six-rules)
4. [Colour](#4-colour)
5. [Type](#5-type)
6. [Sizes, space and corners](#6-sizes-space-and-corners)
7. [Pointer, touch and keyboard](#7-pointer-touch-and-keyboard)
8. [Status](#8-status)
9. [Amounts and identifiers](#9-amounts-and-identifiers)
10. [Components](#10-components)
11. [States every screen has](#11-states-every-screen-has)
12. [Direction](#12-direction)
13. [Motion](#13-motion)
14. [Samples](#14-samples)
15. [Changing it](#15-changing-it)
16. [What is not here yet](#16-what-is-not-here-yet)

## 1. Who it is for

A seller at the counter with a customer waiting, a technician with one free hand, an owner who looks at numbers once a day. Cheap phones, old monitors, a bright shop. So: large targets, dark text, colour only where it says something, no decoration, and nothing that moves without a reason.

## 2. How it is put together

Four layers. Each reads only the one before it.

| Layer | Where | Holds |
|---|---|---|
| Values | `docs/design/tokens.json` | Every colour, size, space and corner, with its job |
| Theme | `apps/client/lib/src/design/look.dart` | Flutter's Material components in those values, and how they answer to a pointer and a keyboard |
| Components | `apps/client/lib/src/design/` | What a screen is made of, one page each in `docs/design/components/` |
| Screens | `apps/client/lib/src/screens/` | Components put together. No colour, size, text style or number format of their own |

`node scripts/tokens.mjs` writes the Dart values, the Android colour behind the first frame and the tables of this file. The tables between the marks are never edited by hand.

Material components come from the Flutter team's package `material_ui`; the library inside Flutter is deprecated and not used. A component is our own only where Material has none.

## 3. Six rules

1. **Colour is news.** Something waits, is late, is done, or will be deleted. A screen with nothing to report is black, white and grey.
2. **One black button.** It is the next step and stands once on a screen. On a phone it is at the bottom, within reach of the thumb; on Windows it closes the panel. A button that begins something new stands above the list.
3. **The number they came for is the largest thing on the screen**: what the customer pays, what the customer owes.
4. **Shape before colour.** An icon and a word tell a status, an edge tells a button, a bar tells the chosen row. A screen printed in black and white must still make sense.
5. **What is usual is quiet.** A device in stock carries no chip. A chip on every row is a chip on none.
6. **No dead end.** A button that cannot be pressed says what is missing. An error says what to do now. An empty screen says how to fill it.

## 4. Colour

<!-- tokens:colour -->
| Token | Value | For | Never for |
| --- | --- | --- | --- |
| `primary` | #171717 | The one main action of a screen, the bar beside what is chosen, the edge of the field being typed in | A status |
| `primaryHover` | #404040 | The main button under the pointer | Text |
| `primaryPressed` | #000000 | The main button while it is pressed | Text |
| `onPrimary` | #FFFFFF | Text and icons on the main button | |
| `selected` | #E6E6E6 | The chosen row, name or menu entry, always with a black bar or a black edge; a pressed button that has no fill of its own; an icon button under the pointer | Emphasis, or something that cannot be used |
| `surface` | #FFFFFF | Panels, rows, fields, dialogs | |
| `page` | #F4F4F4 | Behind the panels; a button without a fill under the pointer | |
| `sunken` | #EFEFEF | A button that cannot be pressed now | Anything that can be pressed |
| `line` | #D9D9D9 | Between rows, around panels, the grey bars of loading; an icon button while it is pressed | The edge of a button or a field |
| `lineStrong` | #7A7A7A | The edge of everything that can be tapped or typed in; under the head of a table | |
| `text` | #171717 | Text | |
| `textMuted` | #555555 | Text that helps: labels of columns, dates, the currency, the usual status | The number somebody came for |
| `ok` | #17693A | Finished, ready, paid | A button |
| `okSoft` | #DDF2E4 | Behind `ok` | |
| `warn` | #7F4B00 | Waiting for somebody or something; offline | An error |
| `warnSoft` | #FCEBCB | Behind `warn` | |
| `bad` | #B3231B | An error, late, missing; the button that cancels or deletes | Decoration |
| `badPressed` | #8F1A14 | The button that cancels, under the pointer and pressed | |
| `badSoft` | #FCE6E4 | Behind `bad` | |
| `onBad` | #FFFFFF | Text on a red button | |
<!-- /tokens:colour -->

- Black acts, grey places, colour tells.
- No meaning hangs on the difference between two greys: on an old monitor they are one. `selected` always comes with a black bar or a black edge.
- Red is filled only inside the question that asks for confirmation. On a screen, the button that cancels is red words.
- Pairs that are used together, and the contrast each needs, are listed in `docs/design/tokens.json` and checked.

## 5. Type

IBM Plex Sans Arabic, in three weights. Lines are 1.5 times the size, because Arabic has marks above and below.

<!-- tokens:type -->
| Token | Phone | Windows | Weight | For |
| --- | --- | --- | --- | --- |
| `total` | 36 | 44 | 600 | The one number a screen is about: what the customer pays |
| `amount` | 30 | 30 | 600 | An amount or a code that stands alone in a panel |
| `screenTitle` | 20 | 24 | 600 | The title of a screen |
| `sectionTitle` | 17 | 17 | 600 | The title of a panel or a dialog |
| `body` | 16 | 16 | 400 | Everything that is read |
| `strong` | 16 | 16 | 500 | The name in a row, the label of a field, amounts in a column |
| `button` | 16 | 16 | 600 | The words of a button |
| `small` | 14 | 14 | 400 | Help, dates, titles of columns, a status. Nothing is smaller |
<!-- /tokens:type -->

- A screen has one `total` at most. Many have none.
- Emphasis is weight, never colour and never italics; Arabic has no italics.
- Digits in a column have equal widths.

## 6. Sizes, space and corners

The same components in two sizes: `touch` for phones and `desk` for Windows. Windows screens use tables; phones use list rows. On both, the main action is visible without scrolling.

<!-- tokens:size -->
| Token | `touch` | `desk` | For |
| --- | --- | --- | --- |
| `control` | 52 | 40 | Buttons and fields |
| `finish` | 56 | 56 | The button that finishes the work of a screen |
| `smallestTarget` | 48 | 40 | The least height and width of anything that is tapped |
| `row` | 64 | 46 | The least height of a row |
| `head` | 38 | 38 | The titles of columns |
<!-- /tokens:size -->

<!-- tokens:space -->
| Token | For |
| --- | --- |
| `s4` | Between a label and its field, an icon and its word in a chip |
| `s8` | Between an icon and its word, a field and its help |
| `s12` | Between controls that belong together |
| `s16` | Between the parts of a form; the side edge of rows and bars |
| `s24` | Inside a panel on Windows; around the page |
| `s32` | Around a message that stands alone |
<!-- /tokens:space -->

<!-- tokens:radius -->
| Token | Value | For |
| --- | --- | --- |
| `chip` | 6 | A status |
| `control` | 8 | Buttons, fields, menus, short messages |
| `panel` | 10 | Panels and notice bands |
| `dialog` | 12 | A question that stands above the screen |
<!-- /tokens:radius -->

There are no shadows on the page: surfaces are told apart by a line. Only a menu and a dialog, which stand above the screen, have one.

## 7. Pointer, touch and keyboard

| State | Main button | Everything with an edge | Words only | Icon only |
|---|---|---|---|---|
| Under the pointer | `primaryHover` | `page` | `page` | `selected` |
| Pressed | `primaryPressed` | `selected` | `selected` | `line` |
| Keyboard stands on it | A black ring of 3, with a gap of 2 | The same ring | The same ring | The same ring |
| Cannot be pressed | `sunken`, words in `textMuted` | White, edge in `line`, words in `textMuted` | Words in `textMuted`, without the line below them | Icon in `line` |
| Busy | Keeps its colours and its width, shows progress, ignores a second press | The same | The same | |

- The two buttons that cancel answer in red; [Button](components/button.md) has every kind.
- The digit pad is `sunken` while it does not answer: twelve white keys would still look ready.
- An icon button has no edge and may stand on `page`, so it answers one shade darker than the others.
- The ring is red around a button that cancels.
- The ring shows while the keyboard is used, not after a tap.
- Everything that is tapped is at least `smallestTarget` high and wide.
- Shortcut keys on Windows are `F2`, `F3`, `F6`, `F9` and `Esc`. What each does, and back on Android, is in decision 0016, points 10 and 11. The key is written on the button it presses.

## 8. Status

A status is an icon and a word, and it says what it asks of the reader. [Status chip](components/status-chip.md) has the kinds and where each belongs.

| Asks | Looks | Example |
|---|---|---|
| Nothing: usual, or not begun | Muted icon and word, no box | «مستلَم» |
| Nothing: somebody works on it | White box with a black edge | «قيد الإصلاح» |
| Something: it waits | Amber | «بانتظار قطعة» |
| Nothing: finished | Green | «جاهز للتسليم» |
| Something, now: late, missing, cancelled | Red | «متأخر» |

## 9. Amounts and identifiers

- Money is shown by [Amount](components/amount.md) and by nothing else.
- Alone: `25,510 ل.س`, the currency smaller and muted, on the left of the number.
- In a column: digits only, aligned on the last digit, the currency in the column's title.
- Piastres are hidden when there are none. When one amount of an invoice or a column has them, all of them show two decimals.
- "Not priced yet" is written in words («لم يُسعَّر»), never as 0.
- An IMEI, a phone number, a document number and an address are shown by [Identifier](components/identifier.md): left to right, Western digits.

## 10. Components

Every component has a page: what it is for, when to use it and when not, its properties, its states, its words, and how it is checked. The picture on each page is the approved image the tests compare with, drawn by the application itself.

| Component | For |
|---|---|
| [Button](components/button.md) | Doing something |
| [Icon button](components/icon-button.md) | A small thing beside the work |
| [Choice tile](components/choice-tile.md) | Choosing one of a few large things |
| [Text field](components/text-field.md) | Typing |
| [Digit pad](components/digit-pad.md) | Typing a PIN |
| [Amount](components/amount.md) | Money |
| [Identifier](components/identifier.md) | A number or a code that names something |
| [Status chip](components/status-chip.md) | Where something stands |
| [List row](components/list-row.md) | One of many: list and table |
| [Row that opens something](components/link-row.md) | A line of the home, a person, a setting |
| [Row with a switch](components/switch-row.md) | On or off |
| [Side menu](components/side-menu.md) | The places, on Windows |
| [Bar](components/place-bar.md) | The places, on a phone |
| [Page and panel](components/page-and-panel.md) | The frame of a screen |
| [Notice band](components/notice-band.md) | What went wrong, or needs attention |
| [Empty, waiting, loading](components/empty-waiting-loading.md) | Nothing to show yet |
| [Dialog](components/dialog.md) | A question before something that cannot be undone |
| [Short message](components/short-message.md) | What has just been done |
| [Sync line](components/sync-line.md) | Whether the other work devices have seen the work |

Search with a barcode button is drawn in the samples and is built with the first screen that searches. Its button carries its word, because scanning is the fastest way to sell.

## 11. States every screen has

| State | Shows |
|---|---|
| Empty | What will appear here, and the button that creates the first one |
| Loading | Grey bars in the shape of the content. Only when it takes longer than a third of a second |
| Error | A pale red band with a red icon: what was not done, why, what to do now. It never looks like the empty state |
| Offline | One line, not a dialog. Nothing is blocked, because everything works offline |
| No permission | What is not allowed, and who can allow it |

## 12. Direction

- Layout uses "start" and "end". A distance written as "left" or "right" is a fault, and the repository check finds it.
- Mirrored: arrows that mean back and forward, progress, the menu's side.
- Not mirrored: digit pads, numbers, phone numbers, the check mark, the clock, logos.

## 13. Motion

Only what Material brings to say where something came from: a page, a menu, a dialog. Colours of a button change within a fifth of a second. The keyboard ring is there at once. Nothing moves to please.

## 14. Samples

Drawn on 2026-12-23 to choose the look. They show the system on screens a shop will need, not those screens as decided: the names and numbers are invented, and the menu, tabs and shortcut keys in them settle nothing.

- `docs/design/samples/phone-screens.png`
- `docs/design/samples/windows-invoice.png`
- `docs/design/samples/windows-stock.png`
- `docs/design/samples/windows-repairs.png`
- `docs/design/samples/windows-ticket.png`
- `docs/design/samples/components.png`
- `docs/design/samples/black-white-or-ink.png`: the same invoice in the two colours the owner chose between
- `docs/design/samples/0013-ink/`: the samples of the look before this one

Drawn on 2026-12-24 to choose the navigation. The places, their order, the home of each role and the keys are as decided (0016); what stands inside each place is settled by its slice.

- `docs/design/samples/navigation-phone.png`: the home of technician, seller, owner and accountant; «المزيد» of the owner and the seller; an invoice; the home with an unfinished invoice
- `docs/design/samples/navigation-windows.png`: the owner's home, repairs, an invoice, and a shop without repair and top-up
- `docs/design/samples/navigation-not-chosen.png`: the two alternatives that were not chosen

## 15. Changing it

1. A new colour, size or component is a change to the values or the design folder, never a value inside a screen. The reason stands in the same commit.
2. Change `docs/design/tokens.json`, then run `node scripts/tokens.mjs`.
3. A component changes together with its page and its specimen in `apps/client/test/component_sheet_test.dart`.
4. Run `flutter test --update-goldens` in `apps/client`, open every changed image and judge it.
5. `node scripts/verify.mjs` fails when a component has no page, when a property is missing from its page, when a page has no picture, when a value has no job, or when two colours used together are hard to read.

## 16. What is not here yet

- The menu, the bar and the home of decision 0016 are drawn, not built. They get their component pages in M1.
- Charts; printed paper (D-09); the logo and the icon (after Q-11).
- A dark theme: not planned, and nobody asked for one.
- Tried by nobody yet: a cheap phone, an old monitor, sunlight, a colour-blind reader, a seller at work.
