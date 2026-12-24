# Status

The first file a session reads. It is overwritten at the end of every session that changes the position, and stays under 60 lines. History goes in `docs/progress/log.md`.

- Updated: 2026-12-24
- Milestone: M1 Platform base, one slice of it verified (see `docs/roadmap/roadmap.md`)
- Slice: S-002 (the exchange rate and the currency engine), spec `docs/specs/S-002-exchange-rate.md`, status `draft`, branch `feat/s-002-exchange-rate`. Nothing of it is built
- Product code: five roles with twelve permissions for each employee, the temporary PIN, automatic sign-out, the feature switches in the database, the side menu on Windows and the bar on a phone, الرئيسية and الإعدادات; and the trial record of the walking skeleton, now under الإعدادات. Decided: 0003 to 0012 and 0014 to 0017 (`docs/decisions/README.md`); the rest of the stack is not chosen.
- Features: 3 of 179 verified; 3 of 112 in release 1 (`node scripts/catalogue.mjs stats`)
- Last verified slice: S-001, 2026-12-24
- Repository check: `node scripts/verify.mjs` passes

## Now

S-002 is specified and waits for the owner's approval. It delivers F-CSH-002 to F-CSH-004 and the calculation of F-CSH-001; that feature is completed with the first invoice in M3, by the owner's decision of 2026-12-24.

S-001 is finished. An owner adds employees without a connection, gives each a role and permissions, and each signs in with a PIN that only they know. Nothing of a sale, a cash box or a repair exists, so most permissions have nothing to forbid yet; the slice that builds an action checks its permission (BR-10 of S-001).

- **The low-end phone gate of 0003 is postponed, not passed** (0017). It was measured on a Galaxy A56 only: everything within the limits, the PIN check with the least room (209 ms, limit 1 s). No slice of M2 starts before it ran on a phone with 2 to 3 GB of memory.
- `node scripts/verify.mjs` runs format, analysis, 323 tests and the builds of the server, Windows and Android, in about two minutes. The same script runs on GitHub for every pull request.
- `node scripts/e2e.mjs` is the journey (layer 3). It starts an emulator of its own, because it switches the network of the device off and on.

## Next

1. **Build S-002** from `docs/specs/S-002-exchange-rate.md` on its branch, in a new session, once the owner has approved it. Opus 5.6 at `high`: money in two currencies, a migration and sync.

## Waiting on the owner

- **The approval of the spec S-002.** Points 9 to 15 under its "Assumptions and clarifications" are the session's choices, not the owner's.
- A read of `docs/product/open-questions.md`: confirm or change the working assumptions, especially Q-02 (SYP circular), Q-03 (top-up business model), Q-11 (product name availability), Q-12 (intended competitor) and Q-13 (wording ambiguities).
- A ruling on each row of "Tensions inside the approved scope" in the roadmap, when its slice comes up; and a yes or a change to the build order M0 to M7, which now has a first pilot shop after M3.
- **A real low-end Android phone (2 to 3 GB of memory)** for the gate of 0003, before M2 (0017); a thermal printer and a USB scanner before M2; one friendly shop for the first pilot after M3.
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
- `node scripts/e2e.mjs` stands still when its Windows window is minimised: the application then draws nothing. Leave the window alone while it runs. Seen again on 2026-12-24: it went on as soon as the window was back.
- The server is built and tested on Linux by GitHub only; it was never hosted, and HTTPS is untested.
- Not in the skeleton and needed before a real shop: a way back in when the owner forgets the PIN (with D-12, before M3), a screen to remove a work device (the data layer does it), a notice on the first device when another one has joined, the application's own icon, and a release key (the release APK is signed with the debug key until D-14).
- Nothing on GitHub forces a pull request to wait for its checks: `main` has no branch protection. A session holds to the rule in `CLAUDE.md`, "Git".
- Two copies of the Windows application opened at the same time were not tried.
- `docs/research/README.md` says the reports are kept exactly as delivered. The copy of the practices report carries one section added during setup, which the table row in the same file says. The folder is protected by a deny rule, so a session cannot reword the sentence; the owner can, or can leave it.
- The Stop hook was tested by running its script, not yet seen firing at the end of a live turn. If a session ends a reply while `node scripts/verify.mjs --quick` fails and nothing objects, the hook is not loaded: say so.
