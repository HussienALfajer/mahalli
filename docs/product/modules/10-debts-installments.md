# 10 — Debts and Installments

- Module code: `DEB`
- Arabic name: الديون والتقسيط
- Source: approved scope report, section 4.10 (`docs/research/product-scope-report.ar.md`)

## Purpose
This module replaces the paper debt book: it keeps a customer account per customer and currency, records receipts, shows debt ages and supports reminders. Formal installment contracts, with a guarantor and a payment schedule, come in the second release. The report's order is the ledger first and the contract later.

## What the evidence says
Informal debt is the norm in similar markets and is tracked on paper or WhatsApp. The Qoyod guide lists "managing installments via WhatsApp instead of a receivables report" as a common mistake. It also defines the minimum installment record: customer identity, IMEI, payment schedule, signature, and an alert when 60 days pass without payment ([Qoyod](https://www.qoyod.com/templates/%d9%86%d9%85%d9%88%d8%b0%d8%ac-%d8%ad%d8%b3%d8%a7%d8%a8%d8%a7%d8%aa-%d9%85%d8%ad%d9%84-%d9%85%d9%88%d8%a8%d8%a7%d9%8a%d9%84%d8%a7%d8%aa/)).

The religious framing common in the region permits a guarantor, a pledge (رهن) and cheques, and forbids a late-payment penalty (snippet from a fatwa site, not from a legal text, [IslamQA](https://m.islamqa.info/api/posts/answer/download/494180?lang=ar)).

How common in-house installment sales are in Syrian shops, their margins and their default rates are undocumented. For that reason the installment contract was placed in the second release and the debt ledger in the first.

## Features

| ID | Feature | Phase | Differentiator | Evidence | Note |
|---|---|---|---|---|---|
| F-DEB-001 | A customer account (ذمة الزبون) ledger for each customer and each currency: credit and partial-payment sales, a receipt voucher (سند قبض) that settles the oldest debt or a chosen invoice, and an account statement that is printed or shared | 1 | no | sourced | |
| F-DEB-002 | Debt aging (up to 30 days, 31 to 60, 61 to 90, more than 90), a credit limit for each customer with a warning at sale, and a "promised to pay on" field (وعد بالدفع في) | 1 | no | inferred | |
| F-DEB-003 | The debt currency is an explicitly stated choice for each account; payment in another currency is converted at the day's rate and the rate is saved on the voucher; a report on the erosion in value of debts recorded in SYP | 1 | yes | inferred | «مصرَّح به» may mean "explicitly stated" or "authorised"; see Q-13 |
| F-DEB-004 | One-tap WhatsApp reminder with the customer's balance and due date, a list of today's reminders, and a log of what was sent | 1 | no | sourced | |
| F-DEB-005 | Installment contract (عقد تقسيط): the customer (ID, photo, address, work, phones), the guarantor (كفيل) with the same fields, the device and IMEI, the cash price, the installment price and the down payment, the number of installments with their amounts and dates, the guarantees taken, the signatures, and an Arabic contract template edited by the owner | 2 | no | sourced | |
| F-DEB-006 | Installment schedule: due, paid, late; two lists, "due this week" (مستحق هذا الأسبوع) and "late" (متأخر); and a receipt for each payment | 2 | no | sourced | |
| F-DEB-007 | No automatic late-payment penalty by default; rescheduling and notes instead, and the increase is shown as a single installment price | 2 | no | sourced | |
| F-DEB-008 | A blacklist and notes on defaulters, shared between branches | 2 | no | field | |
| F-DEB-009 | A customer portal where customers see their purchases, debts and installments | 3 | no | sourced | |

## Domain details
Minimum installment record according to the Qoyod guide:

- Customer identity
- IMEI
- Payment schedule
- Signature
- Alert when 60 days pass without payment

## Constraints and open questions touched
- C-02: payments in another currency are converted at the day's rate, which is stored on the voucher.
- C-03: statements and reminders seen by the customer are in SYP only by default.
- C-09: the WhatsApp reminder is a one-tap share from the shop's phone, not an API integration.
- Q-02: it is not known whether USD-recorded debts are tolerated, or which rate applies on conversion.
- Q-07: how common installment sales are, and their legal instruments, decides whether the contract moves to the first release.
