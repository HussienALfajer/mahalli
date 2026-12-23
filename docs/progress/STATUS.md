# Status

The first file a session reads. It is overwritten at the end of every session that changes the position, and stays under 60 lines. History goes in `docs/progress/log.md`.

- Updated: 2026-12-24
- Milestone: M1 Platform base, first slice specified; M0 is finished (see `docs/roadmap/roadmap.md`)
- Slice: S-001 staff, sign-in, permissions and the frame of the application (F-EMP-001 to F-EMP-003). Spec `docs/specs/S-001-staff-sign-in.md`, status `draft`, branch `feat/s-001-staff-sign-in`. No code of it exists
- Product code: the walking skeleton. One trial record, created on either client without a connection, reaches the other through the server; behind a PIN, in encrypted databases, with one SYP amount in the money type. No catalogue feature. Decided: 0003 to 0012, 0014, which replaced 0013, 0015 and 0016 (`docs/decisions/README.md`); the rest of the stack is not chosen.
- Features: 0 of 179 verified; 0 of 112 in release 1 (`node scripts/catalogue.mjs stats`)
- Last verified slice: none
- Repository check: `node scripts/verify.mjs` passes

## Now

The spec of S-001 is written and waits for the owner's approval. It has 25 acceptance checks and no open marker; the owner answered eight questions for it, listed at its end. It brings the menu, the bar, the home and the switches of 0015 and 0016 into the code. After it, only الرئيسية and الإعدادات are visible, because a place appears with its first real screen.

M0 is finished: every decision the skeleton needed has an accepted record, the skeleton runs on Windows, on an Android emulator and with a real server, and one command checks everything.

- `node scripts/verify.mjs` runs format, analysis, 173 tests (`packages/rules` 20, `packages/sync` 14, `packages/data` 42, `apps/server` 15, `apps/client` 82) and the builds of the server, Windows and Android. A skipped test, fewer tests without a reason, or another Flutter than the pinned one fails it.
- The same script runs on GitHub for every pull request: Windows with the approved images and the Windows release, Linux with the server, its tests and the Android release.
- `node scripts/e2e.mjs` is the journey (layer 3); images of the release builds in use (layer 4) are in `docs/specs/evidence/M0-walking-skeleton/`.

## Next

1. **The owner approves S-001**, or says what to change. Then its status becomes `ready`. Opus 5.6 at `low`: a small correction.
2. **Build S-001** in a new session, from its spec and on its branch. It waits for the gate of 0003 on a real low-end phone. Opus 5.6 at `high`: it changes what syncs, adds conflict rules and converts existing records.

## Waiting on the owner

- Approval of `docs/specs/S-001-staff-sign-in.md`.
- A read of `docs/product/open-questions.md`: confirm or change the working assumptions, especially Q-02 (SYP circular), Q-03 (top-up business model), Q-11 (product name availability), Q-12 (intended competitor) and Q-13 (wording ambiguities).
- A ruling on each row of "Tensions inside the approved scope" in the roadmap, when its slice comes up; and a yes or a change to the build order M0 to M7, which now has a first pilot shop after M3.
- A real low-end Android phone (2 to 3 GB of memory) for the gate in 0003, before M1; a thermal printer and a USB scanner before M2; one friendly shop for the first pilot after M3.
- A confirmation of `material_ui`, a package added without a decision session: Flutter 3.47 deprecated the built-in Material components that 0013 chose, and the Flutter team moved them there.
- A phone number or address for support: the messages that say "ask for help" cannot name anybody yet.
- How the APK is distributed once Google extends developer verification worldwide from 2027 (see "Consequences" in 0003): in whose name, and from which country, the developer account is verified. It affects F-LIC-002 and D-11; it does not block M0.
- Whether a Syrian tax rule accepts several numbering series in one shop (0008). Ask it together with Q-09; until then each device has its own series.
- Before the first connected shop: where the server is hosted, and the plain Arabic text that tells a shop that the owner of Mahalli is technically able to open its data (0010).
- Decision records 0001 and 0002: read them and confirm, or say what to change (a change is a new record that supersedes the old one).
- Photos of receipts from three or four Syrian shops: they show which digits people expect (0012) and help D-09.
- Field interviews with shop owners (Q-05). Two questions to add: which sections a shop would want hidden (0015), and whether one open invoice for each employee is enough in release 1 (0016; more than one is F-POS-013, release 2).

## Known problems

- When the beginning of the database file is damaged, SQLite answers as it does to a wrong key, so the application says «بيانات المحل هنا مقفلة». «البدء من جديد» then sets the file aside but deletes the key, and with it the last chance of a repair. To settle with D-12, which decides what happens to keys and backups.
- `node scripts/e2e.mjs` stands still when its Windows window is minimised: the application then draws nothing. Leave the window alone while it runs.
- The server is built and tested on Linux by GitHub only; it was never hosted, and HTTPS is untested.
- Not in the skeleton and needed before a real shop: a way back in when the owner forgets the PIN (with D-12, before M3), a screen to add staff (S-001) and one to remove a work device (the data layer does both), a notice on the first device when another one has joined, the application's own icon, and a release key (the release APK is signed with the debug key until D-14).
- Nothing on GitHub forces a pull request to wait for its checks: `main` has no branch protection. A session holds to the rule in `CLAUDE.md`, "Git".
- Two copies of the Windows application opened at the same time were not tried.
- `docs/research/README.md` says the reports are kept exactly as delivered. The copy of the practices report carries one section added during setup, which the table row in the same file says. The folder is protected by a deny rule, so a session cannot reword the sentence; the owner can, or can leave it.
- The Stop hook was tested by running its script, not yet seen firing at the end of a live turn. If a session ends a reply while `node scripts/verify.mjs --quick` fails and nothing objects, the hook is not loaded: say so.
