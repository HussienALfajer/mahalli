# 09 — Purchasing and Suppliers

- Module code: `PUR`
- Arabic name: المشتريات والموردون
- Source: approved scope report, section 4.9 (`docs/research/product-scope-report.ar.md`)

## Purpose
This module records what the shop buys and what it owes its suppliers. It captures the IMEI of each device on receipt, keeps the supplier's invoice and its image, and maintains a supplier account per currency. The report assumes that buying on credit is the norm.

## What the evidence says
- Retailers are legally required to keep their purchase invoices under Legislative Decree 8 of 2021 (snippet only, [Bunud](https://www.bunud.ai/sy/laws/consumer-protection-law)).
- Two practices are taken from RepairShopr: scanning serial numbers when a purchase order is received, and creating the order from the shortage list ([RepairShopr](https://repair.uservoice.com/knowledgebase/articles/1934851-inventory)).
- No source was found for supplier credit terms in the regional mobile phone trade. Buying on credit as the norm is therefore an assumption.

## Features

| ID | Feature | Phase | Differentiator | Evidence | Note |
|---|---|---|---|---|---|
| F-PUR-001 | Purchase invoice with an IMEI scan for each device on receipt | 1 | no | sourced | |
| F-PUR-002 | The invoice currency and the exchange rate frozen on it, so the cost of the unit is fixed in its original currency | 1 | no | inferred | |
| F-PUR-003 | Attaching an image of the supplier's invoice and retrieving it | 1 | no | sourced | snippet only |
| F-PUR-004 | A supplier account (ذمة المورد) ledger for each supplier and each currency, payment vouchers (سند صرف), an account statement for reconciliation against the supplier's own statement, and a total "owed to suppliers" (المستحق للموردين) on the owner's dashboard | 1 | no | field | |
| F-PUR-005 | Purchase return and a credit note (إشعار دائن) from the supplier | 2 | no | sourced | |
| F-PUR-006 | Purchase order from the shortage list, and checking what was received against the order before the goods enter the sales floor | 2 | no | sourced | |
| F-PUR-007 | Importing the supplier's price list from Excel | 3 | no | sourced | |

## Domain details
None beyond the feature table.

## Constraints and open questions touched
- C-02: purchase cost keeps its original currency and a frozen exchange rate.
- C-07: supplier invoices are kept together with their image.
- Q-02: it is not known whether the SYP-only circular tolerates internal USD books or USD debts, which affects supplier accounts per currency.
