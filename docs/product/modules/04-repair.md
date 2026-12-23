# 04 — Repair

- Module code: `REP`
- Arabic name: الصيانة
- Source: approved scope report, section 4.4 (`docs/research/product-scope-report.ar.md`)

## Purpose
This module covers the repair ticket (تذكرة صيانة) from intake to delivery and repair warranty, including parts, deposits, external repair and customer messages. It exists because a signed intake ticket with photos decides every later dispute: scratches, lost data, a price raised after intake, or a swapped part. It also protects the customer's passcode and shows the profit of each ticket.

## What the evidence says
The agreed best practice is a documented inspection of three to five minutes in front of the customer that produces an intake ticket. Every later dispute (scratches, data loss, a price raised after intake, a swapped part) is won or lost on this document and its photos.

The recommended status flow has five to seven stages, no more, and every status change triggers an action: a message to the customer when waiting, and a pickup and payment message when ready ([Orderry](https://orderry.com/blog/keep-track-work-orders/)).

The passcode is a real liability. A University of Guelph study found that technicians snooped on customer data in 6 of 16 visits and copied it in 2 of 16 (a small sample, on computers, in Canada; snippet only, [arXiv](https://arxiv.org/pdf/2211.05824.pdf)). RepairDesk now deletes the passcode automatically when the ticket is closed ([RepairDesk updates](https://feedback.repairdesk.co/updates)).

The only regional reference for a pickup deadline is the rule of an Egyptian company: 60 days, then a storage fee, then the right to dispose of the device after 180 days (snippet only, [2B](https://2b.com.eg/ar/request-maintainance)). The legal period in Syria is unknown.

External repair (sending the device to a specialized workshop) was not described by any source, apart from its mention as an expense item in the Qoyod guide and the existence of "external repair tracking" in BytePhase. Its details here are therefore field knowledge.

## Features

| ID | Feature | Phase | Differentiator | Evidence | Note |
|---|---|---|---|---|---|
| F-REP-001 | Intake ticket with the fields listed under Domain details, created in less than two minutes from a single screen | 1 | no | inferred | Report grade is "sourced and inferred", with no split given. |
| F-REP-002 | Condition checklist before and after the repair, and photos of the device at intake | 1 | no | sourced | |
| F-REP-003 | Passcode (رمز القفل) or pattern: stored encrypted, visible only to the assigned technician, hidden on printouts, deleted when the ticket is closed, and every reveal of it logged; "customer refused" (رفض الزبون) is a full option that marks the ticket "limited testing, the customer verifies at pickup" (اختبار محدود، يتحقق الزبون عند الاستلام) | 1 | yes | sourced | |
| F-REP-004 | Status flow with a timestamp and user name for every transition: received (مستلَم), under inspection (قيد الفحص), awaiting customer approval (بانتظار موافقة الزبون), awaiting part (بانتظار قطعة), under repair (قيد الإصلاح), ready for delivery (جاهز للتسليم), delivered (مُسلَّم) | 1 | no | sourced | |
| F-REP-005 | Separate closing outcomes: repaired (تم الإصلاح), cannot be repaired (لا يمكن إصلاحه), customer refused the price (رفض الزبون السعر), warranty return (مرتجع ضمان) | 1 | no | inferred | |
| F-REP-006 | Pricing up front or after inspection, and a recorded approval for any change in the price | 1 | no | sourced | |
| F-REP-007 | Deposit (عربون) and inspection fee (رسم فحص), deducted at delivery or refunded with a voucher on cancellation | 1 | no | sourced | |
| F-REP-008 | Parts on the ticket are issued from stock at their cost; a "part needed" (قطعة مطلوبة) line with stages (needed, ordered from the supplier, arrived) takes the ticket out of waiting when the part is received | 1 | no | sourced | |
| F-REP-009 | External repair (الصيانة الخارجية): an "at external workshop" (عند ورشة خارجية) status with the workshop name, the date sent, who carried the device, the agreed cost and the return date; a "devices outside the shop now" (الأجهزة خارج المحل الآن) list; and an account payable to the workshop that is settled periodically | 1 | yes | field | |
| F-REP-010 | Ticket profit = price − shop parts − external cost − technician commission | 1 | no | sourced | |
| F-REP-011 | Thermal intake receipt (إيصال استلام), 58 or 80 mm, with the shop's logo and terms, and a QR label for the device that opens its file | 1 | no | sourced | |
| F-REP-012 | Printed terms edited by the owner, including the pickup deadline | 1 | no | inferred | |
| F-REP-013 | A templated WhatsApp message at every status change, through an "open WhatsApp with the text ready" (افتح واتساب بالنص جاهزًا) button | 1 | no | inferred | |
| F-REP-014 | Delivery: show the remaining balance, collect payment, pickup signature, delivery receipt with the warranty terms; and require the ticket number or the registered phone number, to prevent handing the device to someone who is not its owner | 1 | no | inferred | |
| F-REP-015 | Repair warranty (ضمان الصيانة): a period by repair type, printed on the delivery receipt; a returning device is opened as a "warranty ticket" (تذكرة ضمان) linked to the original | 1 | yes | inferred | |
| F-REP-016 | Unclaimed devices (الأجهزة غير المستلمة): a list by age of 30, 60 and 90 days, and a log of every contact attempt with its date and channel | 2 | no | inferred | |
| F-REP-017 | Public tracking page by receipt number or QR code, with a printed alternative | 2 | no | sourced | |
| F-REP-018 | Repair for other shops: a customer of type "trader" (تاجر) with a trader price (سعر تاجر) and an account statement for each shop | 2 | no | field | |
| F-REP-019 | Several faults or several devices on one ticket, each with its own price and warranty | 2 | no | sourced | |
| F-REP-020 | Delivery confirmation by a code sent to the customer, a workshop board on a screen, and enforced workflows that highlight skipped steps | 3 | no | sourced | |

## Domain details
Proposed intake ticket fields (F-REP-001):
- Ticket number, date, branch, and receiving employee
- Customer name and WhatsApp number
- Brand, model, color and storage capacity
- IMEI or serial number, with the option "the device does not work, could not be read" (الجهاز لا يعمل، تعذّرت القراءة)
- The fault in the customer's own words
- Condition checklist
- Photos
- Accessories left with the device (SIM, memory card, case, charger); the default is "nothing" (لا شيء)
- Passcode (given, refused, not needed)
- Acknowledgement about backup and data loss
- Estimated cost, or "inspection first" (فحص أولًا) with an inspection fee
- Deposit
- Promised date
- Assigned technician
- Customer signature and the printed terms

Ticket statuses (F-REP-004), each transition with a timestamp and user name:
1. Received (مستلَم)
2. Under inspection (قيد الفحص)
3. Awaiting customer approval (بانتظار موافقة الزبون)
4. Awaiting part (بانتظار قطعة)
5. Under repair (قيد الإصلاح)
6. Ready for delivery (جاهز للتسليم)
7. Delivered (مُسلَّم)

Additional status for external repair (F-REP-009):
- At external workshop (عند ورشة خارجية)

Closing outcomes, kept separate from the statuses (F-REP-005):
- Repaired (تم الإصلاح)
- Cannot be repaired (لا يمكن إصلاحه)
- Customer refused the price (رفض الزبون السعر)
- Warranty return (مرتجع ضمان)

Stages of a "part needed" line (F-REP-008):
1. Needed (مطلوبة)
2. Ordered from the supplier (طُلبت من المورد)
3. Arrived (وصلت)

Ticket profit formula (F-REP-010):
- Ticket profit = price − shop parts − external cost − technician commission

## Constraints and open questions touched
- C-02: part costs and external costs enter ticket profit, and cost is kept in USD.
- C-03: receipts and WhatsApp messages the customer sees show prices in SYP.
- C-08: the open ticket must survive a power cut, and the tracking page needs a printed alternative (F-REP-017).
- C-09: status messages are sent from the shop's phone through WhatsApp, not through a paid API or gateway (F-REP-013).
- Q-08: the legal period before disposing of an unclaimed device affects the printed terms and the unclaimed list (F-REP-012, F-REP-016).
- Q-10: common printers and the availability of WhatsApp Business API and local SMS providers affect receipts and automated messages (F-REP-011, F-REP-013, F-REP-020).
