# 15 — Multi-Branch

- Module code: `BRN`
- Arabic name: تعدد الفروع
- Source: approved scope report, section 4.15 (`docs/research/product-scope-report.ar.md`)

## Purpose

This module lets one business run several branches, each with its own stock, cash boxes, prices and currency policy, with shared customer data and consolidated reports. It controls branch transfers, because a transfer between branches is a documented cover for theft. The data model carries a branch identifier from release 1, while the branch user interface opens in release 2.

## What the evidence says

- Warshati Plus does not mention branches in any published material, while every Arabic product above the simplest Syrian tools supports them.
- A documented theft method: a device is placed on a transfer to another branch and bounces between the two branches to hide its disappearance. The remedy is periodic review of the transfers report ([iQmetrix](https://www.iqmetrix.com/industry-intelligence/fraud-theft-in-wireless-retail-part-1)).
- The report's recommendation: build the data model from day one on a branch identifier in every record, and open the branch interfaces in release 2.

## Features

| ID | Feature | Phase | Differentiator | Evidence | Note |
|---|---|---|---|---|---|
| F-BRN-001 | Branch identifier in every record from release 1 (without a branch user interface) | 1 | no | inferred | |
| F-BRN-002 | Stock, cash boxes, prices and currency policy for each branch | 2 | no | sourced | |
| F-BRN-003 | Branch transfer voucher (سند تحويل بين الفروع): sender, receipt confirmation by scanning IMEI, and an "in transit for more than N days" (في الطريق منذ أكثر من N يوم) report | 2 | yes | sourced | |
| F-BRN-004 | Consolidated reports and reports for each branch | 2 | no | sourced | |
| F-BRN-005 | Customer record, warranty and blacklist shared between branches, and visibility of repair tickets across branches according to role | 2 | no | sourced | |
| F-BRN-006 | Visible queue for resolving conflicts (for example, an IMEI sold in two branches while both were offline) | 2 | no | field | |

## Domain details

None beyond the feature table.

## Constraints and open questions touched

- C-03: the display currency policy is a setting for each branch.
- C-08: branches can work offline at the same time, which is what creates the conflicts to resolve.
- Q-06: the absence of branch support in Warshati Plus is based on published material only, not on testing the app.
