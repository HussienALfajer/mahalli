# Status

The first file a session reads. It is overwritten at the end of every session that changes the position, and stays under 60 lines. History goes in `docs/progress/log.md`.

- Updated: 2026-12-23
- Milestone: M0 Foundations (see `docs/roadmap/roadmap.md`)
- Product code: none yet. Decided: Flutter for both clients (0003), four test layers (0004), two modes and per-shop feature switches (0005), an encrypted SQLite database through Drift (0006), whole numbers for money (0007), device-made identifiers with one numbering series per device (0008), sync by exchanging a log of operations (0009), a Dart server with one encrypted file per shop (0010), sign-in by PIN and work devices that join by code (0011), Arabic, font and digits (0012), the first part of the design system (0013). Every decision the walking skeleton needs is made; the rest of the stack is not chosen.
- Features: 0 of 179 verified; 0 of 112 in release 1 (`node scripts/catalogue.mjs stats`)
- Last verified slice: none
- Repository check: `node scripts/verify.mjs` passes

## Now

Step 1 of M0 (technology decisions) is finished: every decision that has to come before the walking skeleton has an accepted record. The look of the product is in `docs/design/README.md`.

Project setup is finished: the approved scope, constraints, open questions, roadmap, engineering invariants and Claude Code configuration are written. The repository is public on GitHub as `origin` (https://github.com/HussienALfajer/mahalli); `main` is its default branch and holds everything written so far. New work starts from an up-to-date `main` on its own branch and reaches `main` through a pull request.

## Next

1. Build the walking skeleton described under step 2 of M0 in the roadmap, together with the "Confirmation" parts of 0003 to 0013 that name it. First install the current stable Flutter (3.50 when 0003 was written) in its own folder, apart from the 3.41.2 that the owner's other projects use, and pin it in the repository. Run it on Opus 5.6 at `high`: it is the first code for money, the encrypted database, sign-in and sync.
2. Step 3 of M0: build, lint, tests and continuous integration inside `scripts/verify.mjs`.
3. Before M1, two decisions with the owner: the list of feature switches (D-15, first part), then navigation and the home screen (D-16), chosen from drawn samples. Run them on Opus 5.6 at `high`.

## Waiting on the owner

- A read of `docs/product/open-questions.md`: confirm or change the working assumptions, especially Q-02 (SYP circular), Q-03 (top-up business model), Q-11 (product name availability), Q-12 (intended competitor) and Q-13 (wording ambiguities).
- A ruling on each row of "Tensions inside the approved scope" in the roadmap, when its slice comes up; and a yes or a change to the build order M0 to M7, which now has a first pilot shop after M3.
- A real low-end Android phone (2 to 3 GB of memory) for the gate in 0003, before M1; a thermal printer and a USB scanner before M2; one friendly shop for the first pilot after M3.
- How the APK is distributed once Google extends developer verification worldwide from 2027 (see "Consequences" in 0003): in whose name, and from which country, the developer account is verified. It affects F-LIC-002 and D-11; it does not block M0.
- Whether a Syrian tax rule accepts several numbering series in one shop (0008). Ask it together with Q-09; until then each device has its own series.
- Before the first connected shop: where the server is hosted, and the plain Arabic text that tells a shop that the owner of Mahalli is technically able to open its data (0010).
- Decision records 0001 and 0002: read them and confirm, or say what to change (a change is a new record that supersedes the old one).
- Photos of receipts from three or four Syrian shops: they show which digits people expect (0012) and help D-09.
- Field interviews with shop owners (Q-05); they do not block M0.

## Known problems

- The server program was seen running on Windows only. It has to be built on Linux itself, not from this computer (0010); the first build of the walking skeleton checks it.
- `docs/research/README.md` says the reports are kept exactly as delivered. The copy of the practices report carries one section added during setup, which the table row in the same file says. The folder is protected by a deny rule, so a session cannot reword the sentence; the owner can, or can leave it.
- The Stop hook was tested by running its script, not yet seen firing at the end of a live turn. If a session ends a reply while `node scripts/verify.mjs --quick` fails and nothing objects, the hook is not loaded: say so.
