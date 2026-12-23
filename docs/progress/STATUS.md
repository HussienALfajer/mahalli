# Status

The first file a session reads. It is overwritten at the end of every session that changes the position, and stays under 60 lines. History goes in `docs/progress/log.md`.

- Updated: 2026-12-23
- Milestone: M0 Foundations (see `docs/roadmap/roadmap.md`)
- Product code: none yet. The technology stack is not chosen.
- Features: 0 of 175 verified; 0 of 108 in release 1 (`node scripts/catalogue.mjs stats`)
- Last verified slice: none
- Repository check: `node scripts/verify.mjs` passes

## Now

Project setup is finished: the approved scope, constraints, open questions, roadmap, engineering invariants and Claude Code configuration are written. The folder is a git repository: the first commit is on `main`, and the current work branch is `chore/technology-decisions`. No remote exists yet, so nothing is pushed.

## Next

1. Decide the technology stack: one decision session per group of related items in `docs/decisions/README.md`, starting with D-01 (client technology) and D-10 (testing and verification), because the others depend on them.
2. Build the walking skeleton described under M0 in the roadmap.
3. Create the remote repository when the owner says where, and push `main` first.

## Waiting on the owner

- Where the remote repository lives (GitHub account or other), and whether pull requests are merged by the owner or by Claude Code after checks pass. Until told otherwise, pull requests are left open for the owner.
- A read of `docs/product/open-questions.md`: confirm or change the working assumptions, especially Q-02 (SYP circular), Q-03 (top-up business model), Q-11 (product name availability), Q-12 (intended competitor), Q-13 (wording ambiguities) and Q-14 (digits).
- A ruling on each row of "Tensions inside the approved scope" in the roadmap, when its slice comes up, and a yes or a change to the proposed build order M0 to M7.
- Decision records 0001 and 0002: read them and confirm, or say what to change (a change is a new record that supersedes the old one).
- Field interviews with shop owners (Q-05); they do not block M0.

## Known problems

- `docs/research/README.md` says the reports are kept exactly as delivered. The copy of the practices report carries one section added during setup, which the table row in the same file says. The folder is protected by a deny rule, so a session cannot reword the sentence; the owner can, or can leave it.
- The Stop hook was tested by running its script, not yet seen firing at the end of a live turn. If a session ends a reply while `node scripts/verify.mjs --quick` fails and nothing objects, the hook is not loaded: say so.
