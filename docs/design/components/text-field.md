# Text field

Something is typed.

Code: `AppField` in `apps/client/lib/src/design/controls.dart`; the edges are in the theme, `apps/client/lib/src/design/look.dart`.

![On a phone](../../../apps/client/test/approved/components/text-field-touch.png)

![On Windows](../../../apps/client/test/approved/components/text-field-desk.png)

## When to use it

- For words, amounts, addresses and codes.

## When not to

- For a date or a time: a button that opens the picker.
- For one of a few known values: let the person choose.
- For the PIN at sign-in: the [digit pad](digit-pad.md).

## Properties

| Property | What it does |
|---|---|
| `label` | Above the field, always. Never inside, where it disappears with the first letter |
| `controller` | Holds what is typed |
| `help` | One line below, with an example: «مثل: 25510» |
| `reading` | What the application makes of what is typed, above the help and changing with it: «15,750 بالليرة القديمة», «يُحفظ 25,500.50 ل.س» |
| `error` | Takes the place of the help, and turns the edge red |
| `onChanged`, `onSubmitted` | While typing; and with Enter |
| `focusNode`, `autofocus` | The first field of a form has the focus when the form opens |
| `keyboard` | Digits for amounts, on phones |
| `formatters` | What may be typed at all |
| `isIdentifier` | Left to right, without corrections: an address, a code |
| `isSecret` | Dots instead of letters |
| `action` | The key at the corner of the phone's keyboard: next, or done in the last field |

## States

| State | Looks and behaves |
|---|---|
| Usual | White with a `lineStrong` edge |
| Being typed in | A black edge of 2 |
| Error | A red edge of 2, an icon and a sentence below. It appears after the first try to save, not while typing |

## Words

- An amount names its currency in the label: «المبلغ (ل.س)».
- A reading appears when what is typed can be read, and is gone when it cannot: it never repeats the error.
- An error says what to do: «اكتب أرقامًا فقط، مثل: 1500», not «قيمة غير صالحة».
- The example in a message about amounts has no thousands mark: 1.500 and 1,500 are read in two ways, 1500 in one.

## How it is checked

- Its images above, in both sizes, are compared on every run of `apps/client/test/component_sheet_test.dart`.
- That what was typed last is what is saved: `apps/client/test/behaviour_test.dart`.
