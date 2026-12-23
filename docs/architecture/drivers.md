# Architecture drivers and engineering invariants

What the architecture must achieve and the rules every part of the code must keep. This file names no technology: what is chosen, and the decisions still to make, are listed in `docs/decisions/README.md`. Read it before a technology decision, before designing anything that stores money, stock or history, and when reviewing such a change.

Two kinds of rule appear below, with different authority:

- **Scope rule**: stated by the approved scope (`docs/product/modules/`, `docs/product/constraints.md`). Binding.
- **Engineering rule**: adopted from the engineering research done during project setup; each names its source. Binding as a default; the related decision record confirms or refines it, and a refinement is written back here.

Contents: Quality attributes · Hard constraints · Invariants (money, exchange rates, ledger and audit, device units, sync, time, schema changes, Arabic and right-to-left, security, configuration as data) · Verification implications · Sources

## Quality attributes, in priority order

1. **Correct money.** Profit, cash box balances and debts are right when the exchange rate moves during the day. This is the first of the four things that win the market (see `docs/product/brief.md`).
2. **No lost or divergent data.** Phone and computer agree after a power cut or a week without internet. The nearest competitor fails exactly here.
3. **Traceability.** The history of any device, invoice, debt or cash movement can be reconstructed; nothing is silently edited or deleted.
4. **Works on what shops have.** Low-end Android phones, older Windows computers, slow and intermittent internet (about 3 Mbit/s average), unreliable electricity (C-08, Q-10).
5. **Adaptable to regulation.** A change of operator, e-wallet, fee, tax or currency rule is a settings change, not a release (C-04 to C-07).
6. **Simple to operate.** A repair intake in under two minutes on one screen (F-REP-001); a shop owner restores a backup without help (F-BAK-002).

When two attributes conflict, the higher one wins. Speed of building is not on this list.

## Hard constraints

- Clients: a full Android client and a Windows client. iOS is low priority (C-09, F-OFF-004).
- Every sale, stock, repair and debt operation works with no connection (F-OFF-001).
- The server is self-hostable and no foreign service is required for the system to work; any foreign service used (notifications, crash reports) can fail without the system failing (C-09, F-LIC-004).
- Distribution is a direct APK and a Windows installer; licensing is activation codes verified offline (F-LIC-002, F-LIC-003).
- Interface: Arabic first, right-to-left (F-LIC-001).
- Hardware: the phone camera works as the barcode reader; a thermal printer (58 or 80 mm) and a USB scanner are optional (F-OFF-005, F-POS-011).

## Invariants

### Money

- Scope rule: SYP amounts have two decimal places and a configurable cash rounding rule (C-01). Cost and base price are stored in USD (C-02).
- Engineering rule: one money value type holds an exact amount and its currency. No binary floating-point type appears anywhere on a money path: parsing, storage, arithmetic or serialization. Amounts are whole numbers of the currency's smallest unit; unit costs, USD base prices and rates are whole numbers of millionths (decision 0007).
- Engineering rule: the number of decimal places comes from a per-currency table, never a hard-coded 2.
- Engineering rule: every rounding names its mode and the point where it happens. Splitting an amount (for example across installments or payment methods) uses an allocation routine whose parts sum exactly to the whole. The mode is half away from zero, and decision 0007 lists the points.
- Engineering rule: amounts in different currencies are never added; conversion is an explicit operation that records the rate it used.

### Exchange rates

- Scope rule: the rate comes from a dated table the owner sets, with two rate types (official and market), and is never fetched automatically (C-02, F-CSH-002).
- Scope rule: the rate used is frozen on every invoice line; a purchase invoice freezes its own currency and rate so the unit cost stays fixed in its original currency (F-CSH-001, F-PUR-002).
- Scope rule: financial reports convert at the transaction's historical rate, not today's rate, and show exchange-rate gain or loss on a separate line (F-RPT-005, F-CSH-009).
- Engineering rule: a transaction line stores the original amount and currency, the rate and its type, and the converted amount. A later rate change never rewrites a stored line. Rates have six decimals and say how many units of a currency equal 1 USD. The original amount is always kept, because converting back does not return it (decision 0007).

### Ledger and audit log

- Scope rule: no silent deletion. Cancelling an invoice is a reversal entry; an issued invoice is never edited, only reversed by a credit note; invoice numbers are sequential without gaps (F-POS-008, F-POS-009, C-07).
- Scope rule: the audit log is append-only and records who, when and what, with the value before and after (F-EMP-004).
- Engineering rule: records of money, stock movement and audit are insert-only at the storage level where the engine allows it, not just by convention in code. A correction is a new entry linked to the one it corrects. How SQLite is made to refuse a change, including `INSERT OR REPLACE`, is in decision 0006.
- Engineering rule: balances (cash box, customer account, supplier account, balance wallet, stock quantity) are derived from entries. A cached balance must be reconstructible from its entries, and a test proves the two agree.
- Engineering rule: a sale or payment is applied atomically: either every entry it creates is stored, or none.

### Device units

- Scope rule: IMEI 1 and IMEI 2 are captured for every device; an IMEI is 15 digits with a valid Luhn check digit (F-NEW-001, F-NEW-002, C-06).
- Scope rule: the duplicate guard warns or refuses when an IMEI is already in stock, was sold and not bought back, or is on an open repair ticket (F-NEW-004). A serialized item cannot be sold without choosing the specific unit (F-NEW-003).
- Engineering rule: a device unit has an explicit state machine, and every transition is a recorded event; the life history (F-NEW-005) is the list of those events. "The same unit sold on two devices while offline" is the main sync conflict to design for and test.

### Sync

- Scope rule: sync is continuous background work in small, compressed, resumable batches, with a "last sync" indicator always visible (F-OFF-002). Saves are atomic and work in progress is autosaved (F-OFF-003).
- Scope rule: every record carries a branch identifier from release 1 (F-BRN-001).
- Engineering rule: the local database is the source of truth for the interface; screens never read from the network directly.
- Engineering rule: every operation a client creates has an identifier generated on the client and is applied at most once, however many times it is sent. One save is one operation; it carries results and not instructions, and arrives whole (decision 0009).
- Engineering rule: insert-only records (money, stock movements, audit) merge by union. Each kind of mutable record (prices, customer details, settings) has a stated, tested conflict rule. A conflict that cannot be resolved safely is shown to a person in a queue; it is never overwritten silently (F-OFF-007, F-BRN-006). The rule for each kind of record is in decision 0009.
- Engineering rule: "last write wins" by device clock is never used for money, debts, stock movements or the audit log.
- Engineering rule: the operation log is never erased, so nothing that must be deleted later (a device passcode, a photo) enters it; the log carries a reference (decision 0009).
- Engineering rule: an operation that a device cannot apply stops incoming sync and is shown; it is never skipped (decision 0009).
- Engineering rule: no unique rule in the database refuses a row that arrives from another device; duplicates are flagged after they arrive (decision 0009).

### Time

- Engineering rule: store the device time, the server receipt time and a logical or hybrid counter. Do not order financial events or resolve conflicts by device wall clock alone; shop devices can have wrong clocks. Order inside one device comes from its operation number, and a clock that went wrong is never accepted silently (decision 0008). Between two contacts with the server, its time is carried on by the device's uptime, not by the device clock: otherwise a changed clock would move the time it is checked against.
- Engineering rule: store instants in UTC and apply the business time zone at display. The daily close and report boundaries are defined in the business time zone, and a document stores its business date when it is issued. Tests include skewed and backward-moving clocks.

### Schema changes

- Engineering rule: on-device schema changes are forward-only, numbered, and never edited after release. A migration test runs from every released version to the current one with representative data, including money columns and ledger rows.
- Engineering rule: no destructive fallback in a release build. A backup is taken on the device before a migration runs.

### Arabic and right-to-left

- Scope rule: the interface is Arabic first and right-to-left, in the trade's vocabulary (F-LIC-001). `GLOSSARY.md` fixes each term.
- Engineering rule: no user-visible string is written in code; all go through the localisation layer, keyed in English.
- Engineering rule: layout direction comes from the locale. Mixed-direction values inside Arabic text (an IMEI, a phone number, a price with a currency code, a Latin product name) are wrapped in direction isolates so they do not reorder.
- Engineering rule: number input accepts both Arabic-Indic and Western digits, and refuses an amount that can be read two ways instead of guessing. Western digits are displayed by default and the set is a shop setting; IMEI, phone, document numbers and model names are always Western (decision 0012). Saving reads the field at that moment, never the value the screen was last drawn with: Enter follows the last digit, or a scanner's line, faster than the screen is drawn.
- Engineering rule: one library writes every number, amount and date. The toolkit's own Arabic data mixes two digit sets and uses month names that are not Syrian (decision 0012).
- Engineering rule: receipts, invoices and labels are covered by tests that compare rendered output, because right-to-left faults do not show in logic tests.

### Security

- Scope rule: a device passcode is stored encrypted, visible only to the assigned technician, hidden on printouts, deleted when the ticket closes, and every reveal is logged (F-REP-003).
- Scope rule: each employee signs in with a personal PIN and is signed out automatically (F-EMP-003). Permissions are fine-grained (F-EMP-002).
- Engineering rule: the PIN names the person and never protects the data; the device key does. Sign-in never needs a connection. The count of wrong attempts is written before the PIN is checked (decision 0011).
- Engineering rule: a device joins a shop with a code that works once, and proves itself afterwards with its own token. A removed device gets nothing more, hands over what it had not sent, and erases its key (decision 0011).
- Scope rule: the local backup is a single encrypted file (F-BAK-001).
- Engineering rule: the private key that signs activation codes never enters this repository, a client build or a device. Clients hold only what is needed to verify a code.
- Engineering rule: on the server each shop has its own encrypted file, the shop is taken from the device's verified identity and never from a request, and the server does not read what is inside an operation (decision 0010).
- Engineering rule: identity documents and photos of sellers, customers and guarantors are personal data. They are stored encrypted at rest, shown only under a permission, and left out of logs and crash reports.
- Engineering rule: no secret (key, password, token) is committed. Local secrets live in files that `.gitignore` excludes, and Claude Code is denied from reading the usual ones (`.env`, `.env.local`, `.env.production`, `secrets/` and keystore files; see `.claude/settings.json`). A new kind of secret file is added to both lists in the same change.

### Configuration as data

- Scope rule: operators, USSD codes, bundles, commissions, e-wallet names, payment methods, the tax engine, the display-currency policy and the cash rounding rule are editable data with effective dates where the scope says so (C-03, C-04, C-05, C-07). No operator, e-wallet or tax name is written in code.

## Verification implications

- Every invariant above needs a test that fails when it is broken; a rule that only exists as prose will eventually be broken by a change that looks reasonable.
- Agent-written tests tend to have weak assertions. A review checks that the tests of money, sync and audit paths would actually fail on a wrong result.
- How an agent verifies the interface on Android and on Windows as a user would is settled by decision 0004 (four test layers).

## Sources

The engineering rules were adopted from the sources below. They are general engineering references, not research about Syria, and each was read for the one rule it supports.

- Money: Martin Fowler, [Money](https://martinfowler.com/eaaCatalog/money.html) and [Accounting Narrative](https://martinfowler.com/eaaDev/AccountingNarrative.html) (reversal and difference entries); Stripe, [currencies and minor units](https://docs.stripe.com/currencies); Python, [decimal arithmetic](https://docs.python.org/3/library/decimal.html); IFRS, [IAS 21, the effects of changes in foreign exchange rates](https://www.ifrs.org/issued-standards/list-of-standards/ias-21-the-effects-of-changes-in-foreign-exchange-rates/).
- Offline and sync: Android, [offline-first data layer](https://developer.android.com/topic/architecture/data-layer/offline-first); Ink & Switch, [Local-first software](https://www.inkandswitch.com/essay/local-first/); Stripe, [idempotency keys](https://stripe.com/blog/idempotency).
- Time and ordering: Kyle Kingsbury, [The trouble with timestamps](https://aphyr.com/posts/299-the-trouble-with-timestamps); Kulkarni and others, [hybrid logical clocks](https://cse.buffalo.edu/tech-reports/2014-04.pdf); CockroachDB, [transaction layer](https://docs.cockroachlabs.com/docs/stable/architecture/transaction-layer).
- Schema changes: Android, [migrating Room databases](https://developer.android.com/training/data-storage/room/migrating-db-versions); SQLite, [ALTER TABLE](https://www.sqlite.org/lang_altertable.html).
- Arabic and right-to-left: W3C, [Unicode controls for bidirectional text](https://www.w3.org/International/questions/qa-bidi-unicode-controls); Unicode CLDR, [numbering systems](https://www.unicode.org/reports/tr35/tr35-numbers.html); Android, [pseudolocales](https://developer.android.com/guide/topics/resources/pseudolocales).
