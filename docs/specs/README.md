# Slice specs

A slice spec is the written definition of done for one vertical slice: one user-visible capability that works end to end on both clients, offline and after sync. It is the file a build session works from and the file the reviewer checks the change against.

## When a spec is required

- Required: any work that delivers catalogue features, or changes a business rule, the data model or sync behaviour.
- Not required: a bug fix, a small interface correction, a refactor with no change in behaviour, a documentation change. A bug fix or an interface correction needs a check that fails before the change and passes after it (a failing test, a screenshot next to the expected result). A refactor needs the existing tests to pass unchanged before and after. A documentation change needs `node scripts/verify.mjs`.

## Life of a spec

1. **Draft.** Written with the `/write-spec` skill in a session with the owner: Claude interviews the owner about what is not pinned down, then writes the file from `docs/specs/_template.md`. Unknowns are written inline as `[NEEDS CLARIFICATION: question]`.
2. **Ready.** The owner approves the spec in the conversation when no clarification marker remains and the acceptance checks say what done means; the session then sets `Status: ready`, adds the approval date and commits. From here the "Acceptance checks" section is frozen: a build session does not edit, weaken, reorder or delete a check. If a check turns out to be wrong, the session stops, explains why under "Assumptions and clarifications", and asks the owner.
3. **In progress.** Built in a fresh session that starts from the spec file, not from the conversation that wrote it. That session sets the spec and its features to `in_progress` when it starts.
4. **Verified.** Closed with the `/close-slice` skill: every acceptance check run with evidence, a review by the `spec-reviewer` subagent, status files updated, "As-built notes" filled in.
5. **After that** the spec is history. Durable rules it settled are promoted to their home (module file, glossary, decision record) at close, so old specs never become a second source of truth.

## Who changes which status

The spec's status line and the feature entries in `docs/progress/feature-status.json` move together.

| When | Spec status | Feature status | Set by |
|---|---|---|---|
| The spec is written | `draft` | `specified`, with the slice ID | `/write-spec` |
| The owner approves it in the conversation | `ready` | unchanged | the session the owner is talking to |
| Building starts | `in_progress` | `in_progress` | the build session |
| A feature's code and its tests are complete | unchanged | `implemented` | the build session |
| Every acceptance check has evidence | `verified` | `verified`, with date and evidence | `/close-slice` |
| The owner postpones a feature | unchanged | `deferred` | the session the owner tells; the reason goes in the session log |
| A spec is replaced before it is built | `superseded`, naming the new spec | follows the new spec | the session that writes the replacement, with the owner's approval |

A build that stops half way leaves its features at `in_progress` or `implemented` and says so in `docs/progress/STATUS.md`; nothing moves backwards silently.

## Evidence

Evidence lives in the repository, so it exists whether or not there is a pull request. Each acceptance check gets an entry in the spec's "Verification record": the date, the command and the relevant lines of its output, or the path of a screenshot. Screenshots are saved under `docs/specs/evidence/S-NNN/`. The `verified.evidence` field of a feature points to the spec file and the check numbers; the pull request description summarises and links.

## Naming and size

- File name: `S-NNN-short-name.md`, numbered in the order slices are specified. Numbers are never reused.
- One slice, one branch, one pull request.
- A slice is small enough to review against its spec in one sitting. As a guide, 5 to 25 acceptance checks; more than that usually means two slices.

## What a good spec does

- States behaviour, not implementation: what the shop person does and sees, the business rules with their numbers, and the edge cases. Technical design belongs to the build session and the decision records.
- Quotes every Arabic interface string exactly, taken from `GLOSSARY.md` where the term exists.
- Names the full scope, including the empty, loading, error and offline states. Claude Code builds what is written and reads a request conservatively.
- Says explicitly what is out of scope.
- Makes every acceptance check something that can be run or observed, with a clear pass or fail.
