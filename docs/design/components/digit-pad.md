# Digit pad

Types a PIN with one thumb.

Code: `DigitPad` in `apps/client/lib/src/design/controls.dart`.

![On a phone](../../../apps/client/test/approved/components/digit-pad-touch.png)

![On Windows](../../../apps/client/test/approved/components/digit-pad-desk.png)

## When to use it

- Only for a PIN.

## When not to

- For amounts: the [text field](text-field.md) with the phone's own digits, which people know.

## Properties

| Property | What it does |
|---|---|
| `onDigit` | A digit was pressed |
| `onDelete` | Takes the last digit back |
| `enabled` | False while the PIN may not be tried |

## States

| State | Looks and behaves |
|---|---|
| Usual | 1 2 3 on top, 1 on the left. It is never mirrored, because a telephone is not |
| Accepts nothing now | `sunken` keys. The reason stands above the pad, with the time that is left |

## Words

- The digits are Western, as everywhere (0012).

## How it is checked

- Its images above, in both sizes, are compared on every run of `apps/client/test/component_sheet_test.dart`.
- `sign-in`, `sign-in-wrong`, `sign-in-wait`, `sign-in-stopped` among the images of the screens.
