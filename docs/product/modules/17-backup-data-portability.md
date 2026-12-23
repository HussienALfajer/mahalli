# 17 — Backup and Data Portability

- Module code: `BAK`
- Arabic name: النسخ الاحتياطي ونقل البيانات
- Source: approved scope report, section 4.17 (`docs/research/product-scope-report.ar.md`)

## Purpose

This module rests on one principle from the report: the owner owns their data. It covers automatic backup, documented restore, full export, and a quick start that moves a shop from its paper ledger or Excel into the system. It also guarantees that data stays readable and exportable after a subscription ends.

## What the evidence says

- Warshati Plus documents no backup and restore other than cloud sync. It advises the user to have "a suitable copy" before deleting the app, and its terms do not say what happens to the data after the subscription ends ([support page](https://warshatiapp.com/support/?lang=ar), [terms](https://warshatiapp.com/terms/)).
- Among Syrian programs, internal and external backup is mentioned as a feature of Al-Rasheed (الرشيد) and Rama (راما) ([albanknote](https://invest.albanknote.com/accounting-software-syria)).
- Difficulty exporting data is a recurring complaint about global systems.

## Features

| ID | Feature | Phase | Differentiator | Evidence | Note |
|---|---|---|---|---|---|
| F-BAK-001 | Automatic daily local backup to the device's storage or USB, as a single encrypted file | 1 | yes | inferred | |
| F-BAK-002 | Documented restore with clear steps, testable from inside the app | 1 | yes | inferred | |
| F-BAK-003 | Full data export (items, IMEI numbers, customers, debts, invoices) in CSV or Excel format | 1 | no | sourced | |
| F-BAK-004 | Quick start from the paper ledger (الدفتر): opening balances for stock, debts and cash boxes, and import from Excel | 1 | no | inferred | |
| F-BAK-005 | After the subscription ends, reading and export remain available | 1 | no | inferred | |
| F-BAK-006 | Optional encrypted cloud backup | 2 | no | inferred | |
| F-BAK-007 | Recycle bin with a log for restoring | 3 | no | sourced | |

## Domain details

None beyond the feature table.

## Constraints and open questions touched

- C-01: opening balances carried over from an old ledger may be in old pounds (100 old = 1 new).
- C-08: local backup must work without internet, and power cuts put unsaved data at risk.
- C-09: cloud backup is optional and must not create a hard dependency on a foreign service.
- Q-04: what shops use today determines what data they bring with them.
- Q-06: the competitor's backup behaviour was read from its published pages, not tested.
