# 0002 Repository tooling runs on Node.js

- Status: accepted
- Date: 2026-12-23
- Decides: new
- Accepted by: applied during the project setup the owner asked for on 2026-12-23. The owner has not yet read the record itself: confirming or superseding it is listed under "Waiting on the owner" in `docs/progress/STATUS.md`

## Context

The repository needs a few small scripts before any product code exists: a check that the feature catalogue still matches the approved scope, a check that documented paths exist, and a hook that keeps commits off the default branch. These scripts must run on the owner's Windows 11 machine inside the Claude Code desktop app, and should also run in a cloud session, which sees only committed files and is not Windows.

This decision is about repository tooling only. It says nothing about the product's technology, which is undecided (see the list in `docs/decisions/README.md`).

## Options considered

- **PowerShell scripts.** Present on every Windows machine, no install. But Windows PowerShell 5.1 mishandles UTF-8 text unless every call sets the encoding, the feature tables contain Arabic, and the scripts would not run in a non-Windows cloud session.
- **Bash scripts with `jq`.** This is what Anthropic's hook examples use. On Windows it needs Git Bash and a separately installed `jq`, and a missing Git Bash makes a hook fail in a way that blocks tool calls.
- **Node.js scripts with no dependencies.** Node.js 24 is installed on the owner's machine, handles UTF-8 and JSON natively, and runs the same on Windows, macOS and Linux. `node.exe` is a real executable, which the exec form of a hook requires on Windows.

## Decision

We will write repository tooling as dependency-free Node.js scripts (`.mjs`, Node.js 20 or later) under `scripts/` and `.claude/hooks/`, and call hooks in exec form (`"command": "node"` with `args`), which involves no shell.

## Consequences

- Node.js 20 or later becomes a prerequisite for working on the repository, whatever stack the product uses.
- There is no `package.json` and nothing to install; a script that needs a dependency is a reason to revisit this record.
- If Node.js is missing, the hook cannot run. The hook is not marked `onFailure: "block"`, so work continues with a visible hook error instead of every command being blocked; the deny rules still apply because they need no script.

## Confirmation

`node scripts/verify.mjs` checks that every hook script named in `.claude/settings.json` exists. `node .claude/hooks/guard-git.mjs --self-test` runs the hook's own cases.

## Revisit when

The product stack is chosen and brings its own task runner that can host these checks, or a script needs a third-party package.
