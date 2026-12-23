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
