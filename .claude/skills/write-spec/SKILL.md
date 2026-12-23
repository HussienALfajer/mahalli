---
name: write-spec
description: Turn the next slice of Mahalli into a written spec with runnable acceptance checks, by interviewing the owner about what is not pinned down. Use when the owner wants to specify a slice or a set of features (F- IDs) before building. Writes a file in docs/specs/ and no product code.
argument-hint: "[slice name or feature IDs]"
---

# Write a slice spec

Slice to specify: $ARGUMENTS

If nothing was named, propose the next slice. Milestone M0 comes first and delivers no catalogue feature: until its exit test in `docs/roadmap/roadmap.md` is met, the next step is a decision session or the walking skeleton, not a feature slice, so say that instead of proposing one. After M0, take the first unfinished milestone in the roadmap, and inside it a small group of features that form one capability a shop person can use end to end, whose dependencies are verified and that no blocking open question holds back. Say which features and why, and let the owner confirm or choose differently.

The spec is the definition of done for a later session that starts with none of this conversation. Everything that session needs must be in the file.

## Before the interview

Read the rows and the "Domain details" of every feature involved in `docs/product/modules/`, the constraints and open questions those features cite, `GLOSSARY.md`, `docs/specs/README.md`, and the decision records that apply. Note any row in "Tensions inside the approved scope" in the roadmap that touches these features.

## Interview

Ask the owner about what the documents leave open, in Arabic, a few questions at a time, with choices to pick from where the options are known and your recommendation first. Cover what applies:

- what is in this slice and what is deliberately left for later;
- the exact flow a shop person follows, and which role may do each step;
- money: currencies, the rate used, rounding, and two or three worked examples with real numbers that the owner confirms;
- what happens with no connection, and when two devices change the same record;
- what is printed or shared, and the exact Arabic wording of labels, buttons and messages where the glossary does not settle it;
- the edge cases that worry the owner.

Do not ask what the documents already answer. Stop when you could write every acceptance check without guessing.

## Write the file

Work on the slice's branch, `feat/s-NNN-short-name`, created from an up-to-date `main`; the draft spec is its first commit and the build continues on the same branch. Create `docs/specs/S-NNN-short-name.md` from `docs/specs/_template.md` with the next free number, following the rules in `.claude/rules/specs.md`. Leave the status as `draft`. Anything still unknown is a `[NEEDS CLARIFICATION: question]` marker, not a guess.

## Finish

1. Set the features to `specified` with the slice ID in `docs/progress/feature-status.json`.
2. Rewrite `docs/progress/STATUS.md` so that "Now" names the slice, its spec file, its branch and its status, and add an entry at the top of `docs/progress/log.md`.
3. Run `node scripts/verify.mjs`.
4. Commit on the slice's branch and push it if a remote exists. The pull request is opened when the slice is closed.
5. Tell the owner in Arabic what the slice will deliver, list the open markers, and ask whether they approve the spec. When they say yes in the conversation and no marker remains, set `Status: ready`, fill in the `Approved` line with the date, and commit. Building starts in a new session from the spec file: tell the owner which model and effort to run that session at (CLAUDE.md, "Model and effort").

Write no product code in this session.
