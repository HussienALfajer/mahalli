# 0010 A Dart server with one encrypted SQLite file per shop

- Status: accepted
- Date: 2026-12-23
- Decides: D-04, the part needed before the walking skeleton. Hosting, server backups and monitoring stay open and are due before the first connected shop
- Accepted by: the owner, on 2026-12-23 (also chose that the shops' data is encrypted with keys held by the owner of Mahalli)

## Context

The server receives operations, orders them and passes them on (0009). It never calculates a price. It must be self-hostable without a foreign service (C-09, F-LIC-004), keep many shops strictly apart (0005), and later carry the control panel (F-LIC-011). One owner runs it, so what needs no attention is worth more than what scales far.

The load is small: a busy shop produces some hundreds of operations a day from a handful of devices.

## Options considered

Language:

- **A. Dart**, with [shelf](https://pub.dev/packages/shelf), published by the Dart team. The operation format, the clock rules and the storage code are written and tested once for both sides, and the same code can later run as the hub inside a shop (F-OFF-006). Fewer server libraries and fewer people who know it.
- **B. TypeScript on Node.js.** The largest choice of libraries. The operation format is written twice, its whole numbers are inexact above 2^53, and it cannot run inside our application as a hub.
- **C. Go, C# or Kotlin.** Proven on servers. A second language, and the format written twice.

Database:

- **D. PostgreSQL, all shops in shared tables**, kept apart by [row security](https://www.postgresql.org/docs/current/ddl-rowsecurity.html). The usual choice; many writers at once and several server machines. A service to install, update and tune, and separation depends on every connection being set correctly.
- **E. One SQLite file per shop.** SQLite's own guidance names [one database per user as a way to serve many users](https://www.sqlite.org/whentouse.html). Separation is a file boundary. One writer at a time per shop, and one machine per file.

How they do on the two standing criteria: pub.dev is [reported available from Syria, npm partly](https://unblocksyria.com/en/services/npm) (both November 2026); nothing was tested from inside Syria. A with E ran here with no installation; D was tried on a separate throwaway instance.

### Trial in throwaway code

| Tried | Seen |
|---|---|
| A with E: one program and one library file | 9 MB, nothing else to install |
| Two shops at once while the server was killed 91 times | Nothing lost, nothing mixed |
| 302 shops open at the same time | 97 MB of memory |
| One sale sent and stored safely, on this computer | 6 ms |
| A shop's file opened without its key, or with another shop's key | Refused |
| D: two devices save at once, and a reader continues from the last number it saw | **One of two rows was never read.** Numbers are given before the save finishes. It can be avoided, but nothing warns about it |
| D: reading as the role that owns the table | All shops visible, with row security on |
| Building the Linux program on this Windows computer | Not possible: the [documented way](https://dart.dev/tools/dart-compile) refuses packages that bring their own library, as our SQLite package does |

## Decision

We will use options A and E: the least to install and to look after, and the strictest separation.

1. **One program**, written in Dart, in the same repository as the clients. It shares a package with them that holds the operation format, the clock rules and the log.
2. **One file per shop**, opened by one function that takes the shop from the verified identity of the device, never from the content of a request. No query names a shop.
3. **A separate small file for the vendor**: shops, devices, series letters and enabled features. It holds no shop data.
4. **Each shop's file is encrypted with its own key**, kept apart from the files. A stolen disk or backup alone opens nothing.
5. **The server does not read what is inside an operation.** It uses only the outside: device, number, time, fingerprint. It gives each device its series letter and refuses a letter that is taken (0008).
6. SQLite settings are those of 0006. Files are on the server's own disk, because [the journal mode we use does not work over a network drive](https://www.sqlite.org/wal.html).

**Who can open a shop's data.** The owner of Mahalli holds the keys and is technically able to. In return, a shop that loses all its devices and its password gets its data back. The alternative, a key held only by the shop, was offered and not chosen: such a shop would lose everything, and could not be helped.

## Consequences

- One shop can be backed up, restored, handed over or deleted by handling one file.
- One machine carries everything. If it stops, sync stops; every shop keeps selling. Spreading shops over several machines later means moving files.
- Questions over all shops at once cannot be asked in one query. The control panel uses the vendor's file.
- A schema change of the server runs once per shop file, and may succeed for some and fail for others. The server has to refuse a file of the wrong version and say which.
- Copying a live file is not a backup. The hosting decision has to choose a method that works with encrypted files; [Litestream](https://litestream.io/)'s pages, the usual tool, do not mention them.
- The Linux program has to be built on Linux, for example on the free runners of 0004. Running it there was not seen.
- Because the server does not read operations, a web page for customers (the tracking page, phase 2) has to be published by the shop's device as its own small piece of data.
- Holding the keys makes the owner of Mahalli responsible for other people's business data. The shop has to be told in plain Arabic before it joins.
- A mode in which only the shop holds the key stays possible, because of point 5.

## Confirmation

Built with the first product code, in steps 2 and 3 of M0:

- A test sends one shop's identity with every kind of request against another shop, and is refused each time.
- A search in `scripts/verify.mjs` fails when server code outside the one function opens a database, or when the server package imports the business rules that read operations.
- A test opens a shop's file without its key and searches its bytes for a known name.
- The program is built and passes the sync tests on Linux in continuous integration, before anything is hosted.

## Revisit when

- One shop needs more writes than one file gives: sending an operation regularly waits longer than half a second at the server.
- The server must keep running while one machine is down.
- shelf or the SQLite package stops working with a current Dart version for more than one release.
