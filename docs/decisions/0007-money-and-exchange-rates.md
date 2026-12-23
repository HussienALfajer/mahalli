# 0007 Whole numbers for money, six decimals for rates and unit costs

- Status: accepted
- Date: 2026-12-23
- Decides: D-05
- Accepted by: the owner, on 2026-12-23 (chose rounding cash to the nearest 10 pounds, and asked the session to adopt what fits mobile phone shops best)

## Context

Correct money is the first quality attribute in `docs/architecture/drivers.md`. SYP amounts have two decimals and a configurable cash rounding rule (C-01, F-CSH-004). Cost and base price are in USD, customers see SYP, and the rate is frozen on each invoice line (C-02, F-CSH-001). A purchase fixes the unit cost in its original currency (F-PUR-002).

A phone shop sells a phone for hundreds of dollars and a screen protector for a few cents of cost, on the same invoice. The rate has been above 157 pounds per dollar (C-02). The new notes are [10, 25, 50, 100, 200 and 500 pounds, with no coins listed](https://en.wikipedia.org/wiki/Syrian_pound). The ISO currency list of 17 September 2026 [still shows SYP with two decimals](https://www.six-group.com/dam/download/financial-information/data-center/iso-currrency/lists/list-one.xml), so the old and the new pound share one code.

## Options considered

- **A. Whole numbers in the smallest unit** (piastres, cents), in a small type of our own. Exact, fast, and the database adds them exactly. One precision for everything would be too coarse for unit costs and rates.
- **B. A package** ([decimal](https://pub.dev/packages/decimal), [money2](https://pub.dev/packages/money2)). Exact at any precision, and maintained by others. SQLite has no decimal type, so values must still be stored as whole numbers: kept as text, the trial database added them up as floating point, which the invariants forbid. What is left for the package to do is small, and it would sit in the most sensitive code of the product.
- **C. Whole numbers at two precisions:** the smallest unit for amounts, six decimals for unit costs and rates. As exact as A, without its weakness; costs a second type and a rule for which is used where.

All are plain Dart, equally available from Syria and equally testable here.

### Trial in throwaway code

| Tried | Seen |
|---|---|
| 1,000 pieces bought for 5.00 USD, unit cost kept in cents | The stock is valued at 10.00 USD. With six decimals: 5.00 |
| 12 pieces bought for 10.00 USD | 9.96 in cents, 10.00 with six decimals |
| Every amount from 0.01 to 1,000 SYP turned into USD cents and back at 157.5 | 99% came back different |
| 200,000 random amounts split into up to 36 parts | Every split added up to the whole |
| An amount and its reversal, rounded half away from zero | Always exact opposites |
| A very large amount multiplied by a rate in ordinary 64-bit numbers | A wrong result with no error; at a rate of 157.5 it starts at 585 million USD |
| The same overflow inside a database query | The result silently became a floating-point number |

## Decision

We will use option C: it is exact everywhere the trial looked, and the database can add the values up without leaving whole numbers.

1. **Money** is a whole number of the currency's smallest unit together with its currency. The number of decimals comes from the currency table.
2. **Unit costs, USD base prices and exchange rates** are whole numbers of millionths (six decimals).
3. **A rate says how many units of a currency equal 1 USD**, for example 157.5 SYP. Every currency is quoted against USD, so two rates can never contradict a third.
4. **Conversion is one function**, with exact intermediate numbers of any size. It never happens inside a database query, and it returns the amount together with the rate and its type.
5. **The original amount is always stored.** Nothing is converted back to recover it.
6. **Rounding is half away from zero**, at these points only:

| Point | Rule |
|---|---|
| Unit price in SYP | Converted and rounded once, before multiplying. The customer can check quantity × price = line total with a calculator |
| Cost of a line | Unit cost × quantity, rounded once to cents |
| Percentage (discount, tax, commission) | Rounded once on the amount it applies to |
| Splitting (a discount over lines, an amount over payments) | Shares differ by at most one smallest unit when equal, and always add up to the whole |
| Cash payment | See below |

7. **Cash rounding.** The default is the nearest 10 SYP, with 5 rounding up. The step and the direction (nearest, up, down, off) are settings for each currency. It applies only to the part settled in cash; e-wallet and credit amounts stay exact. The difference is its own entry and its own line on the invoice, as [the Peppol invoice format used in Europe also does](https://docs.peppol.eu/poacc/billing/3.0/syntax/ubl-invoice/cac-LegalMonetaryTotal/cbc-PayableRoundingAmount/), so the invoice total, the cash box and the profit all agree. Other currencies start with no rounding.
8. **A reversal copies the stored amounts with the opposite sign.** It never calculates them again.

## Consequences

- Two precisions exist. A developer must choose the right one; the types make mixing them a build error.
- Rounding the unit price first means a line can differ by a few piastres from converting the line's USD total. In the trial, 7 pieces at 0.35 USD gave 385.98 instead of 385.95 SYP. An invoice the customer can check is worth more.
- With the default, a cash sale under 5 pounds rounds to zero. The sale screen must not let that pass unnoticed.
- A converted price such as 1,574.37 looks odd on a label. The approved scope has no rule for rounding shelf prices to a neat figure; this is left to the owner when F-NEW-007 is specified.
- Old and new pounds share one currency code. Every import of old balances must ask which pound it holds, and only the migration tool of F-CSH-004 divides by 100.
- Whole numbers above about 9,000 trillion lose exactness in JavaScript. D-03 and D-04 must choose a transfer format that keeps them exact.

## Confirmation

Built with the first product code, in steps 2 and 3 of M0:

- Property tests: splits add up to the whole, a reversal cancels its original, and conversion agrees with an independent exact calculation, including very large amounts.
- A check in `scripts/verify.mjs` fails when a floating-point type appears in the business-rule package.
- A test fails when two currencies are added.
- The strict tables of 0006 refuse a fraction in a money column.
- A test follows a rounded cash sale through the invoice, the cash box and the profit report, and proves they agree.

## Revisit when

- Coins, or a note smaller than 10 pounds, enter circulation. Only the default step changes.
- The text of the 16 December circular (Q-02) or a tax rule (Q-09) sets its own rounding.
- A shop trades in a currency or a unit cost that needs more than six decimals.
