#!/usr/bin/env node
// Keeps tests from disappearing unnoticed (decision 0004). `scripts/test-count.json` says how many tests each package
// has; `scripts/verify.mjs` compares it with the tests that ran, and with the numbers on `main`. Fewer tests than on
// `main` need a reason, which stays in the file.
//
//   node scripts/test-count.mjs                      takes over the numbers of the last full check
//   node scripts/test-count.mjs --why "<reason>"     the same, when there are fewer than before

import { spawnSync } from 'node:child_process';
import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { ROOT } from './catalogue.mjs';

const FILE = 'scripts/test-count.json';
export const LAST_RUN = join(ROOT, '.dart_tool', 'mahalli', 'test-count.json');

const read = () => (existsSync(join(ROOT, FILE)) ? JSON.parse(readFileSync(join(ROOT, FILE), 'utf8')) : { tests: {}, fewer: [] });
const git = (...args) => spawnSync('git', args, { cwd: ROOT, encoding: 'utf8' });

/** What the tests that ran say about the file. A package that did not run on this machine is not in `counts`. */
export function countProblems(counts) {
  const { tests } = read();
  return Object.entries(counts).flatMap(([name, count]) => {
    const written = tests[name] ?? 0;
    if (count > written) return [`${name}: ${count} tests ran and ${FILE} says ${written}; run: node scripts/test-count.mjs`];
    if (count < written) return [`${name}: only ${count} of ${written} tests ran. Bring them back, or give the reason: node scripts/test-count.mjs --why "<reason>"`];
    return [];
  });
}

/** Whether the file asks for fewer tests than `main` without a reason. Pure, so that the check can test itself. */
export function unexplained(before, now) {
  return Object.entries(before.tests).flatMap(([name, count]) => {
    const left = now.tests[name] ?? 0;
    const reasons = now.fewer.slice(before.fewer.length).filter((entry) => entry.package === name && entry.to === left && entry.why?.trim());
    return left < count && reasons.length === 0 ? [`${FILE}: ${name} has ${left} tests and had ${count} on main, without a reason in "fewer"`] : [];
  });
}

export function reasonProblems() {
  const before = { tests: { a: 3 }, fewer: [] };
  const works =
    unexplained(before, { tests: { a: 2 }, fewer: [] }).length === 1 &&
    unexplained(before, { tests: {}, fewer: [] }).length === 1 &&
    unexplained(before, { tests: { a: 2 }, fewer: [{ package: 'a', to: 2, why: 'x' }] }).length === 0;
  if (!works) return ['scripts/test-count.mjs no longer notices that tests were removed'];

  const base = git('merge-base', 'HEAD', 'origin/main').stdout?.trim();
  const onMain = base && git('show', `${base}:${FILE}`);
  return onMain && onMain.status === 0 ? unexplained(JSON.parse(onMain.stdout), read()) : [];
}

if (process.argv[1]?.endsWith('test-count.mjs')) {
  if (!existsSync(LAST_RUN)) {
    console.error('No numbers yet; run: node scripts/verify.mjs');
    process.exit(1);
  }
  const file = read();
  const at = process.argv.indexOf('--why');
  const why = at > 0 ? process.argv[at + 1]?.trim() : '';
  for (const [name, count] of Object.entries(JSON.parse(readFileSync(LAST_RUN, 'utf8')))) {
    const before = file.tests[name] ?? 0;
    if (count < before && !why) {
      console.error(`${name} went from ${before} to ${count} tests. Say why: node scripts/test-count.mjs --why "<reason>"`);
      process.exit(1);
    }
    if (count < before) file.fewer.push({ date: new Date().toISOString().slice(0, 10), package: name, from: before, to: count, why });
    file.tests[name] = count;
  }
  writeFileSync(join(ROOT, FILE), `${JSON.stringify(file, null, 2)}\n`);
  console.log(`${FILE}: ${Object.entries(file.tests).map(([name, count]) => `${name} ${count}`).join(', ')}`);
}
