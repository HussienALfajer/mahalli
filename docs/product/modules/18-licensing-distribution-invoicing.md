# 18 — Licensing, Distribution and Statutory Invoicing

- Module code: `LIC`
- Arabic name: الترخيص والتوزيع والفوترة النظامية
- Source: approved scope report, section 4.18 (`docs/research/product-scope-report.ar.md`)

## Purpose

This module covers how the product reaches shops, how it is activated and supported, and how it meets statutory invoicing needs. App stores do not support billing for Syria, so the product is distributed directly and sold through reseller agents with activation codes. It also holds the shop's legal details, the configurable tax engine and any later e-invoicing connection.

## What the evidence says

- App stores do not support billing for Syria, and Warshati Plus itself sells in Syria through agents.
- Google began verifying developers of apps installed from outside its store on 30 September 2026 in four countries, with a worldwide rollout planned in 2027. This is a risk to APK distribution that must be monitored ([Innoveev](https://www.innoveev.com/guides/publish-app-store-google-play-syria)).
- Establishing a legal entity outside Syria simplifies developer accounts and cloud billing, but Syria is still in export-control group E:1 ([Unblock Syria](https://unblocksyria.com/en/articles/syria-sst-removal-what-it-changes)), so the matter needs specialist advice.
- The dated facts on service availability, and the design decision drawn from them, are recorded under C-09 in `docs/product/constraints.md`; the invoice and tax facts are under C-07. Some of both are snippet only, and the sales tax with e-invoicing was found only as a draft whose entry into force is unconfirmed.

## Features

| ID | Feature | Phase | Differentiator | Evidence | Note |
|---|---|---|---|---|---|
| F-LIC-001 | Arabic-first, right-to-left interface using the trade's vocabulary: voucher (سند), account balance owed (ذمة), deposit (عربون), consignment (برسم الأمانة), trader price (سعر تاجر) | 1 | no | inferred | |
| F-LIC-002 | Distribution as a direct APK file and a Windows installer, with a free listing on Google Play from a non-Syrian account if possible | 1 | no | inferred | |
| F-LIC-003 | Activation codes that are verified offline and sold through reseller agents for cash or by e-wallet, and simple licence transfer when the device is changed | 1 | yes | inferred | |
| F-LIC-004 | Self-hostable server; every foreign service (notifications, crash reports) can fail without the system failing | 1 | no | inferred | |
| F-LIC-005 | Optional fields in the shop profile that are printed in the invoice header: commercial register (السجل التجاري), tax number (الرقم الضريبي), chamber of commerce (غرفة التجارة) | 1 | no | inferred | |
| F-LIC-006 | Configurable tax engine, off by default: tax name, rates for each category, inclusive or exclusive, and a tax report for the period | 2 | no | inferred | |
| F-LIC-007 | Phone and WhatsApp support in the local dialect, and video lessons inside the app | 2 | no | inferred | |
| F-LIC-008 | Connection to e-invoicing if it is introduced, and an API and an MCP endpoint for reading | 3 | no | sourced | |
| F-LIC-009 | Two modes in one application: local, with the data on one device and no server; and connected, with several devices that sync. Moving from local to connected keeps all data | 1 | no | field | Added at the owner's request on 2026-12-23 (Q-15); not in the scope report |
| F-LIC-010 | Optional feature groups are switched on or off for each shop, by activation code in local mode and from the control panel in connected mode; switching off hides the feature and keeps its data readable and exportable | 1 | no | field | Added at the owner's request on 2026-12-23 (Q-15); not in the scope report |
| F-LIC-011 | Control panel for the owner of Mahalli: the shops, their mode, enabled features, expiry date and issued codes | 1 | no | field | Added at the owner's request on 2026-12-23 (Q-15); not in the scope report |
| F-LIC-012 | Updating the application from inside it or from a file, in both modes, with an automatic backup first | 1 | no | field | Added at the owner's request on 2026-12-23 (Q-15); not in the scope report |

## Domain details

None beyond the feature table.

## Constraints and open questions touched

- C-04: e-wallet payment for activation codes cannot rely on a merchant API.
- C-07: the shop's legal fields, the tax engine and e-invoicing readiness come from this constraint.
- C-08: activation must be verifiable without a connection.
- C-09: distribution outside app stores, activation codes and tolerance of foreign service failure come from this constraint.
- Q-04: the real prices of Syrian programs set the price ceiling the product is compared with.
- Q-06: the competitor's real depth and Syrian user base are unknown.
- Q-09: whether sales tax and e-invoicing are in force, and the thresholds, decides when the tax engine is activated.
- Q-10: the common Windows and Android versions in shops are unknown.
