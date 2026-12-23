# S-NNN Slice name

- Status: draft | ready | in_progress | verified | superseded
- Approved: (the date, filled in when the owner approves the spec)
- Milestone: M<n>
- Delivers: F-XXX-000, F-XXX-000
- Depends on: slices (S-NNN), decision records (NNNN), constraints (C-NN)
- Open questions touched: Q-NN, with the working assumption this spec builds on
- Branch: feat/s-NNN-short-name

## Goal

Two or three sentences: who in the shop gets what, and why it matters to them.

## In scope

The behaviours this slice delivers, as a list.

## Out of scope

What a reader might expect here and will not get, and where it will come from (a later slice, a later phase).

## User stories

Each story can be tested on its own.

1. As a <role>, I can <do something> so that <result>.

## Business rules

Numbered, each stated so it can be checked. Include amounts, currencies, rounding, permissions and limits. Cite the home of a rule that already exists instead of restating it.

- BR-1 ...

## Data

The records and fields this slice creates or changes, in the glossary's terms. No schema code. Say for each record whether it is insert-only or mutable, and for a mutable one what happens when two devices change it while offline.

## Screens and states

For each screen: what it shows, the Arabic strings exactly as the user sees them, and its empty, loading, error and offline states. Note anything direction-sensitive (numbers, IMEI, phone numbers, mixed Arabic and Latin text).

## Edge cases

Power cut in the middle of the action; no connection; the same record changed on two devices; duplicate IMEI; partial payment; permission denied; a rate change during an open invoice; and whatever is specific to this slice.

## Acceptance checks

Numbered. Each is a Given / When / Then that maps to an automated test or to a scripted manual step with an observable result. This section is frozen once the status is `ready`.

- AC-1 Given ... when ... then ...

## Assumptions and clarifications

Working assumptions, and anything not yet pinned down written as `[NEEDS CLARIFICATION: question]`. None of these markers may remain when the status becomes `ready`.

## Definition of done

- Every acceptance check passes, with evidence in the "Verification record" below: the command and its output, or a screenshot.
- `node scripts/verify.mjs` passes.
- The `spec-reviewer` subagent reviewed the change against this file, and each finding was fixed or answered.
- `docs/progress/feature-status.json`, `docs/progress/STATUS.md` and `docs/progress/log.md` are updated.
- Durable rules settled here are written to their home (module file, `GLOSSARY.md`, a decision record).
- The work is committed on the slice's branch and a pull request is open.

## Verification record

Filled in at close, one entry per acceptance check: the date, the command that was run and the relevant lines of its output, or the path of a screenshot under `docs/specs/evidence/S-NNN/`. A check that was not run is listed as not run, with the reason.

- AC-1: ...

## As-built notes

Filled in at close: what differs from the spec and why, follow-ups, and which rules were promoted where.
