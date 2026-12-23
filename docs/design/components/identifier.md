# Identifier

A number or a code that names something: a document, a device, a telephone, an address.

Code: `Identifier`, `ShownValue`, `copyIdentifier` in `apps/client/lib/src/design/values.dart`.

![On a phone](../../../apps/client/test/approved/components/identifier-touch.png)

![On Windows](../../../apps/client/test/approved/components/identifier-desk.png)

## When to use it

- For every IMEI, document number, telephone number, server address and code.
- `ShownValue` when a person carries it to another device: its name above it, a button that copies it beside it.

## When not to

- For amounts and counts. An identifier has no thousands separators and is never added up.
- `ShownValue` for something that can be changed. It has a pale edge and no more: a field has a strong one.

## Properties

`Identifier`

| Property | What it does |
|---|---|
| `value` | The number or the code |
| `style` | Another size: small in the second line of a row |

`ShownValue`

| Property | What it does |
|---|---|
| `label` | Its name, above it |
| `value` | The number or the code. It grows smaller when it does not fit, and is never cut |
| `style` | `amount` for what is typed on the other device, `strong` for the rest |

## States

| State | Looks and behaves |
|---|---|
| Usual | Left to right in an Arabic line, Western digits whatever the shop's digits are |
| Pressed for long | Copied, and a [short message](short-message.md) says so. Where copying matters, an [icon button](icon-button-and-menu.md) stands beside it |

## Words

- The word for it stands before or above it; the number alone says nothing.

## How it is checked

- Its images above, in both sizes, are compared on every run of `apps/client/test/component_sheet_test.dart`.
- `apps/client/test/writing_test.dart`.
