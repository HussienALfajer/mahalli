---
name: start-session
description: Orient a new working session on Mahalli. Reads the current status and recent history, runs the repository check, and reports where the project stands and what comes next. Use at the start of a session, or when the owner asks where the project is.
---

# Start a session

The goal is a short, true picture of where the project stands, before any new work begins. A session that builds on a broken or misunderstood state wastes everything after it.

1. Read `docs/progress/STATUS.md`.
2. If the folder is a git repository, look at `git status --short`, the current branch, `git log --oneline -15` and `git branch --no-merged main`. Uncommitted changes or a leftover branch from an earlier session are part of the picture: report them, do not tidy them away. An unmerged branch may hold a newer `STATUS.md` than the one you just read: read that one too (`git show <branch>:docs/progress/STATUS.md`) and say which branch the current position lives on.
3. Run `node scripts/verify.mjs`. If it fails, the first task of the session is to understand why; do not start new work on top of a failing check.
4. Run `echo mahalli-hook-selftest`. The git guard hook must block it; if the command runs, the hooks are not loaded in this session, and that goes in the report.
5. If STATUS names a slice in progress, read its spec in `docs/specs/` and the latest entry in `docs/progress/log.md`.

Then tell the owner, in Arabic and in a few lines: the milestone and what was last verified; whether the check passes; anything left unfinished or surprising; the next step according to STATUS and the roadmap; what is waiting on the owner; and, as the last line, the model and effort to run the next step at (CLAUDE.md, "Model and effort").

Do not start the next step unless the owner asked for it in the same message. If they did, carry on with it after the report: from an up-to-date `main`, or from the unmerged branch only when the owner said to continue on it.
