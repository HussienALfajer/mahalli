---
paths:
  - "packages/**"
  - "apps/server/**"
---

# Business rules, storage, sync and the server

What each package may know is part of the design (decisions 0003, 0009, 0010). `scripts/source-rules.mjs` holds most of it; the reasons are here.

- `packages/rules` computes: money, rates, dates, reading and writing values. No toolkit, no files, no database, no floating point. Whatever can be decided without storage belongs here, because it is the cheapest place to test.
- `packages/sync` is what devices and the server share. A change to the form of an operation or an exchange must be readable by a device that was not updated: add, never rename or reuse, and test with a message in the old form.
- `packages/data` is the only package that writes a device's database. One save is one transaction and one operation. A new kind of record says in its test what happens when two devices change it while offline.
- `apps/server` orders and passes on operations. It never looks inside one, and takes the shop from the device's token only.
- The table definitions are in `packages/data/lib/src/schema.drift`. After a change there, run `dart run build_runner build` in `packages/data`, then `dart format --page-width 80 lib/src/database.g.dart`. From the first version a customer installs, a schema change is a numbered migration with a test from every released version.
- Tests run against the real encrypted SQLite and, for sync, the real server; neither is replaced by a stand-in. A test that kills or starts programs builds them first with `Program.build` and stands in a file of its own, so that it runs next to the others.
- Money and sync get property tests beside the worked examples. A rule that protects data also gets a test in which the rule is removed and the failure shows.
