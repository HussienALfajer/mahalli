---
name: close-slice
description: Verify and close a built slice of Mahalli. Runs every acceptance check with evidence, has the spec-reviewer subagent review the change, updates the status files and promotes durable rules, then commits and opens a pull request. Use when the implementation of a slice is believed complete.
argument-hint: "[S-NNN]"
---

# Close a slice

Slice: $ARGUMENTS (if empty, the slice named under "Now" in `docs/progress/STATUS.md`).

Closing is where "it looks finished" is replaced by evidence. Each step produces something the owner can read. The order matters, so follow it.

1. **Run every acceptance check** of the spec, and the whole test suite, not just the tests of this slice: new features often break old ones. Record each check in the spec's "Verification record": the command and the relevant lines of its output, or a screenshot of the Arabic screen saved under `docs/specs/evidence/S-NNN/`. A check that cannot be run is recorded as not run, with the reason. Two results are always part of the record (decision 0004): the output of `node scripts/e2e.mjs`, and an image of the release build in use on Windows and one on Android, opened and judged. **Without all three the slice is not closed.**
2. **Check that the acceptance tests were not weakened.** Compare the tests with the commit in which they were first written, and read what the slice added to `fewer` in `scripts/test-count.json`. A changed assertion needs a reason the owner accepted.
3. **Review with fresh eyes.** Start the `spec-reviewer` subagent with the spec path and the list of changed files (`git diff --name-only main...HEAD`). Treat each finding as a claim to check: fix the real ones, and write down why you dropped the others. If the fixes were substantial, run the affected checks again.
4. **Run `node scripts/verify.mjs`.**
5. **Update the records.**
   - `docs/progress/feature-status.json`: a feature whose every acceptance check passed with evidence becomes `verified`, with the date (YYYY-MM-DD) and, as evidence, the path of the spec and the numbers of its checks. A feature that is built but has an unrun or failing check stays `implemented`.
   - The spec: status `verified` only if every check passed, and "As-built notes" filled in with what differs from the spec and why.
   - Durable rules the slice settled go to their home: "Domain details" in the module file, `GLOSSARY.md`, or a decision record.
   - `docs/progress/STATUS.md` rewritten for the new position, and a new entry at the top of `docs/progress/log.md`: what was done, how it was verified, what was tried and rejected, what comes next.
6. **Commit on the slice's branch, push, and open a pull request** whose description lists the features delivered, summarises the result of each acceptance check with a pointer to the "Verification record", and names anything not verified. Then merge it by the rule in CLAUDE.md, "Git", without asking. If there is no remote repository yet, stop after the commit and say so; the evidence is already in the spec file.

Report to the owner in Arabic: what now works and how it was seen working; each check that failed or was not run; the reviewer's findings and what was done with each; what is still weak; and the next step, with the model and effort to run it at (CLAUDE.md, "Model and effort").

If a check fails and cannot be fixed in this session, do not close the slice: leave the features at `implemented`, record the failure in STATUS under "Known problems", and say so plainly.
