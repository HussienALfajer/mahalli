#!/usr/bin/env node
// Stop hook: runs the quick repository check (`node scripts/verify.mjs --quick`) when Claude finishes responding.
// If the check fails or does not finish in time, exit code 2 sends the reason back to Claude once, so the problem
// is fixed or reported before the turn ends. It never blocks twice in a row (stop_hook_active), and it allows the
// stop if the check cannot be started at all. The full check is run by the session before it says work is done.

import { spawnSync } from 'node:child_process';
import { existsSync, readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';

let input = {};
try {
  input = JSON.parse(readFileSync(0, 'utf8'));
} catch {
  process.exit(0);
}
if (input.stop_hook_active) process.exit(0);

// Find the checkout this session works in (a worktree has its own copy of the scripts).
let dir = input.cwd ?? process.cwd();
let script = null;
for (let depth = 0; depth < 8; depth += 1) {
  const candidate = join(dir, 'scripts', 'verify.mjs');
  if (existsSync(candidate)) {
    script = candidate;
    break;
  }
  const parent = dirname(dir);
  if (parent === dir) break;
  dir = parent;
}
if (!script) process.exit(0);

const TIMEOUT_SECONDS = 75; // below the hook's own timeout in .claude/settings.json
const result = spawnSync(process.execPath, [script, '--quick'], { encoding: 'utf8', timeout: TIMEOUT_SECONDS * 1000, windowsHide: true });
if (result.error?.code === 'ETIMEDOUT' || (result.status === null && result.signal)) {
  console.error(
    `The quick repository check (\`node scripts/verify.mjs --quick\`) did not finish within ${TIMEOUT_SECONDS} seconds, so nothing was checked. ` +
      'Run `node scripts/verify.mjs` yourself and report its result. If the quick check has become slow, move the slow step under "Full check only" in scripts/verify.mjs.',
  );
  process.exit(2);
}
if (result.error || result.status === 0) process.exit(0);

const output = `${result.stdout ?? ''}${result.stderr ?? ''}`.trim().split('\n').slice(-25).join('\n');
console.error(
  'The repository check failed (`node scripts/verify.mjs --quick`):\n' +
    output +
    '\n\nFix what this session broke. If the failure is expected because a scope change is waiting for the ' +
    "owner's approval, or it was already failing before this session, do not force it to pass: say so plainly in your reply.",
);
process.exit(2);
