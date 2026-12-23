# Status

The first file a session reads. It is overwritten at the end of every session that changes the position, and stays under 60 lines. History goes in `docs/progress/log.md`.

- Updated: 2026-12-23
- Milestone: M0 Foundations (see `docs/roadmap/roadmap.md`)
- Product code: none yet. Decided: Flutter for both clients (0003), four test layers (0004), two modes and per-shop feature switches (0005), an encrypted SQLite database through Drift (0006), whole numbers for money (0007), device-made identifiers with one numbering series per device (0008), sync by exchanging a log of operations (0009), a Dart server with one encrypted file per shop (0010). The rest of the stack is not chosen.
- Features: 0 of 179 verified; 0 of 112 in release 1 (`node scripts/catalogue.mjs stats`)
- Last verified slice: none
- Repository check: `node scripts/verify.mjs` passes

## Now

Project setup is finished: the approved scope, constraints, open questions, roadmap, engineering invariants and Claude Code configuration are written. The repository is public on GitHub as `origin` (https://github.com/HussienALfajer/mahalli); `main` is its default branch and holds everything written so far. New work starts from an up-to-date `main` on its own branch and reaches `main` through a pull request.

## Next

1. Decision session for D-07 (sign-in), D-08 (Arabic and digits) and the first part of D-13 (colours, type, basic components). Record 0009 passed two requirements to D-07; they are in its row in `docs/decisions/README.md`. Run it on Opus 5.6 at `high`: a decision session, and sign-in is hard to change later. It is the last one before product code.
2. Build the walking skeleton described under M0 in the roadmap.

## Waiting on the owner

- Whether pull requests are merged by the owner or by Claude Code after checks pass. Until told otherwise, pull requests are left open for the owner. (The owner asked a session to merge the first one, on 2026-12-23; that was one request, not a standing rule.)
- A read of `docs/product/open-questions.md`: confirm or change the working assumptions, especially Q-02 (SYP circular), Q-03 (top-up business model), Q-11 (product name availability), Q-12 (intended competitor), Q-13 (wording ambiguities) and Q-14 (digits).
- A ruling on each row of "Tensions inside the approved scope" in the roadmap, when its slice comes up; and a yes or a change to the build order M0 to M7, which now has a first pilot shop after M3.
- A real low-end Android phone (2 to 3 GB of memory) for the gate in 0003, before M1; a thermal printer and a USB scanner before M2; one friendly shop for the first pilot after M3.
- How the APK is distributed once Google extends developer verification worldwide from 2027 (see "Consequences" in 0003): in whose name, and from which country, the developer account is verified. It affects F-LIC-002 and D-11; it does not block M0.
- Whether a Syrian tax rule accepts several numbering series in one shop (0008). Ask it together with Q-09; until then each device has its own series.
- Before the first connected shop: where the server is hosted, and the plain Arabic text that tells a shop that the owner of Mahalli is technically able to open its data (0010).
- Decision records 0001 and 0002: read them and confirm, or say what to change (a change is a new record that supersedes the old one).
- Field interviews with shop owners (Q-05); they do not block M0.

## Known problems

- The server program was seen running on Windows only. It has to be built on Linux itself, not from this computer (0010); the first build of the walking skeleton checks it.
- `docs/research/README.md` says the reports are kept exactly as delivered. The copy of the practices report carries one section added during setup, which the table row in the same file says. The folder is protected by a deny rule, so a session cannot reword the sentence; the owner can, or can leave it.
- The Stop hook was tested by running its script, not yet seen firing at the end of a live turn. If a session ends a reply while `node scripts/verify.mjs --quick` fails and nothing objects, the hook is not loaded: say so.
