# 0012 Arabic strings in one checked file, one font, and one place that writes numbers

- Status: accepted
- Date: 2026-12-23
- Decides: D-08
- Accepted by: the owner, on 2026-12-23 (chose Western digits as the default after seeing the same invoice in both, and knowing the Unicode default for Syria)

## Context

The interface is Arabic first and right-to-left, in the trade's words (F-LIC-001). `docs/architecture/drivers.md` already asks that no string is written in code, that Latin and numeric values inside Arabic text are isolated, and that input accepts both digit sets. This record chooses the means, the font, and the default digits (Q-14).

Numbers are everywhere here: prices, IMEI, phone numbers, document numbers, dates. A number in the wrong order is a wrong number, and a column of amounts that does not line up hides a mistake.

What is known about digits in Syria: the Unicode project, whose data phones and computers use, gives [Arabic-Indic digits as the default for Syria](https://raw.githubusercontent.com/unicode-org/cldr/main/common/main/ar_SY.xml). Against that, IMEI, phone numbers, model names and supplier price lists are in Western digits. No receipt from a Syrian shop has been seen yet.

## Options considered

Strings:

- **A. Flutter's own tool** ([gen-l10n](https://docs.flutter.dev/ui/internationalization) with an ARB file). Part of the toolkit, no extra dependency. Handles the six Arabic plural forms.
- **B. [slang](https://pub.dev/packages/slang)**. More convenient, maintained by one developer, one more dependency.
- **C. Constants in Dart, written by hand.** Nothing to learn. Plural forms by hand, and nothing checks them.

Font:

- **D. IBM Plex Sans Arabic**, [under the Open Font License](https://github.com/IBM/plex). Arabic and Latin from one design; about 235 KB for each weight.
- **E. Tajawal.** Light, 60 KB for each weight, common on Arabic sites.
- **F. Noto Kufi Arabic, Vazirmatn.** Free too. The first has very tall lines (1.9 times the size), the second is drawn for Persian first.
- **G. The system's font.** Nothing to ship. Every phone maker has another one, so nothing could be checked against an image (0004).

Digits shown by default: **H. Western (0-9)** or **I. Arabic-Indic (٠-٩)**, in either case as a shop setting.

Everything ships inside the application, so Syria does not separate the options, and all were seen running here without a window.

### Trial in throwaway code

Flutter 3.41.2, drawn with the real fonts and looked at.

| Tried | Seen |
|---|---|
| Flutter's own Arabic, unchanged | **Two digit sets on one screen.** Its amounts are Western and its dates Arabic-Indic; its date picker shows «٥ يناير ٢٠٢٦» above a grid of Western digits |
| Month names in the same package | Egyptian ones (يناير). Syria says كانون الثاني, as the Unicode data for Syria confirms. The package has no data for Syria |
| Correcting both in one place at start-up | The same date picker then showed «الاثنين، 5 كانون الثاني» and one digit set. In its wide form the long name «كانون الأول» was cut off |
| `+963 944 123 456` inside an Arabic sentence, not isolated | The groups appear in reverse order: a different number |
| `-500`, `300$`, `10%` not isolated | The sign jumps to the other side of the number |
| The same values isolated | Correct, all twelve. The isolating characters draw nothing |
| Amounts under each other | Western digits in Plex are all equally wide and line up. Tajawal's are not, and it has no setting for it. Arabic-Indic digits line up in neither |
| Amounts with piastres in Arabic-Indic digits | The thousands mark and the decimal mark look almost the same at reading size, and zeros shrink to dots |
| Tajawal with an Arabic decimal mark | An empty box: the font does not contain it |
| Plural forms for 0, 1, 2, 3, 11 and 100 | All correct |
| A string file with a missing plural form, and one with a broken placeholder | Generation stopped with an error for both |
| Reading typed amounts: 800,000 random ones in both digit sets, with and without separators | None read wrongly. `1,5` and `1.500` were refused, not guessed |

## Decision

We will use A, D and H.

1. **One file holds every Arabic string**, keyed in English after the terms in `GLOSSARY.md`. Arabic is the source language, so a missing string is a build error. Android's permission texts and the Windows installer are the only strings outside it.
2. **The language is fixed to Arabic.** The application does not follow the language of the phone.
3. **IBM Plex Sans Arabic, bundled, in three weights** (400, 500, 600), about 700 KB in all. No font is ever fetched.
4. **Western digits by default**; Arabic-Indic digits are a shop setting that applies to screens and paper alike. IMEI, phone numbers, document numbers and model names stay Western in both cases, because they are copied, scanned and dialled.
5. **One small library writes every number, amount and date.** Screens never format one themselves. It:
   - isolates every value from the text around it;
   - writes an amount as `25,510 ل.س` and `300 $`, with the currency on the left of the number in both; the minus sign is on the left of the digits;
   - hides piastres when there are none; when one amount of an invoice or a column has them, all of them show two decimals;
   - writes dates as `23/12/2026`, and month names in the Syrian form where a name is needed;
   - corrects Flutter's own date and digit data once, at start-up.
6. **Columns of amounts line up on the last digit**: digits only, aligned to the right edge, with the currency in the column's title.
7. **One function reads typed numbers.** It takes both digit sets and the Persian one, and both decimal marks. A comma is accepted only as a thousands mark in the right place. Anything that can be read two ways is refused with a message, never guessed.
8. Layout uses "start" and "end", never "left" and "right". What must not be mirrored: digit pads, phone numbers, media and clock symbols, and the check mark.

## Consequences

- The Unicode default for Syria is the other digit set, so some shops may find Western digits unfamiliar. The setting is therefore offered when the shop is created and not hidden in a menu.
- With Arabic-Indic digits, columns of amounts line up less well, because the font has no equally wide form of them.
- Four sizes and weights of one font must carry the whole hierarchy.
- Correcting Flutter's date data touches the inside of one of its packages, and an update may undo it. The test below is there for that.
- The Syrian month names are longer than the ones Flutter's date picker was made for, so its heading needs a smaller size.
- Accepting only unambiguous amounts means that somebody who types `1.500` for fifteen hundred gets a message. That is cheaper than selling a phone for one and a half pounds.
- Searching names without regard to أ, إ, ا or ة, ه is not settled here. It belongs to the first slice that searches, and needs nothing in the stored data.
- WhatsApp messages carry the same isolating characters. How each version of WhatsApp draws them was not tried.
- Not tried: a real Arabic keyboard, thermal paper (D-09), Flutter 3.50.

## Confirmation

Built with the walking skeleton and in step 3 of M0:

- A check in `scripts/verify.mjs` fails when an Arabic letter appears in Dart code outside the string file and the tests, when a screen uses "left" or "right" for layout, and when code outside the one library formats a number or a date.
- An approved image (0004) shows the twelve mixed values of the trial and the date picker, in both digit settings.
- A test fails when the font lacks a character that the string file uses.
- The random test of typed amounts runs in layer 1, with the ambiguous cases that must be refused.
- The low-end phone gate of 0003 covers typing with a real Arabic keyboard.

## Revisit when

- Receipts collected from Syrian shops (Q-14), or the pilot shop, show that Arabic-Indic digits are what people expect. Only the default changes.
- A second language is wanted.
