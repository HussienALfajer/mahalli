# Amount

Shows money. Nothing else in the product does.

Code: `Amount` in `apps/client/lib/src/design/values.dart`.

![On a phone](../../../apps/client/test/approved/components/amount-touch.png)

![On Windows](../../../apps/client/test/approved/components/amount-desk.png)

## When to use it

- `Amount.total`: the one number a screen is about. Once on a screen, or not at all.
- `Amount`: an amount that stands alone in a panel.
- `Amount.inColumn`: in a list or a table, under a title that names the currency.

## When not to

- For a number that is not money.
- For a sum of two currencies. It does not exist: each currency has its own amount.

## Properties

| Property | What it does |
|---|---|
| `money` | The amount with its currency, in the money type of `packages/rules` |
| `decimals` | In a column only: whether all its amounts show two decimals, because one of them has piastres |

## States

| State | Looks and behaves |
|---|---|
| Whole | Without decimals: `25,510` |
| With piastres | Two decimals: `300.26` |
| Negative | The minus on the left of the digits. Not red: a number is not a status |
| In a column | Digits of equal width, the last ones in line |

## Words

- The currency is `ل.س` or `$`, smaller and muted, on the left of the number.
- Not priced yet: «لم يُسعَّر», never 0.

## How it is checked

- Its images above, in both sizes, are compared on every run of `apps/client/test/component_sheet_test.dart`.
- The writing of numbers in both digit sets: `apps/client/test/writing_test.dart`.
- That nothing else formats a number: `scripts/source-rules.mjs`.
