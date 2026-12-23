# 0001 How the project is documented and delivered

- Status: accepted
- Date: 2026-12-23
- Decides: new
- Accepted by: the owner asked on 2026-12-23 for the whole project to be documented for Claude Code, and this record states the method that was applied. The owner has not yet read the record itself: confirming or superseding it is listed under "Waiting on the owner" in `docs/progress/STATUS.md`

## Context

Mahalli will be built almost entirely through Claude Code, mostly with Claude Opus 5.6, by one developer on Windows, over many sessions. Each session starts with no memory of the previous one. The scope is large (18 modules, 175 features, three releases), the owner approved it exactly as written, and much of it rests on evidence that still needs field confirmation. The technology stack is not chosen.

Anthropic's current guidance for this situation, read in December 2026, is consistent on a few points: write down only what the agent cannot find in the repository; keep the always-loaded instruction file short; give every unit of work a written definition of done and a check the agent can run; keep state between sessions in files and git; put rules that allow no exception in hooks or deny rules, not in prose; and have work reviewed by a context that did not write it. The research and its sources are in `docs/research/claude-code-practices-report.ar.md`.

## Options considered

- **One large specification written up front.** Complete on paper, but it fixes technical detail before the stack is known, is loaded whole for every task, and goes stale. Anthropic's own harness work found that wrong detail in an early spec cascades into the implementation.
- **A third-party spec framework (Spec Kit, Kiro, BMAD) adopted whole.** Gives templates and commands, but duplicates what Claude Code already provides (instruction file, path-scoped rules, skills, subagents, hooks) and produces many files per feature that one person must review.
- **A small set of single-purpose documents with one home per fact, plus just-in-time slice specs.** Borrows the useful templates from those frameworks without their ceremony.

## Decision

We will use the third option:

1. **Language.** Everything in the repository is English: documents, code, identifiers, commit messages. Everything the product shows a user is Arabic. Arabic appears in documents where it is the content: interface strings, trade terms, and the research reports. The owner and Claude Code talk in Arabic.
2. **One home per fact.** A feature's definition lives in its module file; a term in `GLOSSARY.md`; a Syria constraint in `docs/product/constraints.md`; an unconfirmed fact in `docs/product/open-questions.md`; a technology or design choice in a decision record; delivery state in `docs/progress/`; a command in `CLAUDE.md`. Other files link to the home and do not restate it.
3. **Approved scope is locked.** The feature tables are fingerprinted in `docs/product/catalogue.lock.json`. A change to the scope needs the owner's approval and a regenerated lock; the repository check fails otherwise.
4. **Work is delivered in vertical slices.** A slice is one user-visible capability that works end to end and is verified on its own. Each has a spec in `docs/specs/` written just before it is built, with acceptance checks that can be run.
5. **State lives in files and git.** `docs/progress/feature-status.json` holds the state of every feature, `docs/progress/STATUS.md` the current position, `docs/progress/log.md` the history of sessions. A session reads them first and updates them last.
6. **Done means verified.** A feature is `verified` only when every acceptance check of its slice was run in that session and the evidence is recorded. A reviewer that did not write the code checks the change against the spec before the slice closes.
7. **Zero-exception rules are enforced by the tool.** Deny rules and two hooks in `.claude/settings.json` protect the frozen research, the scope lock, secrets and the default branch. Everything else is guidance in `CLAUDE.md`.

## Consequences

- A session can start from four short files and reach any detail in one more step.
- The owner reviews scope changes as a visible diff of one lock file.
- Writing a spec before each slice costs time on small changes; bug fixes and small corrections are therefore exempt (see `docs/specs/README.md`).
- English documents mean the owner reads specifications in a second language. The Arabic research reports and the Arabic conversation with Claude Code offset this.
- The method itself encodes assumptions about what the model cannot do alone. Some of it will become unnecessary as models improve.

## Confirmation

`node scripts/verify.mjs` checks the scope lock, the status file, the roadmap coverage, the documented paths and the size of `CLAUDE.md`. It runs when a session finishes responding (the `Stop` hook in `.claude/settings.json`) and at the close of every slice.

## Revisit when

At the end of each milestone: drop any document or step that nobody read or that caught nothing, and keep it out if results do not get worse. Also when a second developer or a second agent tool joins the project.
