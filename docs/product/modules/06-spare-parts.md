# 06 — Spare Parts

- Module code: `PRT`
- Arabic name: قطع الغيار
- Source: approved scope report, section 4.6 (`docs/research/product-scope-report.ar.md`)

## Purpose
This module covers the parts used in repair and refurbishment: which phone models each part fits, its quality grade, its supplier and its cost. Compatibility and quality grade come before quantity, because low-quality or misdescribed parts lead to complaints and returning devices. The module therefore prints the part's grade on the receipt and tracks defective parts returned to suppliers.

## What the evidence says
No source was found that describes part-compatibility data in the region's shops, so the specifications here are field knowledge. They are supported by the fact that Warshati Plus advertises a "parts compatibility" (توافقات القطع) feature.

What the sources do document is the result: complaints from customers who paid for a new battery and received a refurbished one (snippet only, [Trustpilot](https://uk.trustpilot.com/review/www.mobilephonerepairing.co.uk)), and a warning that cheap parts cause devices to come back (snippet only, [RepairDesk blog](https://blog.repairdesk.co/2025/06/02/the-hidden-risks-of-low-quality-parts-in-phone-repairs/)). For this reason the part's grade is printed on the receipt.

Tracking supplier returns with clear statuses is adopted from RepairShopr ([RepairShopr](https://repair.uservoice.com/knowledgebase/articles/1934851-inventory)).

## Features

| ID | Feature | Phase | Differentiator | Evidence | Note |
|---|---|---|---|---|---|
| F-PRT-001 | Part attributes: compatible models (one part can fit several models), quality grade (original (أصلي), original pulled (أصلي سحب), copy (كوبي)), supplier, cost | 1 | no | field | |
| F-PRT-002 | Search by phone model that shows all fitting parts with their grades, stock and price | 1 | no | field | |
| F-PRT-003 | The part's quality grade is printed on the receipt line | 1 | no | inferred | |
| F-PRT-004 | Issuing a part to refurbish a used device adds it to the cost of that device | 1 | no | sourced | |
| F-PRT-005 | Return of defective parts to the supplier with the reason and the status (requested, sent, replaced, refunded) | 2 | no | sourced | |
| F-PRT-006 | Device return rate per parts supplier and per technician | 2 | no | inferred | |
| F-PRT-007 | Purchase order suggestion from the shortage list and the most frequent repairs | 2 | no | sourced | |

## Domain details
Quality grades of a part (F-PRT-001):
- Original (أصلي)
- Original pulled (أصلي سحب)
- Copy (كوبي)

Supplier return statuses for defective parts (F-PRT-005):
- Requested (طُلب)
- Sent (أُرسل)
- Replaced (استُبدل)
- Refunded (رُدّ ثمنه)

## Constraints and open questions touched
- C-02: part cost is kept in USD and flows into ticket profit and used-device cost (F-PRT-001, F-PRT-004).
- C-03: the receipt line that carries the quality grade is a customer-facing document in SYP (F-PRT-003).
- Q-06: the real depth of Warshati Plus, whose advertised parts-compatibility feature is the only support for F-PRT-001 and F-PRT-002, is unverified.
