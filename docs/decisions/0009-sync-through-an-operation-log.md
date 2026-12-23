# 0009 Sync by exchanging a log of operations

- Status: accepted
- Date: 2026-12-23
- Decides: D-03
- Accepted by: the owner, on 2026-12-23 (also chose: photos on any connection and fetched when opened; in release 1, a clear notice with a simple list for a device sold twice)

## Context

In connected mode every device holds a full database and keeps selling without internet (0005, F-OFF-001). When a connection exists they sync continuously in small, compressed, resumable batches (F-OFF-002, C-08). The nearest competitor fails exactly here, so "no lost or divergent data" is the second quality attribute in `docs/architecture/drivers.md`.

Earlier records passed on requirements: moving a local shop to connected mode with nothing typed again (0005), a home for photos (0006), a format that keeps whole numbers exact (0007), operations of one device in order, and a limit on clocks that run ahead (0008). A hub on the shop's own network comes in phase 2 (F-OFF-006) and must stay possible.

## Options considered

- **A. A log of operations, built here.** Every save writes one entry that holds its results. Devices exchange the entries they lack. Fits insert-only money and stock directly. We own its faults.
- **B. Compare the state of the rows.** Each row has a version, and changed rows are sent. Less to store. A sale of eight rows can arrive in halves, and what happened between two states is lost.
- **C. [PowerSync](https://docs.powersync.com/), self-hosted.** Mature, [Apache 2.0 since November 2026](https://www.powersync.com/legal/fsl), supports Flutter on Windows and [the same encryption](https://docs.powersync.com/usage/use-case-examples/data-encryption) as 0006. It takes over downloading only: [the endpoint that receives writes](https://docs.powersync.com/installation/app-backend-setup) and [the conflict rules](https://docs.powersync.com/usage/lifecycle-maintenance/handling-update-conflicts) are still ours. It needs its own service beside a source database and a storage database, and its pages describe no sync without that service, so a hub in the shop would be a second sync system.
- **D. [Serverpod](https://pub.dev/packages/serverpod)'s offline sync.** Dart on both sides, but marked experimental, tied to PostgreSQL, and its main package has a licence (SSPL) that restricts offering it as a service.

A and B need nothing from outside. C is distributed through Docker Hub, which a volunteer tracker [reports as blocked in Syria](https://unblocksyria.com/en/services/docker-hub) (October 2026). A was seen working here without a window; B, C and D were not tried.

### Trial in throwaway code

Outside this repository; no code from it is kept. Four devices, one with a clock 400 days ahead and one three hours behind.

| Tried | Seen |
|---|---|
| 300 random runs through a server, 50,047 operations; about 5,000 requests lost, 4,000 answers lost, 1,900 sent twice | Every device ended with the same data. Cash totals matched a count kept outside the system, and no series had a gap |
| 300 runs with a hub in the shop as well | Two faults found, then none failed: one position was kept for hub and server together (19 of 20 runs failed), and a hub that held every operation had not read the server's log to its end and missed a corrected clock (4 of 300) |
| The same test with a rule removed on purpose: no duplicate check, last to arrive wins, fast clock believed | Failed every time, so the test can see these faults |
| A real server program killed 91 times while six devices of two shops pushed 1,800 sales | None lost, none doubled |
| A copy of a device's data continued as if it were the same device | Refused |
| A year of sales (50 a day, 3 lines each) | JSON 4.5 to 4.9 MB, about 12 s at the 3.31 Mbit/s of C-08. The binary format CBOR: 3.7 to 4.1 MB |
| A new device taking that year | 8 s of work on this fast computer, 44 requests |
| The operations inside the device's database | 8.6 of 39 MB after a year |
| 200 photos of 250 KB in a second encrypted database | 4.7 ms to write, 0.5 ms to read |

## Decision

We will use option A. It is the only one that covers local mode, connected mode and the later hub with one mechanism, and it follows the insert-only rule the product already has.

### The log

1. **One save is one operation**: a sale with its lines, stock movements and cash entries travels and arrives whole. It is written in the same save as the rows, in local mode too.
2. **An operation carries results, not instructions**: the rows and the changed fields. No device calculates another device's price, rate or rounding again.
3. It is identified by its device and that device's running number, and carries a fingerprint of its content. Sent twice, it counts once. The same number with different content means a copied device: it is refused, and that device has to join again as a new one.
4. A gap in a device's numbers is refused. Each side passes operations on in the order it received them, so nothing arrives before what it refers to.

### The exchange

5. One HTTPS request carries both directions: what I have, what you lack. It runs right after a save, and an idle device keeps a request waiting so that news arrives at once.
6. Batches are JSON compressed with gzip, about 200 KB at most, each saved whole. A broken connection costs one batch. **Every money, rate and quantity value travels as text**, because [JSON promises exact whole numbers only up to 2^53](https://www.rfc-editor.org/rfc/rfc8259#section-6).
7. The position is kept for each other side separately. "Last sync" is updated only after the other side's log was read to its end.
8. **Moving to connected mode** is the same exchange, starting from operation 1.

### Conflicts

| Kind of record | Rule |
|---|---|
| Money, debts, stock movements, issued documents, audit, exchange rates | Everything is kept. Balances are sums, so order does not matter |
| One device unit sold twice, or one IMEI registered twice | Both stay, because both papers were printed. The unit is flagged and cannot be sold again until a person decides. In release 1 the owner gets a notice and a simple list that shows both invoices, and cancels one with a credit note; the full queue is F-OFF-007 in phase 2 |
| Repair ticket status | A list of events. The latest counts, and an event made without seeing the other is flagged |
| Customer details, item names, notes | Field by field, the latest counts. The other value stays in the audit log |
| Prices, permissions, settings | As above, and the owner is told when two people changed the same field without seeing each other's change |
| Work in progress (an unissued invoice, a ticket being typed) | Stays on its device until it is issued or saved |

9. Every change of a field names the change it replaces. That is how two changes made without seeing each other are told apart from an ordinary later change, on every device alike.
10. **Clocks.** The server stamps each operation with its time of receipt. An operation counts as made no later than that stamp, so a clock that runs ahead cannot win for ever. The original time is kept.
11. No unique rule in the database may refuse a row that arrives from another device, IMEI included. The duplicate guard acts before saving and the flag after it.

### Photos and secrets

12. **Photos live in a second encrypted database** beside the main one, reduced to about 250 KB when taken. The operation carries only the photo's identifier. Photos are sent after all operations, on any connection, and another device fetches one when somebody opens it. A setting limits photos to Wi-Fi.
13. **Nothing that must be deleted ever enters the log**, because the log is never erased. A device passcode, like a photo, is kept in a store that can be erased (with [`secure_delete`](https://www.sqlite.org/pragma.html#pragma_secure_delete)); the log carries a reference and, later, the order to erase. D-07 settles its protection.

### When something does not fit

14. A device that meets an operation from a newer version, or one it cannot apply, **stops taking in operations, says so on the screen, and keeps selling and sending**. It never skips one, because skipping is how devices drift apart.

## Consequences

- Sync is ours to maintain. There is no vendor to ask, so the random test above is part of the product and not an extra.
- One faulty operation stops incoming data on every device of the shop until an update arrives. This is loud on purpose; silent divergence is worse.
- Two people can sell the same phone while both are offline. No design prevents it; it is only shown.
- The log grows for ever, and a new device repeats all of it. On a cheap phone a shop with several years of data may wait minutes. A ready-made copy for new devices can be added without changing the log.
- When the Android application is closed, [background work runs at intervals of 15 minutes or more, with no exact time](https://developer.android.com/develop/background-work/background-tasks/persistent/getting-started/define-work), and [sleep mode suspends the network](https://developer.android.com/training/monitoring-device-state/doze-standby). "Continuous" holds while the application is open.
- An operation keeps its shape for ever: every later version must still read those of the first one.
- JSON costs about a fifth more data than CBOR. It is readable when something goes wrong and needs no package.
- An old photo cannot be opened offline on a device that never fetched it. The screen has to say so.
- With a hub, a corrected clock reaches a device only from the server. F-OFF-006 has to settle how the hub passes it on.
- Passed to D-07: enrolling a device, and removing a lost one. Passed to D-12: a backup contains both databases. After a restore in connected mode the device joins as a new one, and gets back from the server what the backup lacked. Passed to D-14: how old a version may be and still sync.
- Not tried: a real mobile connection, a cheap phone, the waiting request of point 5, and points 13 and 14.

## Confirmation

Built with the first product code, in steps 2 and 3 of M0:

- The random test of the trial runs in layer 1 (0004) on every check, with lost requests, lost answers, repeats and wrong clocks. It includes the variants with a rule removed, which must fail.
- A test kills the server and a client during an exchange and compares every device afterwards.
- A test sends an amount above 2^53 through a full exchange.
- A test moves a filled local shop to connected mode and compares every balance and count.
- A test applies stored operations of every released version.
- A test sends an operation from a newer version and proves that selling continues and the message appears.
- A test searches the log for a known passcode and for photo bytes, and fails when it finds one.

## Revisit when

- A new device of a real shop needs more than five minutes to join.
- The random test, or a pilot shop, finds devices that differ, and the cause is the design and not a slip.
- Two or more people must edit the same long text at the same moment.
