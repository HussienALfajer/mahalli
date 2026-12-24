# Roadmap

Two layers with different authority:

- **Releases** are approved scope. Which feature belongs to which release is fixed by the Phase column of the module tables and comes from the scope report (`docs/research/product-scope-report.ar.md`, section "الإصدار الأول يغطي دورة الجهاز والمال"). It changes only with the owner's approval.
- **Milestones inside release 1** are a proposed build order, written during project setup on 2026-12-23. The same day, with the owner's permission to change any decision, backup, restore, export and updating moved from M7 to M3, so that a real shop can try the product after M3 instead of at the very end. The owner can reorder them at any time; Q-05 (what owners actually want) may change the order. The current position is in `docs/progress/STATUS.md`, not here.

Contents: Release logic · Release 1 · Release 2 · Release 3 · Excluded · Build order for release 1 · Slices · Tensions inside the approved scope

## Release logic

Release 1 must let a single shop, where one to five people work, leave the paper ledger completely from the first day and answer three questions with confidence: where is every device now, how much is in every cash box, and who owes me and whom do I owe. Anything that does not serve these questions is deferred. This ordering is a judgement built on the evidence, not the result of a demand survey.

## Release 1: the base the product cannot be sold without (112 features)

What goes in:

- IMEI stock with the duplicate guard and the device life history.
- Accessories and parts by quantity, with labels.
- Point of sale with an SYP invoice and controls on discounts and deletion.
- A full repair ticket with a protected passcode, external repair and repair warranty.
- Used-device purchase with an identity voucher and an inspection sheet, and two-sided trade-in.
- Balance wallets with fast entry and shift reconciliation.
- Purchases and supplier accounts.
- The debt ledger with WhatsApp reminders.
- The currency engine, cash boxes and the daily close.
- Roles, permissions and the audit log.
- The today dashboard and profit reports in USD.
- Offline operation with continuous sync.
- Local backup, restore and export.
- Licensing by activation codes through reseller agents.
- A local and a connected mode in one application, features switched per shop, a control panel, and updates (added by the owner on 2026-12-23).

Why here: these are the minimum comparison rows in the category (ticket, IMEI, point of sale, notifications, reports), plus what Syria imposes (two currencies, offline), plus what the nearest competitor leaves empty.

## Release 2: what a shop asks for as it grows (55 features)

What goes in: branches and transfers; the installment contract, guarantor and installment schedule; commissions, simplified payroll and attendance; owner approvals and alerts from a distance; blind stock count by IMEI scan with reasons for differences; the "awaiting supplier" bin and purchase returns; consignment; the public tracking page; the price list and the used-device share card; unclaimed devices; the tax engine; cloud backup.

Why here: all are of documented use, but they serve a shop with employees or more than one branch, or they depend on a fact not yet confirmed (how common installments are, whether the sales tax is in force).

## Release 3: later (12 features)

What goes in: AI helpers (rewording the technician's notes for the customer, importing price lists, recognising a part from a photo); the customer portal, online store and public catalogue; an inter-shop exchange board; coupons, prize draws and loyalty points; customer self-registration by QR code; an SMS gateway and automatic WhatsApp; automatic e-wallet payment; an API and MCP.

Why here: Warshati Plus advertises most of them and no independent user confirms their depth, and some depend on services that are unavailable or unstable in Syria today.

The release lists above are the report's own. Not every item on them has a feature row in a module table (for example blind stock count by IMEI scan in release 2, and the AI helpers and the inter-shop exchange board in release 3). Items without a row are ideas recorded for later, not specified features; they get a row only when the owner approves one.

## Excluded

Western infrastructure that does not work in Syria: integrated card terminals, activation and bill payment for American operators, QuickBooks and Xero links, device insurance plans, shipping labels, catalogues of American parts suppliers, Apple GSX, and an automated phone receptionist.

## Build order for release 1 (proposed)

Every phase 1 feature appears in exactly one milestone; `node scripts/verify.mjs` checks this. A milestone is done when each of its features is `verified` in `docs/progress/feature-status.json`, or `deferred` by the owner's decision.

### M0 Foundations (no catalogue features)

1. **Technology decisions.** One decision record for each item that `docs/decisions/README.md` places before the walking skeleton; the others come later, at the point the same table gives. A decision session may write throwaway code to compare options; only the decision record is kept.
2. **Walking skeleton.** The thinnest slice that touches every layer: one trivial record created on the Android client in an Arabic right-to-left screen built from the design system of D-13, saved locally while offline, synced to the server, visible on the Windows client, behind sign-in, with one money amount stored and displayed through the chosen money type, exercised by an automated end-to-end check.
3. **Harness.** The build, lint and test commands join `scripts/verify.mjs`; test layout, continuous integration, and path-scoped rules in `.claude/rules/` for the chosen stack.

M0 is done when all three hold: every decision that "When each decision is needed" in `docs/decisions/README.md` places before the walking skeleton has an accepted record; the walking skeleton's end-to-end check passes on this machine; and `node scripts/verify.mjs` runs the build, lint and tests. No slice of M1 is specified before that. The walking skeleton delivers no catalogue feature, so it has no slice spec: item 2 above is its definition of done, together with the "Confirmation" section of each decision record it exercises.

In parallel and outside the code, the owner collects the field answers that `docs/product/open-questions.md` asks for. None of them blocks M0.

### M1 Platform base (14 features)

What every later slice stands on: staff, permissions, the audit log, the currency engine, the offline base and the two modes. The audit log is built here with S-003; its feature is completed in M4, with the last of the eight actions it names (the owner, 2026-12-24). The low-end phone gate of decision 0003 is due before M2 (0017). It starts only after the decisions that `docs/decisions/README.md` places before M1 have accepted records (they do: feature switches in 0015, navigation and the home screen in 0016). From here on every optional screen asks its feature switch (decision 0005), although switching a shop's features by code or from the control panel arrives in M7.

- F-OFF-001 to F-OFF-005, F-BRN-001, F-LIC-001, F-LIC-009
- F-EMP-001 to F-EMP-003
- F-CSH-002 to F-CSH-004

### M2 Stock and purchasing (18 features)

Stock enters through purchases; devices by IMEI, accessories and parts by quantity. It starts only after the low-end phone gate of 0003 has passed on a phone with 2 to 3 GB of memory (0017).

- F-NEW-001 to F-NEW-005, F-NEW-007, F-NEW-008
- F-ACC-001 to F-ACC-005
- F-PRT-001, F-PRT-002
- F-PUR-001 to F-PUR-004

### M3 Sales, cash boxes, debts and data safety (31 features)

The invoice, the money it moves, the customer who pays later, and the safety a real shop needs before it trusts the system. The calculation behind the rate frozen on each invoice line is built in M1 with S-002; its feature is completed here, with the first invoice (the owner, 2026-12-24).

- F-POS-001 to F-POS-012, F-NEW-006, F-PRT-003, F-LIC-005
- F-CSH-001, F-CSH-005 to F-CSH-009
- F-DEB-001 to F-DEB-004
- F-CRM-001, F-CRM-004
- F-BAK-001 to F-BAK-003, F-LIC-012

**First pilot.** When M3 is verified, one friendly shop that mostly sells tries the product with real data, in local mode, beside its paper ledger. What it teaches may reorder M4 to M7. No shop uses real data before backup and restore are verified.

### M4 Repair and software services (22 features)

The audit log of S-003 is completed here, with the entry for every passcode reveal.

- F-REP-001 to F-REP-015
- F-SWS-001 to F-SWS-004
- F-CRM-002, F-CRM-003
- F-EMP-004

### M5 Used devices and trade-in (7 features)

- F-USED-001 to F-USED-006
- F-PRT-004

### M6 Top-up and digital services (7 features)

Gated by Q-03: confirm the business model with shop owners before specifying the screens.

- F-TOP-001 to F-TOP-007

### M7 Reports, licensing and release (13 features)

- F-RPT-001 to F-RPT-006
- F-BAK-004, F-BAK-005
- F-LIC-002 to F-LIC-004, F-LIC-010, F-LIC-011

## Slices

A milestone is delivered as vertical slices. A slice is one user-visible capability that works end to end on both clients, offline and after sync, and can be verified on its own; it usually delivers several related features. Each slice has a spec in `docs/specs/`, written just before it is built (see `docs/specs/README.md`). Slices are not planned in advance beyond the current milestone, because each one teaches something that changes the next.

Choosing the next slice: the first unfinished milestone in order; inside it, features whose dependencies are verified and that no blocking open question holds back.

## Tensions inside the approved scope

The scope is kept exactly as approved. These are places where a phase 1 feature or a binding constraint refers to something whose full form is in a later phase. Each needs a one-line ruling from the owner when its slice is specified; until then the proposed reading applies.

| Where | Tension | Proposed reading |
|---|---|---|
| F-REP-010 (phase 1) and F-EMP-008 (phase 2) | Ticket profit subtracts the technician commission, but commission rules arrive in phase 2. | In phase 1 the commission is an optional amount typed on the ticket, zero by default; rules arrive with F-EMP-008. |
| F-NEW-001 (phase 1), F-NEW-009 and F-USED-010 (phase 2) | The device unit statuses include "returned to supplier" and "consignment", whose workflows are phase 2. | The status values exist from phase 1; the screens that move a unit into them arrive in phase 2. |
| F-POS-005 (phase 1) and F-EMP-005 (phase 2) | Selling below the floor needs the owner's code in phase 1; the general owner-approval feature is phase 2. | Phase 1 has an in-shop owner code for this one case; remote approval and the request queue arrive in phase 2. |
| F-EMP-003 (phase 1) and F-POS-013 (phase 2) | Personal PIN login is phase 1; switching user by PIN at the point of sale is phase 2. | Phase 1 logs in and out by PIN; the fast switch that keeps a held invoice arrives in phase 2. |
| F-CSH-005 (phase 1) and F-CSH-010 (phase 2) | A cash box per e-wallet is phase 1; treating the e-wallet as a cash box with a withdrawal commission is phase 2. | Phase 1 holds e-wallet money in its own cash box; the commission expense on withdrawal arrives in phase 2. |
| C-06 and F-NEW-011 (phase 2) | The constraint puts a "network generation" attribute on the item card; the feature that carries it is phase 2. | The item data has room for the attribute from phase 1 without showing it; the field and its use arrive with F-NEW-011. |
| C-08 and F-OFF-006 (phase 2) | The constraint lists a local-network mode inside the shop; the feature is phase 2. | Release 1 syncs through the server only. The sync design (D-03) must not rule out a local hub, which arrives with F-OFF-006. |
| F-OFF-002 (phase 1) and F-OFF-007 (phase 2) | Sync is phase 1; clear conflict rules and a visible resolution queue are phase 2. | Ruled by the owner on 2026-12-23: the rules of decision 0009 apply from phase 1, with a notice and a simple list for a device sold twice; the full queue arrives in phase 2. |
| F-BRN-006 and F-OFF-007 (both phase 2) | Both describe a visible conflict-resolution queue. | One queue serves both; keep both features and verify them together. |
| F-CRM-008 (phase 2) and the release 3 list | F-CRM-008 says a points system is probably not needed, while the release 3 list names loyalty points. | No points system is specified; the release 3 mention stays an idea without a feature row. |
