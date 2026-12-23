# 0006 SQLite through Drift, with the whole file encrypted

- Status: accepted
- Date: 2026-12-23
- Decides: D-02
- Accepted by: the owner, on 2026-12-23 (chose full encryption with a recovery password, and asked the session to adopt what fits mobile phone shops best)

## Context

Every sale, stock, repair and debt operation runs on a database inside the device (F-OFF-001), saves are atomic (F-OFF-003), and in local mode that file is the only copy of the shop's data (0005). Power cuts are normal (C-08). `docs/architecture/drivers.md` asks for insert-only money, stock and audit records at the storage level, numbered forward-only migrations, and personal data encrypted at rest. The file holds profits, debts, customers' names and images of identity documents.

The clients are Flutter on Android 7.0 and later and on Windows 10 (0003), and the first test layer runs against the real engine without a window (0004).

## Options considered

- **A. SQLite through [Drift](https://drift.simonbinder.eu/), with an encrypting build of SQLite.** Tables and queries are checked when the code is built, changes reach the screen as they happen, and it carries [tools that test migrations](https://drift.simonbinder.eu/migrations/tests/). It is plain Dart, so the business rules stay free of the interface toolkit (0003). The same SQLite version ships on every device.
- **B. SQLite through sqflite.** Uses the SQLite inside the phone, whose version [depends on the Android release: 3.9 on Android 7, 3.32 on Android 12](https://developer.android.com/reference/android/database/sqlite/package-summary). [Strict tables need 3.37](https://www.sqlite.org/stricttables.html). The storage rules would differ from phone to phone.
- **C. SQLite with hand-written SQL only.** One dependency less. No checked queries and no migration tooling; both would be written here.
- **D. An object database (Isar, ObjectBox, Realm).** Fast and short to write. Isar's [last stable release is from April 2023](https://pub.dev/packages/isar/versions), Realm's makers [announced its deprecation](https://pub.dev/packages/realm), and for ObjectBox one search found no documentation of triggers or of encryption at rest. None was tried.

Encryption, for option A:

- **Whole file.** Nothing in a stolen or copied file can be read.
- **Sensitive fields only.** Simpler key handling, but profits, debts and names stay readable to anyone who copies the file.
- **None, relying on the system.** Android [requires its own encryption only on devices launched with Android 10 or later](https://source.android.com/docs/security/features/encryption/file-based), and a shop computer cannot be assumed to have any.

### Trial in throwaway code

Outside this repository; no code from it is kept. The migration test used Drift 2.36.0; the other rows used the SQLite package under it, with the SQLite3 Multiple Ciphers build.

| Tried | Seen |
|---|---|
| The same test inside the Windows application and inside the Android emulator, with the key in the system key store | Passed on both. One sale of six rows: 2.3 ms and 2.8 ms |
| Reading the file without the key, or with a wrong one | Refused; no customer name visible in the bytes |
| Cost of encryption on this computer, one run each | Sale 2.1 ms plain, 2.2 ms encrypted; finding one invoice 19 µs against 32 µs |
| Killing the program 12 times while it wrote | 4,236 documents, none incomplete, no gap in the numbers, integrity check clean |
| Adding a column to an insert-only table that held 500 rows | Count, total and guards unchanged; a forgotten migration step made the test fail |
| Copying the encrypted database with `VACUUM INTO` | The copy is encrypted with the same key |
| `UPDATE` and `DELETE` on an insert-only table | Refused |
| **`INSERT OR REPLACE` on the same table** | **Rewrote the row with no error.** SQLite [fires delete triggers for it only when recursive triggers are on](https://www.sqlite.org/lang_conflict.html), and they are off by default. With them on it was refused |

The first Android build failed because the connection dropped while the build was downloading the database library from GitHub; the second attempt passed. A build was then run against a stored copy of the library instead of GitHub: it worked, and a damaged copy was refused.

### Available from Syria, and verifiable here

All options come from pub.dev, reported as reachable (0003). Option A also [downloads its library at build time and checks its hash](https://pub.dev/documentation/sqlite3/latest/topics/hook-topic.html), and it does so from the GitHub address that the volunteer tracker reports as [timing out from Syria](https://unblocksyria.com/en/services/github) (November 2026; the rest of GitHub is reported to work). A stored copy removes that dependency, as the trial showed. Nothing was tested from inside Syria, and the finished product downloads nothing.

Option A was seen working here on both platforms and without a window.

## Decision

We will use SQLite through Drift, bundled with the application, and encrypt the whole file with SQLite3 Multiple Ciphers. It is the only option that was seen to enforce our storage rules identically on both platforms.

1. **One way to open the database.** A single function sets the key, `journal_mode=WAL`, `synchronous=FULL`, `foreign_keys=ON` and `recursive_triggers=ON`, and stops if the encrypting build is not the one loaded. No other code opens the file.
2. **Every table is strict**, so text or a fraction in a money column is an error.
3. **Insert-only tables** (money, stock movement, audit, issued documents) have triggers that refuse update and delete. A new insert-only table without them fails a test.
4. **The key** is random, made on the device, and kept in the system key store (Android Keystore, Windows data protection).
5. **A recovery password.** The owner sets it when the shop is created. A second copy of the key, locked with that password, is kept beside the database, so the file can still be opened after the key store is lost. D-12 settles its form and builds it; it must work before the first shop uses real data.
6. **Migrations** are numbered and forward-only. The schema of each released version is stored in the repository, and an encrypted copy is taken before a migration runs. An insert-only table only gains columns; old rows are not filled in afterwards.

7. **The library files are stored** where a build can reach them without GitHub: about 2 MB for each platform and processor.

`synchronous=FULL` is slower than the usual setting and is chosen because [the usual one can lose the last sales in a power cut](https://www.sqlite.org/pragma.html#pragma_synchronous).

## Consequences

- An owner who loses both the device's key and the recovery password loses the file. Only a backup brings the data back. The screen that asks for the password has to say so plainly.
- Creating a shop gains one step.
- Whoever knows the key can change anything, triggers included. The guards stop mistakes in our code and curious users, not an expert who controls the device.
- Ordinary SQLite viewers cannot open the file. A development tool that opens it with the key is needed for diagnosis.
- Android's automatic cloud backup must be switched off for the application: it [restores data without the key that opens it](https://pub.dev/packages/flutter_secure_storage).
- Every update of the SQLite package means refreshing the stored library files.
- Drift and the SQLite package live under one developer's account. The data stays in an ordinary SQLite file, so leaving them means rewriting queries, not converting shops' data.
- Not settled here: where photos are stored and how they sync (added to D-03), and separate protection of the device passcode (D-07).
- Not proven: speed on a cheap phone, and a real power cut. Killing a program is not cutting its power.

## Confirmation

Built with the first product code, in steps 2 and 3 of M0:

- A test tries update, delete and `INSERT OR REPLACE`, the last through every unique key, on every insert-only table, and fails if one succeeds.
- A test reads the schema and fails when a table is not strict or an insert-only table has no guard.
- A test opens the file without the key and searches its bytes for a known name.
- A migration test runs from every released version with money and ledger rows, and compares counts and totals.
- A test kills the program during saves and checks for incomplete documents.
- A search in `scripts/verify.mjs` fails when code outside the single function opens a database.
- The build takes the library from the stored copy, and fails when it is missing instead of going to GitHub.

## Revisit when

- The low-end phone gate of 0003 shows that saving a sale takes longer than a tenth of a second.
- Drift or the SQLite package stops working with a current Flutter version for more than one release.
- D-03 chooses a sync product that brings its own local storage.
