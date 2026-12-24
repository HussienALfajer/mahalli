# 11 — Cash Boxes and Currencies

- Module code: `CSH`
- Arabic name: الصناديق والعملات
- Source: approved scope report, section 4.11 (`docs/research/product-scope-report.ar.md`)

## Purpose
This module keeps cost in USD and the customer-facing side in SYP. It manages the owner-set exchange rate, the cash boxes and the safe, the daily close and shift handover, expenses and owner withdrawals, and profit in both currencies. The report describes it as the area that no global system covers and that Warshati Plus does not document.

## What the evidence says
- The accounting reference for the daily close is clear: opening balance plus cash sales and collections minus expenses equals expected cash. It is compared with the counted cash, and the difference is investigated before the next day ([Qoyod](https://www.qoyod.com/templates/%d9%86%d9%85%d9%88%d8%b0%d8%ac-%d8%ad%d8%b3%d8%a7%d8%a8%d8%a7%d8%aa-%d9%85%d8%ad%d9%84-%d9%85%d9%88%d8%a8%d8%a7%d9%8a%d9%84%d8%a7%d8%aa/)).
- Lebanon's precedent of March 2023 is useful as a format: the day's exchange rate appears at the entrance, at the tills and on receipts, and the invoice states the date, the time and the rate used (snippet, [L'Orient Today](https://today.lorientlejour.com/article/1329814/lebanons-supermarkets-to-price-their-items-in-dollars-starting-wednesday.html)).
- In northern Syria, sellers carry three currencies (Turkish lira, Syrian pound and US dollar) and complain of a shortage of small denominations ([Al Jazeera](https://www.aljazeera.net/news/2026/12/18/%D8%AA%D9%88%D8%AC%D9%87-%D8%AD%D9%83%D9%88%D9%85%D9%8A-%D9%84%D8%AD%D8%B5%D8%B1-%D8%A7%D9%84%D8%AA%D8%AF%D8%A7%D9%88%D9%84-%D8%A8%D8%A7%D9%84%D9%84%D9%8A%D8%B1%D8%A9)).
- E-wallet money is not the same as cash: in August 2026 users reported that actual withdrawal commissions were several times the official ones (snippet only, [Al-Modon](https://www.almodon.com/economy/2026/08/20/%D8%B4%D8%A7%D9%85-%D9%83%D8%A7%D8%B4-%D8%B1%D9%88%D8%A7%D8%AA%D8%A8-%D8%A7%D9%84%D8%B3%D9%88%D8%B1%D9%8A%D9%8A%D9%86-%D9%85%D9%88%D8%AC%D9%88%D8%AF%D8%A9-%D9%84%D9%83%D9%86-%D9%84%D8%A7-%D8%B3%D8%AD%D9%88%D8%A8%D8%A7%D8%AA-%D8%A3%D9%8A%D9%86-%D8%A7%D9%84%D8%B3%D9%8A%D9%88%D9%84%D8%A9)).

The currency decision is the most legally sensitive one and the most recent. The dated facts behind it are in `docs/product/constraints.md` (C-01, C-02, C-03, C-04):

- Economists quoted by Al Jazeera on 18 December 2026 say traders still base their prices on the dollar. The price lists of large distributors, which the market follows, move with the exchange rate because devices are imported in dollars ([Emmatel price list](https://brandiphone.com/%D9%86%D8%B4%D8%B1%D8%A9-%D8%A3%D8%B3%D8%B9%D8%A7%D8%B1-%D8%A7%D9%84%D8%AC%D9%88%D8%A7%D9%84%D8%A7%D8%AA-%D9%81%D9%8A-%D8%B3%D9%88%D8%B1%D9%8A%D8%A7/)). The need for an internal USD basis is therefore real, while the SYP interface is a legal obligation.
- The text of the 16 December circular was not read directly. It is not known whether it tolerates internal books in USD or debts recorded in USD, nor which rate (official or market) must be used for conversion.
- The system therefore ships compliant by default: it sells, displays and invoices in SYP only. Other-currency settings stay in the owner's hands and are the owner's responsibility after legal advice; they are not a pre-enabled feature.

## Features

| ID | Feature | Phase | Differentiator | Evidence | Note |
|---|---|---|---|---|---|
| F-CSH-001 | Cost and base price in USD, display and sale in SYP, and the exchange rate frozen on each invoice line | 1 | yes | inferred | |
| F-CSH-002 | An exchange-rate table set by the owner under a permission, timestamped with a full history, with two rate types (official and market) | 1 | yes | inferred | |
| F-CSH-003 | A display-currency policy for each branch, with "SYP only" mode (ليرة فقط) as the default for everything the customer sees | 1 | yes | inferred | |
| F-CSH-004 | The new Syrian pound with two decimals and a cash rounding rule, a migration tool from the old pound (division by 100), and a "show the equivalent in old pounds" switch (أظهر المعادل بالقديمة) | 1 | no | sourced | |
| F-CSH-005 | A separate cash box (صندوق) for each currency the shop holds and for each e-wallet, a safe (خزنة), and transfers between cash boxes | 1 | no | sourced | |
| F-CSH-006 | Daily close (إقفال يومي) and shift handover for each currency: opening balance + sales and collections − cash purchases, expenses, withdrawals, supplier payments and the amount transferred to the safe = expected; the cashier enters the counted amount without seeing the expected amount; the difference is recorded with a reason and the cashier's name; and the next shift confirms what it received | 1 | yes | sourced | |
| F-CSH-007 | Expenses by category from the cash box; a separate "owner withdrawals" type (مسحوبات المالك) so that they do not appear as a shortage or a loss; and withdrawal of goods with a reason | 1 | no | sourced | |
| F-CSH-008 | Printed receipt vouchers (سند قبض) and payment vouchers (سند صرف) | 1 | no | sourced | |
| F-CSH-009 | Profit in USD and SYP together, and a separate line for exchange-rate gain or loss on stock and debts | 1 | yes | inferred | |
| F-CSH-010 | The e-wallet as a cash box with a withdrawal commission that is recorded as an expense | 2 | no | inferred | The separate cash box per e-wallet is F-CSH-005 (phase 1) |
| F-CSH-011 | A close sheet that can be printed and shared | 2 | no | inferred | |

## Domain details
### Rates and the two currencies (F-CSH-001 to F-CSH-004)

Settled with S-002 and approved by the owner on 2026-12-24. The full rules, BR-1 to BR-22 with worked numbers, are in `docs/specs/S-002-exchange-rate.md`; the code is in `packages/rules` and `CurrencyBook` in `packages/data`.

- **A rate** says how many new pounds equal 1 USD: of one kind, market or official, above 0, at most 1,000,000, with at most two decimals. It counts from the moment it is saved, for its own kind only. It is never dated back, changed or deleted; the right rate, recorded after it, corrects it.
- **«السعر لم يتغيّر»** records the rate in use again with the same value. It is offered while none was recorded today, in the shop's time zone.
- **Asked before saving:** the first rate of a kind, and one that differs from the latest of its kind by more than 10%. If a hundredth of it is within 10%, the question says that it may be in old pounds.
- **Who:** recording needs «تغيير سعر الصرف». Reading needs that or «رؤية الكلفة والربح». The settings below are the owner's alone.
- **The rate in use** is the kind that prices goods: the market rate at first, one for the shop. A kind without any rate cannot be chosen.
- **A price in pounds** is the USD base price of one piece × the rate in use, rounded once to the piastre, half away from zero, and only then multiplied by the quantity. It carries the USD price, the rate and its kind, and never changes afterwards. Without a rate it is «لم يُسعَّر», never 0.
- **Cash rounding** touches only what is settled in cash and gives two values, the rounded amount and the difference. To the nearest, up, down or off; steps of 10, 25, 50 or 100; to the nearest 10 at first. The direction and step a shop chose are stored; the four that are offered are one list, `CashRounding.steps`. USD is not rounded. An amount and its reversal round alike.
- **What a customer sees** is a setting of the branch: «ليرة فقط» at first, or pounds with the USD equivalent in brackets, after a warning. An amount without exactly one kept rate is written in pounds only. `ValueWriter.forCustomer` is the one function that writes such a price.
- **Old pounds:** an amount from an old ledger is typed whole, divided by 100 and saved in new pounds. Only fields for old balances offer it, never one of a sale. «أظهر المعادل بالليرة القديمة» is off at first, and shows the equivalent below an amount that stands alone on a screen; never in a column, never in print.

What later slices still owe:

- The first invoice, M3: the rate and its kind stored on each invoice line, and copied by a reversal. F-CSH-001 is `implemented` until then.
- M3: the rounding difference as a line of its own on an invoice settled in cash; a sale that rounds to 0 is pointed out.
- The spec of the sale, M3: what happens to a line of an unfinished invoice when the rate changes.
- M2 for labels, then each slice that prints or sends: labels, receipts, lists and messages written with `forCustomer`.
- The first screen that shows a cost, M2: hiding USD completely inside the shop (C-03, second point).
- M3 and M7: «المبلغ بالليرة القديمة» in the fields of opening balances. Until then it stands in the form of a trial entry only.

### The daily close

Daily close equation, calculated separately for each currency (F-CSH-006):

- Start with: opening balance
- Add: sales and collections
- Subtract: cash purchases
- Subtract: expenses
- Subtract: withdrawals
- Subtract: supplier payments
- Subtract: amount transferred to the safe
- Result: expected amount

Daily close procedure:

- The cashier enters the counted amount without seeing the expected amount.
- The difference is recorded with a reason and the cashier's name.
- The next shift confirms what it received.
- The accounting reference calls for the difference to be investigated before the next day.

The accounting reference states a shorter form: opening balance + cash sales and collections − expenses = expected cash. The feature row is the fuller form.

## Constraints and open questions touched
- C-01: new pound with two decimals, cash rounding and the one-time division by 100.
- C-02: USD cost and base price, owner-set dated rates, and a rate frozen per invoice line.
- C-03: everything the customer sees is in SYP only by default; the policy is a setting per branch.
- C-04: each e-wallet has its own cash box and is recorded manually.
- Q-02: the text of the circular, its tolerance of USD books and debts, and the conversion rate to use are unconfirmed.
