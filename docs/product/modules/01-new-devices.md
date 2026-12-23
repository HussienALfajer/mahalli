# 01 — New Devices

- Module code: `NEW`
- Arabic name: الأجهزة الجديدة
- Source: approved scope report, section 4.1 (`docs/research/product-scope-report.ar.md`)

## Purpose
This module tracks every new phone as an independent asset, one device unit per physical device, identified by its 15-digit IMEI. It exists because per-unit tracking settles warranty disputes and stolen-device questions, gives the profit of each device, and exposes theft. Margins on new devices are thin, so a single lost phone is expensive.

## What the evidence says
Tracking each device as an independent asset by its 15-digit number is the most frequently repeated control in the sources: it settles warranty disputes and stolen-device questions, allows profit per device to be calculated, and exposes theft. Neglecting it is listed among the common mistakes of mobile shops ([Qoyod, mobile shop accounts template](https://www.qoyod.com/templates/%d9%86%d9%85%d9%88%d8%b0%d8%ac-%d8%ad%d8%b3%d8%a7%d8%a8%d8%a7%d8%aa-%d9%85%d8%ad%d9%84-%d9%85%d9%88%d8%a8%d8%a7%d9%8a%d9%84%d8%a7%d8%aa/)).

Manual entry in a notebook or spreadsheet is prone to error and manipulation ([CellSmart](https://cellsmartpos.com/blog/cell-phone-serialized-inventory)).

The margin on new devices is narrow: 8 to 14% in illustrative Saudi figures from the same Qoyod reference. According to data from a US vendor, the theft of one phone needs at least five sales to make up for it ([iQmetrix](https://www.iqmetrix.com/blog/tackling-fraud-and-theft-in-wireless-retail-nine-key-risks-and-solutions)).

## Features

| ID | Feature | Phase | Differentiator | Evidence | Note |
|---|---|---|---|---|---|
| F-NEW-001 | A record for each device unit: IMEI 1, IMEI 2 and serial number, color, storage capacity, cost, supplier, stock entry date, and status (in stock, sold, on a repair ticket, at an external workshop, returned to supplier, consignment, missing) | 1 | yes | inferred | |
| F-NEW-002 | Capture the IMEI with the phone camera or a USB scanner, validating the 15 digits and the check digit (Luhn) | 1 | yes | inferred | |
| F-NEW-003 | Prevent the sale of a serialized item unless the specific device unit is selected | 1 | no | sourced | |
| F-NEW-004 | Duplicate guard: warn or refuse if the IMEI is already in stock, or was sold and has not been bought back, or is on an open repair ticket | 1 | yes | inferred | |
| F-NEW-005 | Device life history from a single scan: purchase, sale, warranty, repairs, return, resale | 1 | yes | sourced | |
| F-NEW-006 | Device warranty for the sold device: a period per item, warranty type (agent (وكيل) or shop (محل)), a printed warranty card, and lookup by IMEI or by the customer's phone number | 1 | no | field | Sourced for the warranty period; field for the card content. |
| F-NEW-007 | Bulk repricing by a percentage or by a new exchange rate, with items that can be marked "fixed local price" (سعر محلي ثابت) | 1 | no | inferred | |
| F-NEW-008 | Device registration / customs status (التعريف / الجمركة) as an optional attribute per IMEI that can be switched off; its fee is added to the cost | 1 | no | inferred | Field only in phase 1 (حقل فقط). The current rule is unconfirmed. |
| F-NEW-009 | Warranty claim: move the defective device to an "awaiting supplier" (بانتظار المورد) bin with the supplier, the date and the expected credit note, and record what the customer received | 2 | no | sourced | |
| F-NEW-010 | Age of each device unit in stock, and a slow-stock alert (60 days by default) | 2 | no | sourced | |
| F-NEW-011 | Network generation attribute to distinguish phones that are 2G/3G only | 2 | no | inferred | Inferred from a snippet-only source. |
| F-NEW-012 | Import the distributor's price list from a file | 3 | no | inferred | |

## Domain details
Device unit statuses (F-NEW-001):
- In stock (في المخزون)
- Sold (مباع)
- On a repair ticket (على تذكرة صيانة)
- At an external workshop (عند ورشة خارجية)
- Returned to supplier (مرتجع للمورد)
- Consignment (أمانة)
- Missing (مفقود)

Conditions that trigger the duplicate guard (F-NEW-004):
- The IMEI is already in stock.
- The IMEI was sold and has not been bought back.
- The IMEI is on an open repair ticket.

## Constraints and open questions touched
- C-02: device cost and bulk repricing (F-NEW-001, F-NEW-007) depend on the exchange rate.
- C-06: device registration / customs status and its fee (F-NEW-008); the same constraint row in the report also covers the network generation attribute (F-NEW-011) and IMEI 1 / IMEI 2.
- Q-01: the registration and customs rules after 1 June 2025 are unknown, which affects F-NEW-008.
- Q-10: common shop hardware affects USB scanning and card printing (F-NEW-002, F-NEW-006).
