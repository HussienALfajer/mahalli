# Amount

Shows money. Nothing else in the product does.

Code: `Amount`, `oldPounds` in `apps/client/lib/src/design/values.dart`.

![On a phone](../../../apps/client/test/approved/components/amount-touch.png)

![On Windows](../../../apps/client/test/approved/components/amount-desk.png)

## When to use it

- `Amount.total`: the one number a screen is about. Once on a screen, or not at all.
- `Amount`: an amount that stands alone in a panel.
- `Amount.inColumn`: in a list or a table, under a title that names the currency.
- `oldPounds`: the same amount in old pounds as a sentence, where a person types it or reads it large (S-002, BR-20).

## When not to

- For a number that is not money.
- For a sum of two currencies. It does not exist: each currency has its own amount.

## Properties

| Property | What it does |
|---|---|
| `money` | The amount with its currency, in the money type of `packages/rules` |
| `decimals` | Whether two decimals are shown. In a column: true for all its amounts when one of them has piastres. A rate always shows them. Left out: only when there are piastres |
| `inOldPounds` | The same amount in old pounds below it, when the shop wants that. An amount in USD has none, and an amount in a column neither |

## States

| State | Looks and behaves |
|---|---|
| Whole | Without decimals: `25,510` |
| With piastres | Two decimals: `300.26` |
| Negative | The minus on the left of the digits. Not red: a number is not a status |
| In a column | Digits of equal width, the last ones in line |
| With old pounds | A second line, muted: «15,750 بالليرة القديمة» |

## Words

- The currency is `ل.س` or `$`, smaller and muted, on the left of the number.
- Old pounds are never a second price: the word «القديمة» stands beside the number each time. They are on the screen only, never in print.
- Not priced yet: «لم يُسعَّر», never 0.

## How it is checked

- Its images above, in both sizes, are compared on every run of `apps/client/test/component_sheet_test.dart`.
- The writing of numbers in both digit sets: `apps/client/test/writing_test.dart`.
- That nothing else formats a number: `scripts/source-rules.mjs`.
