# 05 — Software Services

- Module code: `SWS`
- Arabic name: خدمات السوفت وير
- Source: approved scope report, section 4.5 (`docs/research/product-scope-report.ar.md`)

## Purpose
This module covers software work sold as a service: flashing, network unlocking, FRP or iCloud bypass, and data transfer. These services consume no stock but often carry an external cost, so the system must record that cost to show the real profit. The module also sets limits on legally sensitive work and on refund fraud.

## What the evidence says
Services such as flashing, network unlocking, FRP or iCloud bypass, and data transfer are usually sold as service tickets without a part, but with an external cost: the tool credit (كريديت) of unlocking tools, or the fee of a remote technician. This description is field knowledge. It is supported by the existence of a "tools store" in Warshati Plus that sells licenses and credit for Unlock Tool, Chimera and others ([warshatiapp.com](https://warshatiapp.com/)).

The legal limit is clear in at least one direction: changing an IMEI is a practice whose legal liability the Syrian Ministry of Communications has warned about (snippet only, [Enab Baladi](https://www.enabbaladi.net/557281/)), and the former regime treated it as a crime ([Enab Baladi](https://www.enabbaladi.net/701821/%D9%88%D8%B2%D8%A7%D8%B1%D8%A9-%D8%A7%D9%84%D8%A7%D8%AA%D8%B5%D8%A7%D9%84%D8%A7%D8%AA-%D8%AA%D9%86%D9%81%D9%8A-%D8%A5%D9%84%D8%BA%D8%A7%D8%A1-%D8%AC%D9%85%D8%B1%D9%83%D8%A9-%D8%A7%D9%84%D9%87%D9%88/)).

## Features

| ID | Feature | Phase | Differentiator | Evidence | Note |
|---|---|---|---|---|---|
| F-SWS-001 | Service items without stock, with an optional external cost per operation that enters the ticket profit | 1 | no | field | |
| F-SWS-002 | Record the customer's identity and declaration of ownership for FRP and iCloud bypass operations | 1 | no | inferred | |
| F-SWS-003 | "IMEI change" (تغيير IMEI) is not listed as a service type in the system | 1 | no | sourced | |
| F-SWS-004 | Services without stock are excluded from free discounting, and cancelling or refunding them requires the owner's approval, because they are the easiest channel for refund fraud | 1 | no | sourced | |
| F-SWS-005 | A prepaid tool credit (كريديت) balance per tool, deducted with each operation | 2 | no | field | |

## Domain details
Service types named in the section's introduction, as examples:
- Flashing (التفليش)
- Network unlocking (فك الشبكة)
- FRP or iCloud bypass (تخطي FRP أو iCloud)
- Data transfer (نقل البيانات)

Sources of external cost named in the section's introduction:
- Tool credit (كريديت) of unlocking tools
- The fee of a remote technician

## Constraints and open questions touched
- C-02: the external cost of a service enters ticket profit, and cost is kept in USD (F-SWS-001).
- No listed open question covers this module directly.
