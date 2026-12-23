# Decision records

One short record per decision that is hard to reverse, surprising without context, or the result of a real trade-off. An accepted record is binding: if it blocks a task or looks wrong, stop and propose a new record that supersedes it; do not work around it. An accepted record is never edited, apart from its status line when a later record supersedes it.

Write a record with the template `docs/decisions/_template.md`. Number records in sequence; numbers are never reused. Only the owner accepts a record.

## Index

| No. | Title | Status | Date |
|---|---|---|---|
| 0001 | [How the project is documented and delivered](0001-documentation-and-delivery-method.md) | accepted | 2026-12-23 |
| 0002 | [Repository tooling runs on Node.js](0002-repository-tooling-on-nodejs.md) | accepted | 2026-12-23 |
| 0003 | [One Flutter codebase for Android and Windows](0003-client-technology.md) | proposed | 2026-12-23 |
| 0004 | [Four test layers, run by one command and seen by the agent](0004-testing-and-verification.md) | proposed | 2026-12-23 |

## Decisions to make before product code

The technology stack is not chosen. Nothing in this repository prefers one option over another, and a session must not pick one implicitly by scaffolding code. Each row becomes a decision record, made in a decision session with the owner (the first step of milestone M0 in `docs/roadmap/roadmap.md`). When the record is accepted its number goes in the "Record" column; the row stays.

Every decision is judged against `docs/architecture/drivers.md` and the constraints in `docs/product/constraints.md`. Two criteria apply to all of them:

- **Available from Syria.** Tools, package registries, build services and hosting must be usable without a service that refuses Syria (C-09).
- **Verifiable by an agent.** Claude Code must be able to build, run and test the result on this Windows machine and see evidence that it works, including the interface.

| ID | Decision | What it must settle | Driven by | Record |
|---|---|---|---|---|
| D-01 | Client technology | One shared codebase or separate ones for Android and Windows; language and UI toolkit; minimum Android and Windows versions; fit for low-end phones; right-to-left support; printing and camera access | C-08, C-09, Q-10, F-OFF-004, F-OFF-005, F-LIC-001 | — |
| D-02 | Local database | Engine on each client; encryption at rest; how insert-only tables are enforced; migration mechanism and its tests | C-08, F-OFF-001, F-OFF-003, F-BAK-001 | — |
| D-03 | Sync design | Operation log or state based; identifiers; conflict rule for each kind of record; batching, compression and resume; local-network mode later (F-OFF-006) | C-08, F-OFF-002, F-OFF-007, F-BRN-001 | — |
| D-04 | Server and hosting | Language and framework; database; self-hosting package; hosting in a Gulf region or the national data centre; what the server may know about a shop's data | C-09, F-LIC-004 | — |
| D-05 | Money and exchange-rate types | Integer minor units or exact decimals; precision of rates; rounding points; the cash rounding rule | C-01, C-02, F-CSH-001 to F-CSH-004 | — |
| D-06 | Identifiers and time | Identifiers that are generated offline; gap-free invoice numbering across devices that are offline; clocks and ordering | F-POS-009, F-BRN-001, C-07 | — |
| D-07 | Sign-in and secrets on the device | PIN storage; device enrolment; encryption and deletion of the device passcode; storage of identity documents | F-EMP-003, F-REP-003, F-USED-001 | — |
| D-08 | Arabic, right-to-left and numerals | Localisation mechanism; fonts; direction isolates; which digits are displayed (Q-14) | F-LIC-001 | — |
| D-09 | Printing, labels and scanning | Thermal 58 and 80 mm, A4 and A5, label printers; rendering Arabic on receipts; image and PDF output for shops without a printer; barcode and QR reading | F-POS-011, F-POS-012, F-ACC-004, F-REP-011, Q-10 | — |
| D-10 | Testing and verification | Test layers; how an agent drives and inspects the interface on Android and on Windows; rendered-output tests for receipts; continuous integration | `docs/architecture/drivers.md` | — |
| D-11 | Licensing | Activation code format; offline verification; where the signing key lives; licence transfer when a device changes; what happens when a subscription ends (F-BAK-005) | C-09, F-LIC-003 | — |
| D-12 | Backup format | Single encrypted file; key handling; restore test inside the app; export formats | F-BAK-001 to F-BAK-003 | — |
| D-13 | Design system and visual identity | Colour, type scale, spacing and the component set, built on the UI toolkit of D-01 and the fonts of D-08; density for low-end phones and for a Windows desktop; right-to-left mirroring rules; the empty, loading, error and offline states every screen shows; how the design is kept as tokens in the repository so that a screen can be checked against it; the logo and app icon, made after the name check of Q-11 | D-01, D-08, Q-11, Q-14, `docs/specs/README.md` | — |

Gap-free numbering while several devices are offline (D-06) is a real conflict between two approved rules, "works offline" and "sequential without gaps". The decision record must resolve it explicitly, for example with a numbering series per device, and the owner must accept the result because it shows on every invoice.
