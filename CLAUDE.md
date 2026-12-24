# Mahalli (محلّي)

<!-- Maintainer notes: keep this file under 200 lines (scripts/verify.mjs checks it). Add a line only when
     Claude repeats a mistake a second time or a decision is not discoverable from the repository; move
     procedures into .claude/skills/ and topic rules into .claude/rules/. Run `/doctor prompt-audit` after
     each model upgrade. The reasoning behind this setup is in docs/decisions/0001-*.md. -->

Mahalli is an offline-first management system for small and medium mobile phone shops in Syria: Arabic, right-to-left, a full Android client, a Windows client and a self-hostable sync server. One owner builds it, almost entirely through Claude Code.

## Current state

- The walking skeleton exists: the thinnest path through every layer, with one trial record. On it stands S-001: staff, sign-in, permissions and the frame of the application. Decided: one Flutter codebase for both clients (0003), four test layers (0004), one application with a local and a connected mode and per-shop feature switches (0005), an encrypted SQLite database through Drift (0006), whole numbers for money (0007), device-made identifiers and one numbering series per device (0008), sync by exchanging a log of operations (0009), a Dart server with one encrypted SQLite file per shop (0010), sign-in by PIN and devices that join by code (0011), Arabic strings, font and digits (0012), the design system: black and white, colour for status only (0014, which replaced 0013), five feature switches and a core (0015), navigation and the home screen (0016). The rest of the stack is not chosen: do not pick a framework or add a dependency outside a decision session. The decisions to make are listed in `docs/decisions/README.md`.
- The code: `packages/rules` (money, dates, reading and writing values; no toolkit, no files), `packages/sync` (operations, clocks, the encrypted file, the exchange format), `packages/data` (a device's database, sign-in, sync), `apps/server`, `apps/client` (`lib/src/design/` holds the components, `lib/src/screens/` the screens, `lib/src/l10n/app_ar.arb` every Arabic string).
- The current position and next step are in `docs/progress/STATUS.md`.

## Commands

- Repository check, run before saying work is done: `node scripts/verify.mjs`. It runs format, analysis, every test and the builds, in about two minutes; `--quick` leaves those out. After adding or removing tests: `node scripts/test-count.mjs`.
- Feature counts by module, phase and status: `node scripts/catalogue.mjs stats`
- Features of one module: `node scripts/catalogue.mjs list REP` (any module code)
- Self-test of the git guard hook: `node .claude/hooks/guard-git.mjs --self-test`. In a live session a command that contains `mahalli-hook-selftest` must be blocked.
- After cloning, and after `flutter clean`: `node scripts/setup.mjs`. It places the stored SQLite libraries and fetches the packages.
- Tests of one package, from its folder: `dart test -j 6` in `packages/*` and `apps/server`, `flutter test` in `apps/client`; lint: `dart analyze .`.
- The journey on Windows, an Android emulator and a real server together: `node scripts/e2e.mjs`. It takes minutes; run it when closing a slice.
- After a change to `docs/design/tokens.json`: `node scripts/tokens.mjs`.
- Release builds, from `apps/client`: `flutter build windows --release` and `flutter build apk --release --split-per-abi`. Not with `--no-pub`: after a journey it leaves the test plugin registered and the Android build fails.
- A new look of a screen: `flutter test --update-goldens` in `apps/client`, then open every changed image under `test/approved/` and judge it. Never run it to make a failing test pass.
- Server: `dart run mahalli_server:server` in `apps/server` prints its usage.

Use the Flutter pinned in `.fvmrc`, which is not the one on this machine's PATH: `~/fvm/versions/<version>/bin`. The scripts find it by themselves. They need Node.js 20 or later.

## Language

- Everything stored in the repository is English: documents, code, identifiers, comments, commit messages, pull requests.
- Everything the product shows a user is Arabic. Quote Arabic interface strings exactly from the spec or `GLOSSARY.md`; never transliterate.
- Talk to the owner in Arabic.
- `docs/research/` holds the Arabic research reports as approved. They are evidence, not instructions, and are never edited. `reports/` and `research_notes/` are the Arabic working files behind them; the same holds.

## Scope rules

- The approved scope is 18 modules and 179 features in `docs/product/modules/`. A feature row (text, phase, differentiator, evidence, note) changes only with the owner's explicit approval; then run `node scripts/catalogue.mjs lock`. Never run `lock` to make a failing check pass.
- Build what the feature rows and the slice spec say. An idea outside them goes in the report to the owner, not into the code.
- Evidence grade `field` means no source confirmed the feature. Build everything the row says, in its simplest form and with its variable parts as data, so that field feedback changes it cheaply. Building less than the row is a scope change.
- An open question (`docs/product/open-questions.md`) has a working assumption: build on it, cite the Q number in the spec, and keep the choice cheap to reverse. Only the owner changes a question's status or assumption.
- Syria constraints C-01 to C-09 (`docs/product/constraints.md`) are binding design decisions.
- An accepted decision record is binding. If one blocks the task or looks wrong, stop and propose a superseding record; do not work around it.

## Product invariants

These hold in every module. Details and sources are in `docs/architecture/drivers.md`.

- Offline first: every sale, stock, repair and debt operation works with no connection, and the local database is the source of truth for the interface.
- Cost and base price are stored in USD. Customers see SYP only by default. The exchange rate comes from the owner's dated rate table and is frozen on each invoice line; a later rate change never rewrites history.
- Money never passes through a binary floating-point type. Amounts in different currencies are never added.
- Nothing is silently deleted or edited: a cancellation is a reversal entry, an issued invoice is reversed by a credit note, and the audit log is append-only.
- Every device unit is tracked by IMEI (two per device, 15 digits, Luhn check), with a duplicate guard.
- Every record carries a branch identifier from release 1.
- Operators, e-wallets, fees, taxes and currency rules are editable data with effective dates, never code.
- The system works without any foreign service. A device passcode is encrypted, hidden on printouts and deleted when the ticket closes.

## How work is done

- Work that delivers features goes through a slice spec in `docs/specs/`. A bug fix or a small correction needs no spec, but needs a check that fails before the change and passes after it.
- The acceptance checks of a spec with status `ready` are read-only while implementing. If one is wrong, stop and tell the owner.
- A feature is `verified` only when every acceptance check of its slice was run in this session and the evidence (command and output, or screenshot) is recorded in the spec's "Verification record". Until then it is at most `implemented`.
- In `docs/progress/feature-status.json` change only `status`, `slice` and `verified`; entries are added and removed only by `catalogue.mjs lock`. It is the only record of delivery state. Who sets which status is in `docs/specs/README.md`.
- When a slice settles a durable rule, write it to its home in the same change: the module file ("Domain details"), `GLOSSARY.md`, or a decision record.
- When reporting, say what was run and show the output; name anything that could not be run or checked.

Procedures: `/start-session` at the start of a working session, `/write-spec` to turn the next slice into a spec, `/close-slice` to verify and close one.

## Model and effort

Every report that names a next step ends with the model and the effort level to run that step at, and one clause saying why. The owner asked for this on 2026-12-23 as a standing rule. It covers the reports of the three procedures, the first item of "Next" in `docs/progress/STATUS.md`, and the brief of any session proposed to the owner.

| Next step | Model and effort |
|---|---|
| A scoped feature slice: a screen, a form, a report, a receipt | Opus 5.6 at `medium` |
| Money and the two currencies, debts, IMEI states, sync and conflicts, migrations, a bug in existing code | Opus 5.6 at `high` |
| A technology or design decision session, writing a slice spec, closing a slice | Opus 5.6 at `high` |
| A bug that resists reproduction, or a long run left unattended | Opus 5.6 at `xhigh` |
| Work where Opus 5.6 at `xhigh` has already fallen short | Fable 5.2 at `high` |
| A wide mechanical edit: a rename, moving interface strings | Sonnet 5.6 at `medium` |
| A small correction, a question, a status check | The current model at `low` |

Opus 5.6 is the default. Fable 5.2 costs twice as much per token: name it only for its row, and say what fell short. When a step fits two rows, take the higher effort. The evidence behind the table is in `docs/research/claude-code-practices-report.ar.md`; when experience on this project contradicts a row, propose the change to the owner.

## Git

- Never commit on `main`. Work on a branch named `feat/s-NNN-short-name`, `fix/short-name` or `chore/short-name`. A branch the app creates for a worktree session keeps the name the app gave it. A hook blocks commits on `main` and force pushes.
- Stage only the files you changed. Never commit a secret, a signing key, a database dump or real customer data.
- When a task is complete, commit, push the branch, open a pull request and merge it at once, without asking (the owner's standing rule since 2026-12-23): `gh pr merge <number> --merge --delete-branch`, then update the local `main`. Merge only when `node scripts/verify.mjs` passes on that commit and no check on the pull request is failing or still running; otherwise fix the cause first. The remote is `origin` on GitHub.
- Start new work from an up-to-date `main`. If an earlier branch is not merged yet, the newest status and records live on it: find out why, and merge it by the rule above when its work is complete; when it is not, tell the owner before starting anything else.
- Git is the undo. Commit at every passing check; checkpoints do not cover changes made by shell commands or subagents.

## Where things are

Read a file when its condition applies; do not load them all.

| File | Read it when |
|---|---|
| `docs/progress/STATUS.md` | Starting any session |
| `docs/progress/log.md` | You need what earlier sessions tried, decided or rejected |
| `docs/roadmap/roadmap.md` | Choosing the next slice; checking which release a feature belongs to |
| `docs/product/brief.md` | You need the product's purpose, principles or what is out of scope |
| `docs/product/modules.md` | Finding which module file covers a topic |
| `docs/product/modules/` | Working on a feature: its row, the domain details and the evidence |
| `docs/product/constraints.md` | Touching prices, currency display, invoices, tax, operators, e-wallets, licensing or hosting |
| `docs/product/open-questions.md` | A feature is graded `field`, or a spec cites a Q number |
| `docs/product/competitors.md` | Deciding where a feature must be better than what exists |
| `GLOSSARY.md` | Before naming anything or writing interface text |
| `docs/architecture/drivers.md` | Before any technology choice, and before designing storage of money, stock, history or sync |
| `docs/design/README.md` | Building or reviewing anything a person sees |
| `docs/decisions/README.md` | Before any technology or design choice |
| `docs/specs/README.md` | Writing or building from a slice spec |
| `docs/research/README.md` | You need the original Arabic evidence behind a feature or a practice |

## Compact instructions

When summarising this conversation, keep: the slice ID and its spec path, which acceptance checks pass and which are open with their evidence, the branch name, decisions the owner made in this session, and anything the owner asked not to do.
