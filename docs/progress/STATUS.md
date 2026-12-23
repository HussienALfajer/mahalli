# Status

The first file a session reads. It is overwritten at the end of every session that changes the position, and stays under 60 lines. History goes in `docs/progress/log.md`.

- Updated: 2026-12-23
- Milestone: M0 Foundations (see `docs/roadmap/roadmap.md`)
- Product code: the walking skeleton. One trial record, created on either client without a connection, reaches the other through the server; behind a PIN, in encrypted databases, with one SYP amount in the money type. No catalogue feature. Decided: 0003 to 0013 (`docs/decisions/README.md`); the rest of the stack is not chosen.
- Features: 0 of 179 verified; 0 of 112 in release 1 (`node scripts/catalogue.mjs stats`)
- Last verified slice: none
- Repository check: `node scripts/verify.mjs` passes

## Now

Steps 1 and 2 of M0 are finished: every decision the skeleton needed has an accepted record, and the skeleton runs on Windows, on an Android emulator and with a real server. The four test layers of 0004 were each exercised once:

- Layers 1 and 2: 155 tests (`packages/rules` 20, `packages/sync` 12, `packages/data` 40, `apps/server` 15, `apps/client` 68). `verify.mjs` does not run them yet.
- Layer 3: `node scripts/e2e.mjs` passes, with each platform once as the first work device and once as the one that joins.
- Layer 4: the release builds were used by hand; images in `docs/specs/evidence/M0-walking-skeleton/`.

## Next

1. Step 3 of M0, the harness: build, lint and tests inside `scripts/verify.mjs`; a check that the installed Flutter is the pinned one; a failure when a test is skipped or the number of tests falls; continuous integration, which also builds the server and runs the sync tests on Linux; the approved image of the component sheet at both densities (0013); path-scoped rules in `.claude/rules/`. Run it on Opus 5.6 at `high`: it decides what every later slice is checked by, and Linux is new ground.
2. Before M1, two decisions with the owner: the list of feature switches (D-15, first part), then navigation and the home screen (D-16), chosen from drawn samples. Run them on Opus 5.6 at `high`.

## Waiting on the owner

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
- Field interviews with shop owners (Q-05); they do not block M0.

## Known problems

- The server program was seen running on Windows only, and over plain HTTP on this computer. Linux and HTTPS are untested; Linux belongs to step 3 of M0.
- Not in the skeleton and needed before a real shop: a way back in when the owner forgets the PIN, a screen to add staff or remove a work device (the data layer does both), a notice on the first device when another one has joined, the application's own icon, and a release key (the release APK is signed with the debug key until D-14).
- Two copies of the Windows application opened at the same time were not tried.
- `docs/research/README.md` says the reports are kept exactly as delivered. The copy of the practices report carries one section added during setup, which the table row in the same file says. The folder is protected by a deny rule, so a session cannot reword the sentence; the owner can, or can leave it.
- The Stop hook was tested by running its script, not yet seen firing at the end of a live turn. If a session ends a reply while `node scripts/verify.mjs --quick` fails and nothing objects, the hook is not loaded: say so.
