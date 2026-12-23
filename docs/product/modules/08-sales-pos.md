# 08 — Sales and Point of Sale

- Module code: `POS`
- Arabic name: المبيعات ونقطة البيع
- Source: approved scope report, section 4.8 (`docs/research/product-scope-report.ar.md`)

## Purpose
This module sells everything the customer buys on one invoice: devices, accessories, repair delivery and top-up. It produces the SYP invoice, handles payment methods, returns and exchanges, and applies the controls on discounts, refunds and deletions that limit cash fraud.

## What the evidence says
Cash-side fraud follows two documented routes:

- Refunds: the employee records a refund and keeps the cash. This is easiest on services that carry no stock.
- Discounts: given to the employee's acquaintances, or to close a sale that earns the employee a commission.

The controls are manager approval above a set percentage and for refunds without an original invoice, plus discount and refund reports per employee ([iQmetrix](https://www.iqmetrix.com/industry-intelligence/fraud-theft-in-wireless-retail-part-1)).

No source was found for the daily selling practices of Arab shops: price tiers, bargaining, return policies, and the content of the warranty card.

## Features

| ID | Feature | Phase | Differentiator | Evidence | Note |
|---|---|---|---|---|---|
| F-POS-001 | Quick sale by barcode, by phone camera or by search | 1 | no | sourced | |
| F-POS-002 | One invoice that combines a device, an accessory, a repair delivery and a top-up for the same customer | 1 | yes | field | |
| F-POS-003 | Cash, credit (آجل) or partial-payment sale, and payment by several methods on the same invoice | 1 | no | sourced | |
| F-POS-004 | Payment methods defined by the shop (cash, e-wallets, transfer (تحويل), remittance (حوالة), on account (على الحساب)) with a reference number and an optional image of the payment notification | 1 | no | inferred | |
| F-POS-005 | A maximum discount for each role, and a price floor at cost or at a minimum set for the item; selling below the floor requires the owner's code | 1 | yes | sourced | |
| F-POS-006 | The seller sees the listed price and the minimum while typing the agreed price; seeing the cost is a permission | 1 | no | field | |
| F-POS-007 | Return and exchange with a mandatory reason and the original invoice (otherwise with the owner's approval); the device returns to stock by scanning its IMEI; the policy text and time limit are set by the owner | 1 | no | inferred | |
| F-POS-008 | No silent deletion: cancelling an invoice is a reversal entry (قيد عكسي) that appears in a daily "deleted, modified, refunded" report (محذوف، معدَّل، مسترجَع) | 1 | yes | inferred | |
| F-POS-009 | Sequential numbering without gaps | 1 | no | inferred | |
| F-POS-010 | SYP invoice: shop name and address, date, items, quantities, prices and total, IMEI for devices, amount paid and amount remaining, warranty text | 1 | no | sourced | |
| F-POS-011 | Thermal printing at 58 and 80 mm, and A4 and A5; sharing the invoice as an image or PDF via WhatsApp for shops without a printer | 1 | no | sourced | |
| F-POS-012 | Printing shelf price labels in SYP | 1 | no | inferred | |
| F-POS-013 | Holding an invoice and resuming it, and switching user by PIN | 2 | no | sourced | |
| F-POS-014 | Coupons, prize draws and a customer display | 3 | no | sourced | |

## Domain details
None beyond the feature table.

## Constraints and open questions touched
- C-01: invoice amounts are in the new pound, with two decimals and cash rounding.
- C-02: the exchange rate is frozen on each invoice line.
- C-03: invoices, shelf labels and the customer display show SYP only by default.
- C-04: payment methods are shop-defined data, with a manual reference and an optional notification image.
- C-07: invoice content, gapless numbering and reversal instead of deletion.
- C-08: the invoice in progress must survive a power cut, and selling must work offline.
- Q-02: the text and limits of the SYP-only circular are not confirmed.
- Q-09: whether sales tax and e-invoicing are in force affects the invoice.
- Q-10: the printers and scanners common in shops are not known.
