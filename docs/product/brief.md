# Product brief

## What Mahalli is

Mahalli (Arabic: «محلّي») is a management system for small and medium mobile phone shops in Syria. It is one Arabic, right-to-left system that works without internet and joins six things that no product found by the research joins:

1. Device stock tracked unit by unit by IMEI.
2. Buying used devices and trade-in, with the seller's identity documented.
3. Full repair tickets, from intake to warranty.
4. Balances for top-up and bill services.
5. A ledger of debts and installments.
6. A currency engine that stores cost in USD and displays and sells in SYP.

The owner approved the scope on 2026-12-23: the 18 modules in `docs/product/modules/`, with their three-phase plan and the 175 features exactly as written in the scope report (`docs/research/product-scope-report.ar.md`). The same day the owner added four features (F-LIC-009 to F-LIC-012) for the two modes, per-shop feature switches, a control panel and updates, which makes 179.

## Who it is for

A single shop where one to five people work. Release 1 must let that shop leave the paper ledger (الدفتر) completely from the first day and answer three questions with confidence:

- Where is every device now?
- How much is in every cash box?
- Who owes me, and whom do I owe?

Anything that does not serve these three questions waits for a later release. People in the shop: the owner (often absent from the counter), a branch manager, sellers, technicians and an accountant. The minimum wage is about 83 USD, so Western pricing has no place; the owner will compare the product with a 15 USD-a-year Iraqi app and a 200 USD one-time local accounting program.

## Why it can win

Competition here is not won by the number of features. The nearest competitor, Warshati Plus, advertises a longer list than most shops need for about 15 USD a year. The Syrian market is won by trust in the numbers:

- Profit is correct when the exchange rate moves during the day.
- Phone and computer data still match after a power cut.
- The history of any device is known by scanning its number.
- The owner reaches a person by phone when something goes wrong.

These four qualities do not show on a marketing page; they show in the first month of use. `docs/product/competitors.md` lists the competitors and the ten gaps they leave open.

## Product principles

Each principle is a rule for every feature. Where one follows from a Syria constraint in `docs/product/constraints.md`, the constraint is cited.

- **Offline first.** Every sale, stock, repair and debt operation works with no connection. Sync is continuous background work, never a button the user must remember (C-08).
- **USD inside, SYP outside.** Cost and base price are in USD; everything a customer sees is in SYP only by default; the rate is set by the owner and frozen on each invoice line (C-02, C-03).
- **Nothing disappears silently.** No record of money or stock is edited or deleted in place. Corrections are reversal entries or credit notes, and the audit log is append-only.
- **Regulation is data.** Operators, e-wallets, currencies, fees, taxes and payment methods are tables and settings with effective dates, never code (C-04, C-05, C-06, C-07).
- **The IMEI is a first-class field.** Two IMEIs per device, format checks, a duplicate guard, and a life history from one scan.
- **The owner owns the data.** Local encrypted backup with a tested restore, and full export, also after a subscription ends.
- **No foreign dependency.** Nothing the shop needs to keep working depends on a foreign store, cloud or messaging service (C-09).
- **The trade's own words.** The interface uses the vocabulary shop people use; `GLOSSARY.md` fixes each term.
- **Branch-ready from the first record.** Every record carries a branch ID in release 1, although branch screens come in release 2.

## Platforms

- An Android client that is a full client, not a companion app, including on a phone using cellular data.
- A Windows client for the cashier's computer.
- A sync server that can be self-hosted, in a Gulf region or in the national data centre.
- iOS is low priority.

Both clients are built from one Flutter codebase (decision 0003). A shop uses them in local or in connected mode (decision 0005). The rest of the technology is not chosen yet; the decisions to make are listed in `docs/decisions/README.md`.

## Releases

| Release | Purpose | Features |
|---|---|---|
| 1 | The base the product cannot be sold without: the device-and-money cycle for a single shop | 112 |
| 2 | What a shop asks for as it grows: branches, installment contracts, commissions and payroll, remote owner controls | 55 |
| 3 (later) | What shines in advertising but does not decide the purchase: AI helpers, customer portal, online store, automatic messaging and payments, API | 12 |

Detail and build order are in `docs/roadmap/roadmap.md`.

## Not in scope

Excluded because it is Western infrastructure that does not work in Syria: integrated card terminals, activation and bill payment for American operators, QuickBooks and Xero links, device insurance plans, shipping labels, catalogues of American parts suppliers, Apple GSX, and an automated phone receptionist.

"Changing the IMEI" is never a service type in the product (module 05).

## The caveat that applies to everything

Most of what concerns the daily practice of Syrian shops is not documented by sources: top-up and distributors, device customs after June 2025, and what owners really complain about. The research trialled no product and read no discussion among shop owners. Every feature carries an evidence grade (`sourced`, `inferred`, `field`), and `docs/product/open-questions.md` lists what must be confirmed with real shop owners. The feature list says what can be built and why; a few conversations with shop owners decide what is built first.

## Name

The owner chose the name «محلّي» (Latin: Mahalli) on 2026-12-23. Its availability as a trademark, app name and domain has not been checked (Q-11).
