# Module map

The approved scope is 18 modules and 179 features: 175 from the scope report and four added at the owner's request (F-LIC-009 to F-LIC-012). Each module file holds the purpose of the module, what the evidence says, the feature table and the domain details an implementer needs. Open only the module files a task touches.

| No. | Module | Arabic name | Code | File | Features | Phase 1 | Phase 2 | Phase 3 | Differentiators |
|---|---|---|---|---|---|---|---|---|---|
| 01 | New devices | الأجهزة الجديدة | `NEW` | `docs/product/modules/01-new-devices.md` | 12 | 8 | 3 | 1 | 4 |
| 02 | Used devices and trade-in | المستعمل والتبديل | `USED` | `docs/product/modules/02-used-devices-trade-in.md` | 11 | 6 | 5 | 0 | 3 |
| 03 | Accessories | الإكسسوارات | `ACC` | `docs/product/modules/03-accessories.md` | 8 | 5 | 2 | 1 | 0 |
| 04 | Repair | الصيانة | `REP` | `docs/product/modules/04-repair.md` | 20 | 15 | 4 | 1 | 3 |
| 05 | Software services | خدمات السوفت وير | `SWS` | `docs/product/modules/05-software-services.md` | 5 | 4 | 1 | 0 | 0 |
| 06 | Spare parts | قطع الغيار | `PRT` | `docs/product/modules/06-spare-parts.md` | 7 | 4 | 3 | 0 | 0 |
| 07 | Top-up, bills and digital services | الشحن والفواتير والخدمات الرقمية | `TOP` | `docs/product/modules/07-topup-digital-services.md` | 12 | 7 | 4 | 1 | 1 |
| 08 | Sales and point of sale | المبيعات ونقطة البيع | `POS` | `docs/product/modules/08-sales-pos.md` | 14 | 12 | 1 | 1 | 3 |
| 09 | Purchasing and suppliers | المشتريات والموردون | `PUR` | `docs/product/modules/09-purchasing-suppliers.md` | 7 | 4 | 2 | 1 | 0 |
| 10 | Debts and installments | الديون والتقسيط | `DEB` | `docs/product/modules/10-debts-installments.md` | 9 | 4 | 4 | 1 | 1 |
| 11 | Cash boxes and currencies | الصناديق والعملات | `CSH` | `docs/product/modules/11-cash-currency.md` | 11 | 9 | 2 | 0 | 5 |
| 12 | Staff and permissions | الموظفون والصلاحيات | `EMP` | `docs/product/modules/12-staff-permissions.md` | 11 | 4 | 6 | 1 | 2 |
| 13 | Reports | التقارير | `RPT` | `docs/product/modules/13-reports.md` | 10 | 6 | 3 | 1 | 1 |
| 14 | Customer communication | التواصل مع الزبائن | `CRM` | `docs/product/modules/14-customer-communication.md` | 9 | 4 | 4 | 1 | 1 |
| 15 | Multi-branch | تعدد الفروع | `BRN` | `docs/product/modules/15-multi-branch.md` | 6 | 1 | 5 | 0 | 1 |
| 16 | Offline operation and sync | العمل دون إنترنت والمزامنة | `OFF` | `docs/product/modules/16-offline-sync.md` | 8 | 5 | 3 | 0 | 1 |
| 17 | Backup and data portability | النسخ الاحتياطي ونقل البيانات | `BAK` | `docs/product/modules/17-backup-data-portability.md` | 7 | 5 | 1 | 1 | 2 |
| 18 | Licensing, distribution and statutory invoicing | الترخيص والتوزيع والفوترة النظامية | `LIC` | `docs/product/modules/18-licensing-distribution-invoicing.md` | 12 | 9 | 2 | 1 | 1 |
| | Total | | | | 179 | 112 | 55 | 12 | 29 |

Evidence grades across the catalogue: 70 `sourced`, 74 `inferred`, 35 `field`. `node scripts/catalogue.mjs stats` prints these numbers from the module files.

## How to read a feature row

| Column | Meaning |
|---|---|
| ID | `F-<module code>-<number>`. Stable for the life of the project; specs, tests, commits and status entries cite it. |
| Feature | The approved text, translated in full from the scope report. Arabic in parentheses is the exact trade term or interface phrase. |
| Phase | 1 = release 1, 2 = release 2, 3 = later. |
| Differentiator | `yes` when competitors leave the feature empty or weak. |
| Evidence | `sourced`: documented in an existing product or a reference that was read. `inferred`: derived directly from documented facts. `field`: common practitioner knowledge about how these shops work that no source confirmed; show it to shop owners before relying on it. |
| Note | A qualifier the report attached to the row, or a pointer to an open question about its wording. Never a new requirement. |

## What may change in a module file

- The feature table is the approved scope. A change to any row (text, phase, differentiator, evidence or note), a new row or a removed row needs the owner's approval, and `node scripts/verify.mjs` fails until the scope lock is regenerated (see `.claude/rules/product-scope.md`).
- "Domain details" grows over time. When a slice settles a durable business rule (a rounding point, a status transition, a permission), write it there in the same change as the code, so the rule has one home.
- "What the evidence says" is a record of the research and is not edited, except to add a dated correction when a fact is confirmed or refuted.
