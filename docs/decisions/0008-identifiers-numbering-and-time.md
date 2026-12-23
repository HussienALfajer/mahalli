# 0008 Identifiers made on the device, one numbering series per device, and guarded clocks

- Status: accepted
- Date: 2026-12-23
- Decides: D-06
- Accepted by: the owner, on 2026-12-23 (chose the number form A-000457, and asked the session to adopt what fits mobile phone shops best)

## Context

Two approved rules conflict. Invoices are numbered in sequence without gaps (F-POS-009, C-07), and every device sells without a connection (F-OFF-001). Two devices that cannot talk to each other cannot share one counter without gaps or duplicates.

Records created offline need identifiers that never collide, and every record carries a branch identifier from release 1 (F-BRN-001). Local mode must already hold what connected mode needs (0005). Shop devices can have wrong clocks, so `docs/architecture/drivers.md` forbids ordering financial events by device time alone.

No Syrian text on numbering was found (Q-09). As a comparison only, European rules allow [a sequential number "based on one or more series"](https://www.legislation.gov.uk/eudr/2006/112/article/226), and the European Commission's notes say [the choice of series lies with the business, for instance one for each branch](https://taxation-customs.ec.europa.eu/system/files/2016-09/explanatory_notes_en.pdf).

## Options considered

Record identifiers:

- **A. UUID version 7**, made on the device: [a timestamp followed by random bits](https://www.rfc-editor.org/rfc/rfc9562.txt). Needs no coordination and stays unique when the clock is wrong.
- **B. UUID version 4**, fully random. Equally safe; slower to store, because each new row lands in a random place.
- **C. Device number and counter.** Short and readable. Restoring an old backup would hand out the same identifiers again for different records.
- **D. Numbers given by the server.** Impossible offline and in local mode.

Document numbers:

- **E. One series per device.** Gap-free and works offline. A shop with three devices has three series.
- **F. A temporary number, replaced by the server's.** One series, but the paper the customer holds shows a number that later changes, and local mode has no server.
- **G. Blocks of numbers reserved for each device.** Works offline. Unused numbers in a block are gaps.
- **H. One device gives all numbers.** Nobody else can sell when it is off.

All need nothing from outside, so Syria does not separate them, and all can be tested here without a window.

### Trial in throwaway code

- Storing 60,000 rows: 0.3 s with version 7 and 1.2 s with version 4. Kept as 16 bytes instead of text, the same database was 5.0 MB instead of 9.2 MB. One run each, on a fast computer.
- Killing the program 12 times while it issued documents, with one attempt in seven undone on purpose: numbers 1 to 4,236, no gap and no duplicate.
- How a number looks inside an Arabic sentence, drawn by Flutter with no special marks, as in a WhatsApp message:

| Written | Seen after an Arabic word |
|---|---|
| `1-000457` | `000457-1`, reversed |
| `2-1-000457` | `000457-1-2`, reversed |
| `1/000457` | correct, but a slash is not allowed in a file name and reads like a date |
| `A-000457` | correct |

## Decision

We will use options A and E: they are the only pair that works fully offline, never repeats and leaves no gap in a series.

### Identifiers

1. Every record and every operation gets a version 7 UUID on the device that creates it, stored as 16 bytes. It is never shown to a user, never reused, and never used to decide which event came first.
2. Every table carries the branch identifier. The exceptions are a short written list.

### Document numbers

3. Each device has a **series letter**, and each type of document (invoice, credit note, receipt voucher, payment voucher, repair ticket and so on) has its own counter in that series: `A-000457`. The letters I and O are skipped because they look like 1 and 0; after Z comes AA.
4. The number is given at the moment of issue, in the same save as the document. A draft has no number. A cancelled document keeps its number and gets a reversal.
5. Counters never restart, not even at a new year.
6. In local mode the device is A. In connected mode the server gives each new device the next free letter when it joins, which needs a connection once. A shop that moves from local to connected keeps A.
7. **Restoring a backup, or installing again, starts a new letter.** Invoices issued after that backup are already printed; continuing the old series would print their numbers twice.

### Time

8. Every record stores the device's time in UTC, a [hybrid logical clock](https://cse.buffalo.edu/tech-reports/2014-04.pdf) value, the device, and that device's running operation number. The server adds its receipt time. Order inside one device comes from the operation number, and between devices from the hybrid clock.
9. Every document also stores its **business date**, worked out once when it is issued, in the shop's time zone (`Asia/Damascus` by default, as a setting). Reports use the stored date.
10. **A clock that went wrong is never accepted silently.** When the device's time is more than five minutes behind the last recorded event, or differs from the server's by more than that when connected, the application says so and asks for the right date and time before it issues the next document. The answer can be given inside the application, and it is written to the audit log.

## Consequences

- The conflict is resolved by reading "sequential without gaps" as "in each series". A shop's invoices do not form one sequence, and staff will ask why there are an A and a B. The invoice list can still be sorted by date.
- After a restore the letter changes. This is visible and has to be explained on the screen that restores.
- One case stays open: the same backup restored on two devices that never connect gives both the same new letter. The records themselves do not collide, and the server detects the repeated letter if they ever connect. Local mode is defined as one device (0005), so this is misuse, not normal work.
- A clock that runs ahead cannot be detected without a connection, because days without sales look the same. The date must be visible on the sale screen.
- The question about the date appears before a sale, at a bad moment for the cashier. It is one question, and a wrong date on an invoice cannot be corrected later.
- Version 7 identifiers reveal when a record was made. They are not secrets and must not be used as such.
- Syria has kept [one offset, three hours, since October 2022](https://data.iana.org/time-zones/tzdb/asia). The time zone data ships with the application and can change only with an update.
- Passed to D-03: operations of one device arrive in order; a device whose clock is far ahead must not drag the others' hybrid clocks with it; the server refuses a repeated letter.

## Confirmation

Built with the first product code, in steps 2 and 3 of M0, apart from the restore test, which comes with F-BAK-002 in M3:

- A test runs several devices offline, issues documents, cancels some, kills the program, syncs, and proves that each series runs from 1 with no gap and no duplicate.
- A test restores a backup and proves that the next document opens a new letter.
- Tests run with a clock that jumps back, runs ahead and changes time zone, and prove the order of events and the stored business date.
- A test reads the schema and fails when a table has no branch identifier and is not on the written list.
- The approved image of the invoice (0004) shows the number inside Arabic text.

## Revisit when

- A Syrian rule (Q-09) demands one series for the whole shop. The server can then add a second, official number at sync; the device's number stays.
- The first pilot shows that staff or customers confuse the letters.
