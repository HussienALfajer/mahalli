# 14 — Customer Communication

- Module code: `CRM`
- Arabic name: التواصل مع الزبائن
- Source: approved scope report, section 4.14 (`docs/research/product-scope-report.ar.md`)

## Purpose

This module holds the customer record and the messages the shop sends to customers: repair status, price approval, pickup, warranty, debt reminders and follow-up. By default, messages go out through WhatsApp from the shop's own phone with the text already prepared, without a paid gateway. It also covers shareable documents and price lists, which must follow the SYP-only rule.

## What the evidence says

- The recommended messages are: a notification at every status change, an alert when the ticket is held up by customer approval, a payment reminder, and a follow-up after closing ([Orderry](https://orderry.com/blog/keep-track-work-orders/)).
- Free reminders over SMS and WhatsApp were the reason debt-ledger apps spread in India (snippet, [Business Standard](https://business-standard.com/amp/article/companies/tech-ifying-kiranas-khatabook-is-changing-the-way-groceries-work-in-india-119060900632_1.html)).
- No source was found for how Arab shops use WhatsApp, Facebook and Telegram for catalogues and price lists, so the marketing features here are field knowledge.
- All prices published to customers are subject to the SYP-only rule (C-03).

## Features

| ID | Feature | Phase | Differentiator | Evidence | Note |
|---|---|---|---|---|---|
| F-CRM-001 | Customer record keyed by phone number (name optional): purchases with IMEI numbers and warranty end dates, repair tickets, debts, notes; and instant search by phone, name, IMEI or ticket number | 1 | no | inferred | |
| F-CRM-002 | Arabic message templates with variables (name, device, ticket number, amount, date) for: repair intake, price approval request, ready for pickup, pickup reminder, warranty information, debt reminder, thanks and follow-up | 1 | no | sourced | |
| F-CRM-003 | Default sending method is "open WhatsApp with the text ready" (افتح واتساب بالنص جاهزًا) from the shop's phone, without a paid API | 1 | yes | inferred | |
| F-CRM-004 | Receipt, invoice and account statement as a shareable image or PDF | 1 | no | sourced | |
| F-CRM-005 | Second phone number and preferred channel for the customer, and a log of contact attempts on the repair ticket | 2 | no | inferred | |
| F-CRM-006 | Recording a complaint or warranty return against the original invoice or repair ticket, with the outcome | 2 | no | inferred | |
| F-CRM-007 | Shareable price list (image, PDF or text) for selected stock at a selected price tier, in SYP, without cost and without IMEI | 2 | no | field | |
| F-CRM-008 | Customer category with a default discount, and the customer's total purchases visible at the time of sale; a points system is probably not needed | 2 | no | field | |
| F-CRM-009 | Automatic WhatsApp messages without manual action, a local SMS gateway, and a public catalogue by link | 3 | no | sourced | |

## Domain details

None beyond the feature table.

## Constraints and open questions touched

- C-03: messages, shared documents and price lists show SYP only by default.
- C-08: any feature that assumes the customer has internet needs a printed or image alternative.
- C-09: default sending cannot depend on WhatsApp Business API or a foreign SMS gateway.
- Q-02: the text and limits of the SYP-only circular are not confirmed.
- Q-10: availability of WhatsApp Business API and local SMS providers determines automatic messaging options.
