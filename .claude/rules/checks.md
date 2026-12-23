---
paths:
  - "scripts/**"
  - ".github/**"
  - ".claude/hooks/**"
---

# The checks themselves

- `scripts/verify.mjs` is the one check. A new check joins it; it does not get a command of its own that somebody has to remember. What takes seconds and needs no tools goes before the "Full check only" part, because the Stop hook runs that after every reply.
- A check says what is wrong, where, and what to do. It carries a case that breaks it, or is seen failing once before it is trusted.
- `scripts/test-count.json` changes through `node scripts/test-count.mjs`, after a full check. Fewer tests need `--why`, and the reason is one the owner could read: what the test covered and what covers it now.
- The workflow in `.github/workflows/check.yml` runs the same script on clean machines. Nothing is checked only there, except what this machine cannot do: the server and the tests of `packages/` on Linux, and release builds. It holds no secret and may only read the repository.
- Actions are pinned by commit, with the version in a comment.
- Scripts use Node's own modules only and work on Windows and Linux.
