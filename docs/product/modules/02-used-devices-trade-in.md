# 02 — Used Devices and Trade-In

- Module code: `USED`
- Arabic name: المستعمل والتبديل
- Source: approved scope report, section 4.2 (`docs/research/product-scope-report.ar.md`)

## Purpose
This module covers buying used devices from individuals, inspecting and grading them, refurbishing and reselling them, and trade-in (التبديل) against another device. It exists because the shop's protection starts with the seller's identity: the shop needs a documented seller, a recorded inspection and a full cost for each used device. It also closes a known internal theft point, where a traded-in device is kept by an employee instead of entering stock.

## What the evidence says
There is no global standard for grading used devices. Grades (A/B/C) describe appearance, not function, and four separate readings are needed: cosmetic grade, function test, damage check, and battery health (snippet only, [Swappa](https://swappa.com/blog/guide-used-electronics-condition-grades/)).

The closest documented regulatory precedent is Pakistan, where the police required traders to keep a copy of the seller's identity document, the seller's fingerprint, and a receipt signed by both parties ([Express Tribune](https://tribune.com.pk/story/872260/precaution-do-not-buy-mobile-phones-without-cnic-copies?amp=1)). In Abu Dhabi a thief sold stolen phones to shops using another person's identity document, and the police traced the phones by serial number ([Khaleej Times](https://khaleejtimes.com/crime-and-courts/man-denies-stealing-expensive-phones-from-shops?amp=1)). An image of the identity document alone is therefore not enough.

What the law or the police in Syria require from a shop that buys used devices was not found.

The model worth adopting from RepairDesk and RepairShopr is the chain: purchase from the customer, then a refurbishment ticket whose cost is added to the device, then a serialized unit that can be sold ([RepairShopr](https://repair.uservoice.com/knowledgebase/articles/1934851-inventory)).

Trade-in devices are a known internal theft point: the employee keeps the device instead of entering it into stock ([iQmetrix](https://www.iqmetrix.com/industry-intelligence/fraud-theft-in-wireless-retail-part-1)).

## Features

| ID | Feature | Phase | Differentiator | Evidence | Note |
|---|---|---|---|---|---|
| F-USED-001 | Used-device purchase voucher (سند شراء مستعمل) for a purchase from an individual: full name, national ID number, image of both sides of the identity document, phone, address, optional photo of the seller, signature, and a declaration of ownership ("I declare that the device is mine and is not stolen", «أقر بأن الجهاز ملكي وغير مسروق»); printed in two copies | 1 | yes | inferred | |
| F-USED-002 | Inspection sheet saved on the device unit: battery health; function checklist (screen and touch, cameras, sound, buttons, charging, network, fingerprint); previously opened or repaired; replaced parts; signed out of iCloud or the Google account (FRP); water indicator; IMEI match between the box and the settings | 1 | yes | inferred | |
| F-USED-003 | A grading scale defined by the shop with fixed definitions (new in box (جديد بالكرتونة), very clean (نظيف جدًا), clean (نظيف), visibly used (مستعمل واضح), for parts (للقطع)) | 1 | no | inferred | |
| F-USED-004 | Unit cost = purchase price + refurbishment (parts and labor from an internal repair ticket) + any fees; and the profit of each device and its days in stock | 1 | no | sourced | |
| F-USED-005 | Trade-in is one transaction with two sides: the sale of the new device at its price, and the purchase of the customer's device at an agreed value, at which it enters stock with the same seller data and inspection; the customer pays the trade-in difference (فرق التبديل) | 1 | yes | inferred | |
| F-USED-006 | A minimum price per device unit that the owner sees, and a suggested selling price; the system does not calculate used-device prices | 1 | no | field | «يراه المالك» may mean "that the owner sees" or "as the owner sees fit" (set by the owner); see Q-13 |
| F-USED-007 | Trade-in report: every trade-in with the stock unit that resulted from it, to expose a device that did not enter stock | 2 | no | sourced | |
| F-USED-008 | A local "reported / do not buy" (مبلَّغ عنه / لا تشترِ) list, and a "checked: yes, no, how" (تم الفحص: نعم، لا، كيف) field, instead of relying on an external checking service | 2 | no | field | |
| F-USED-009 | A short inspection warranty (ضمان فحص) for used devices, and the full chain of the device unit (bought from, repaired, sold to, returned, resold) | 2 | no | field | |
| F-USED-010 | Consignment (برسم الأمانة) goods: units marked with their owner's name and the agreed settlement price, excluded from the value of the shop's stock; on sale, a liability to the owner of the goods is created automatically | 2 | no | field | |
| F-USED-011 | A share card for the used device (photos, grade, battery, price) without the cost and without the IMEI | 2 | no | field | |

## Domain details
Four separate condition readings (from the section's introduction):
- Cosmetic grade
- Function test
- Damage check
- Battery health

Refurbishment chain (from the section's introduction):
1. Purchase from the customer.
2. Refurbishment ticket whose cost is added to the device.
3. Serialized unit that can be sold.

Unit cost formula (F-USED-004):
- Unit cost = purchase price + refurbishment (parts and labor from an internal repair ticket) + any fees

Grading scale given in the report (F-USED-003), defined by the shop:
- New in box (جديد بالكرتونة)
- Very clean (نظيف جدًا)
- Clean (نظيف)
- Visibly used (مستعمل واضح)
- For parts (للقطع)

## Constraints and open questions touched
- C-02: purchase price, refurbishment and fees form a unit cost, which is kept in USD.
- C-03: prices the customer sees, including the share card (F-USED-011), are in SYP.
- C-06: a device registration fee, when used, is added to the device cost (F-USED-004).
- C-09: no reliance on an external device-checking service (F-USED-008).
- Q-08: the legal requirements for buying used devices determine the mandatory fields of the purchase voucher (F-USED-001).
