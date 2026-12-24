# Decision records

One short record per decision that is hard to reverse, surprising without context, or the result of a real trade-off. An accepted record is binding: if it blocks a task or looks wrong, stop and propose a new record that supersedes it; do not work around it. An accepted record is never edited, apart from its status line when a later record supersedes it.

Write a record with the template `docs/decisions/_template.md`. Number records in sequence; numbers are never reused. Only the owner accepts a record.

## Index

| No. | Title | Status | Date |
|---|---|---|---|
| 0001 | [How the project is documented and delivered](0001-documentation-and-delivery-method.md) | accepted | 2026-12-23 |
| 0002 | [Repository tooling runs on Node.js](0002-repository-tooling-on-nodejs.md) | accepted | 2026-12-23 |
| 0003 | [One Flutter codebase for Android and Windows](0003-client-technology.md) | accepted | 2026-12-23 |
| 0004 | [Four test layers, run by one command and seen by the agent](0004-testing-and-verification.md) | accepted | 2026-12-23 |
| 0005 | [One application with two modes, and features switched per shop](0005-two-modes-and-feature-switches.md) | accepted | 2026-12-23 |
| 0006 | [SQLite through Drift, with the whole file encrypted](0006-local-database.md) | accepted | 2026-12-23 |
| 0007 | [Whole numbers for money, six decimals for rates and unit costs](0007-money-and-exchange-rates.md) | accepted | 2026-12-23 |
| 0008 | [Identifiers made on the device, one numbering series per device, and guarded clocks](0008-identifiers-numbering-and-time.md) | accepted | 2026-12-23 |
| 0009 | [Sync by exchanging a log of operations](0009-sync-through-an-operation-log.md) | accepted | 2026-12-23 |
| 0010 | [A Dart server with one encrypted SQLite file per shop](0010-server-language-and-storage.md) | accepted | 2026-12-23 |
| 0011 | [A PIN names the person, a key names the device](0011-sign-in-and-enrolled-devices.md) | accepted | 2026-12-23 |
| 0012 | [Arabic strings in one checked file, one font, and one place that writes numbers](0012-arabic-direction-and-digits.md) | accepted | 2026-12-23 |
| 0013 | [One look, kept as values in the repository and applied to Flutter's own components](0013-design-system-part-one.md) | superseded by 0014 | 2026-12-23 |
| 0014 | [Black and white for the interface, colour only for status](0014-black-and-white-with-colour-for-status.md) | accepted | 2026-12-23 |
| 0015 | [Five feature switches in release 1, and a core that is never switched off](0015-feature-switches.md) | accepted | 2026-12-24 |
| 0016 | [A bar on the phone, a side menu on Windows, and a home that says what to do now](0016-navigation-and-home-screen.md) | accepted | 2026-12-24 |
| 0017 | [The low-end phone gate of 0003 is due before M2, not before M1](0017-low-end-phone-gate-before-m2.md) | accepted | 2026-12-24 |

## Decisions to make before product code

Everything the walking skeleton needs is chosen (0003 to 0014): the client technology, the test layers, the local database, the money types, the identifiers, the sync design, the server's language and storage, sign-in, Arabic and digits, and the first part of the design system. So is what M1 needs: the feature switches (0015) and the navigation (0016). The rest of the stack is not: nothing in this repository prefers one option over another, and a session must not pick one implicitly by scaffolding code. Each row becomes a decision record, made in a decision session with the owner (the first step of milestone M0 in `docs/roadmap/roadmap.md`). When the record is accepted its number goes in the "Record" column; the row stays.

Every decision is judged against `docs/architecture/drivers.md` and the constraints in `docs/product/constraints.md`. Two criteria apply to all of them:

- **Available from Syria.** Tools, package registries, build services and hosting must be usable without a service that refuses Syria (C-09).
- **Verifiable by an agent.** Claude Code must be able to build, run and test the result on this Windows machine and see evidence that it works, including the interface.

| ID | Decision | What it must settle | Driven by | Record |
|---|---|---|---|---|
| D-01 | Client technology | One shared codebase or separate ones for Android and Windows; language and UI toolkit; minimum Android and Windows versions; fit for low-end phones; right-to-left support; printing and camera access | C-08, C-09, Q-10, F-OFF-004, F-OFF-005, F-LIC-001 | 0003 |
| D-02 | Local database | Engine on each client; encryption at rest; how insert-only tables are enforced; migration mechanism and its tests | C-08, F-OFF-001, F-OFF-003, F-BAK-001 | 0006 |
| D-03 | Sync design | Operation log or state based; identifiers; conflict rule for each kind of record; batching, compression and resume; local-network mode later (F-OFF-006); moving a shop from local to connected mode without re-entry (0005); where photos are stored and how they sync (0006); a transfer format that keeps whole numbers exact (0007); operations of one device arriving in order, and a limit on clocks that run ahead (0008) | C-08, F-OFF-002, F-OFF-007, F-BRN-001 | 0009 |
| D-04 | Server and hosting | Language and framework; database; self-hosting package; hosting in a Gulf region or the national data centre; what the server may know about a shop's data; keeping many shops on one server strictly apart (0005). Still open after 0010: where the server is hosted, a backup method that works with encrypted files, where the keys of the shops are kept, who watches it, and the text that tells a shop who can open its data | C-09, F-LIC-004 | 0010 (first part) |
| D-05 | Money and exchange-rate types | Integer minor units or exact decimals; precision of rates; rounding points; the cash rounding rule | C-01, C-02, F-CSH-001 to F-CSH-004 | 0007 |
| D-06 | Identifiers and time | Identifiers that are generated offline; gap-free invoice numbering across devices that are offline; clocks and ordering | F-POS-009, F-BRN-001, C-07 | 0008 |
| D-07 | Sign-in and secrets on the device | PIN storage; device enrolment, and removing a lost device from the shop (0009); encryption and deletion of the device passcode, which never enters the operation log (0009); storage of identity documents, in the photo database of 0009. Still open after 0011: the device passcode and the identity documents | F-EMP-003, F-REP-003, F-USED-001 | 0011 (first part) |
| D-08 | Arabic, right-to-left and numerals | Localisation mechanism; fonts; direction isolates; which digits are displayed (Q-14) | F-LIC-001 | 0012 |
| D-09 | Printing, labels and scanning | Thermal 58 and 80 mm, A4 and A5, label printers; rendering Arabic on receipts; image and PDF output for shops without a printer; barcode and QR reading | F-POS-011, F-POS-012, F-ACC-004, F-REP-011, Q-10 | — |
| D-10 | Testing and verification | Test layers; how an agent drives and inspects the interface on Android and on Windows; rendered-output tests for receipts; continuous integration | `docs/architecture/drivers.md` | 0004 |
| D-11 | Licensing | Activation code format, which also carries the mode, the enabled features and the expiry date (0005); offline verification; where the signing key lives; licence transfer when a device changes; what happens when a subscription ends (F-BAK-005); how long a connected shop keeps full use when the server cannot be reached, so that an outage never stops a sale; the first joining code of a shop that enters connected mode (0011) | C-09, F-LIC-003 | — |
| D-12 | Backup format | Single encrypted file; key handling, including the recovery password that opens the database when the device has lost its key (0006); a new numbering series after a restore (0008); both databases, main and photos, in the one file, and a restored device that joins the server as a new one (0009); restore test inside the app; export formats; in local mode, the age of the last backup always visible and a reminder to keep a copy off the device (0005); whether the second and third device of a connected shop also need the recovery copy of the key (0011) | F-BAK-001 to F-BAK-003 | — |
| D-13 | Design system and visual identity | Colour, type scale, spacing and the component set, built on the UI toolkit of D-01 and the fonts of D-08; density for low-end phones and for a Windows desktop; right-to-left mirroring rules; the empty, loading, error and offline states every screen shows; how the design is kept as tokens in the repository so that a screen can be checked against it; the logo and app icon, made after the name check of Q-11. Still open after 0014: charts, printed paper (with D-09), the logo and the icon | D-01, D-08, Q-11, Q-14, `docs/specs/README.md` | 0014 (first part), which replaced 0013 |
| D-14 | Application updates | How a new version reaches a local shop and a connected one: from inside the application, and from a file for a shop without internet; backup before installing; what is sent when checking for an update (nothing about the shop); custody of the Android signing key, whose loss [ends the ability to update the application](https://developer.android.com/studio/publish/app-signing); Google's developer verification from 2027 (0003); how old a version may be and still sync | C-08, C-09, F-LIC-002, 0005 | — |
| D-15 | Feature switches in detail | The list of switchable groups; the core that can never be switched off (at least the audit log, reversals, permissions, backup, restore and export); which groups depend on others; how the application behaves in the middle of work when a switch changes; which combinations are tested; the vendor's control panel. Still open after 0015: the control panel | 0005, F-LIC-003 | 0015 (first part) |
| D-16 | Navigation and the home screen | The main places of the application, and how a person moves between them on a phone and on Windows; what the home screen shows to each ready-made role, and how it differs from the today dashboard; how the most frequent jobs (a sale, a scan, receiving a repair) are reached from anywhere; how the menu looks when a feature is switched off (0005) or not permitted; the back button on Android and the keyboard on Windows; what happens to an unfinished invoice when the person leaves it. Chosen by the owner from drawn samples of the same screens, as the colour was. The screens of the walking skeleton set no precedent for it | D-13, D-15, C-08, F-EMP-001, F-EMP-002, F-RPT-001, F-LIC-001 | 0016 |

Gap-free numbering while several devices are offline (D-06) was a real conflict between two approved rules, "works offline" and "sequential without gaps". Record 0008 resolves it with one numbering series per device, which the owner accepted.

## When each decision is needed

Approved by the owner on 2026-12-23. A decision taken in two parts gets two records.

| When | Decisions | Why then |
|---|---|---|
| Before the walking skeleton | D-02, D-03, D-05, D-06 and, from D-04, the language, the database and the separation of shops; D-07 sign-in; D-08; from D-13 the colours, type and basic components. All done: 0006 to 0013, and 0014 in place of 0013 | They shape every stored record and every screen. Changing them later means rewriting data that shops already have |
| Before M1 | The second session on D-13; from D-15 the list of switches, the core and the dependencies; then D-16. All done: 0014, 0015 and 0016 | Every screen built from M1 on asks a switch, and is reached through the navigation. D-16 comes last because it is drawn in the final look and the menu shows only what is switched on |
| Before M2 | D-09, tried on a real printer and scanner | M2 prints the first labels and scans the first IMEI |
| Before M3 | D-12, D-14; the rest of D-07 | M3 delivers backup and updating, and ends with the first pilot shop |
| Before the first connected shop | From D-04 where the server is hosted, its backups, the keys and who watches it | Until then the server runs only for testing |
| Before M7 | D-11; from D-15 the control panel | Nothing built before then depends on their details, and more will be known |
| Before selling | Prices and plans; the logo and icon, after the name check (Q-11) | Commercial, and no code depends on them |
