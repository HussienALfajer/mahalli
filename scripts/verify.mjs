#!/usr/bin/env node
// Repository check for Mahalli: the one command a session runs before it says the work is done.
// Prints one line when everything passes, or one ERROR per problem and exits 1.
//
//   node scripts/verify.mjs            the whole check: documents, source rules, format, analysis, tests, builds
//   node scripts/verify.mjs --quick    the document and source checks only; the Stop hook runs this after every
//                                      reply, so it must stay fast (seconds, not minutes)
//
// For the machines of continuous integration, which share the work (`.github/workflows/check.yml`):
//   --release              release builds instead of debug builds
//   --without=<platform>   leaves out the build of `android` or `windows`

import { existsSync, readdirSync, readFileSync, statSync } from 'node:fs';
import { dirname, join, relative, resolve } from 'node:path';
import { check as checkCatalogue, readCatalogue, ROOT } from './catalogue.mjs';
import { designPageProblems } from './design-pages.mjs';
import { switchProblems } from './feature-switches.mjs';
import { checkProduct } from './product-check.mjs';
import { checkSource } from './source-rules.mjs';
import { reasonProblems } from './test-count.mjs';

const QUICK = process.argv.includes('--quick');
const problems = [];
const rel = (file) => relative(ROOT, file).replaceAll('\\', '/');
const catalogue = readCatalogue().features;

// 1. Feature catalogue, scope lock and status file agree.
problems.push(...checkCatalogue());

// 1a. Every feature is in the core, in one switch, or waits for release 3.
problems.push(...switchProblems(ROOT, catalogue));

// 1b. The release 1 build order names every phase 1 feature exactly once, and nothing else.
const roadmapFile = join(ROOT, 'docs/roadmap/roadmap.md');
if (existsSync(roadmapFile)) {
  const roadmap = readFileSync(roadmapFile, 'utf8');
  const start = roadmap.indexOf('## Build order for release 1');
  const end = roadmap.indexOf('\n## ', start + 1);
  const buildOrder = start < 0 ? '' : roadmap.slice(start, end < 0 ? undefined : end);
  if (!buildOrder) problems.push('docs/roadmap/roadmap.md: section "## Build order for release 1" not found');
  const idsIn = (text) => {
    const found = [];
    const withoutRanges = text.replace(/F-([A-Z]+)-(\d{3}) to F-\1-(\d{3})/g, (match, code, from, to) => {
      for (let n = Number(from); n <= Number(to); n += 1) found.push(`F-${code}-${String(n).padStart(3, '0')}`);
      return '';
    });
    for (const [id] of withoutRanges.matchAll(/F-[A-Z]+-\d{3}/g)) found.push(id);
    return found;
  };
  const planned = new Map();
  for (const id of idsIn(buildOrder)) planned.set(id, (planned.get(id) ?? 0) + 1);
  for (const section of buildOrder.split(/^(?=### )/m)) {
    const stated = /^### (M\d+)[^\n]*\((\d+) features\)/.exec(section);
    if (stated && idsIn(section).length !== Number(stated[2])) {
      problems.push(`roadmap: ${stated[1]} says ${stated[2]} features but lists ${idsIn(section).length}`);
    }
  }
  const phaseOne = new Set(catalogue.filter((feature) => feature.phase === 1).map((feature) => feature.id));
  for (const id of phaseOne) {
    if (!planned.has(id)) problems.push(`roadmap: phase 1 feature ${id} is in no milestone`);
    else if (planned.get(id) > 1) problems.push(`roadmap: ${id} appears in more than one milestone`);
  }
  for (const id of planned.keys()) {
    if (!phaseOne.has(id)) problems.push(`roadmap: ${id} is listed in the release 1 build order but is not a phase 1 feature`);
  }
}

// 2. Paths named in the instruction and documentation files exist.
const SKIP_DIRS = new Set(['.git', '.dart_tool', 'build', 'ephemeral', 'node_modules', 'research_notes', 'reports', 'research', 'worktrees']);
const NOT_REQUIRED = new Set(['.claude/settings.local.json', 'CLAUDE.local.md', '.claude/worktrees/']);
const ROOT_FILES = new Set(['CLAUDE.md', 'README.md', 'GLOSSARY.md', '.gitignore', '.gitattributes']);
const REPO_PATH = /^(?:docs|scripts|apps|packages|\.claude)\/[A-Za-z0-9._/-]*$/;

function markdownFiles(dir) {
  const found = [];
  for (const name of readdirSync(dir)) {
    const full = join(dir, name);
    if (statSync(full).isDirectory()) {
      if (!SKIP_DIRS.has(name)) found.push(...markdownFiles(full));
    } else if (name.endsWith('.md')) {
      found.push(full);
    }
  }
  return found;
}

let checkedPaths = 0;
const exists = (target) => {
  checkedPaths += 1;
  return existsSync(target);
};

// History is not rewritten to follow a later rename: the session log, numbered decision records and closed specs
// keep the paths they named when they were written, so those files are not checked.
const isHistory = (file, text) =>
  rel(file) === 'docs/progress/log.md' ||
  /^docs\/decisions\/\d{4}-/.test(rel(file)) ||
  (/^docs\/specs\/S-\d{3}-/.test(rel(file)) && /^- Status: (?:verified|superseded)\b/m.test(text));

// Counts that several documents repeat must agree with the catalogue.
const totals = { modules: new Set(catalogue.map((feature) => feature.module)).size, features: catalogue.length };

for (const file of markdownFiles(ROOT)) {
  const raw = readFileSync(file, 'utf8');
  if (isHistory(file, raw)) continue;
  const text = raw.replace(/^```[\s\S]*?^```/gm, '');
  for (const [phrase, modules, features] of text.matchAll(/\b(\d+) modules and (\d+) features\b/g)) {
    if (Number(modules) !== totals.modules || Number(features) !== totals.features) {
      problems.push(`${rel(file)}: says "${phrase}"; the catalogue has ${totals.modules} modules and ${totals.features} features`);
    }
  }
  for (const [, target] of text.matchAll(/\]\(([^)\s]+)\)/g)) {
    if (/^(?:[a-z][a-z0-9+.-]*:|#)/i.test(target)) continue;
    const path = decodeURI(target.split('#')[0]);
    if (path && !exists(resolve(dirname(file), path))) problems.push(`${rel(file)}: link target not found: ${target}`);
  }
  for (const [, token] of text.matchAll(/`([^`\n]+)`/g)) {
    if (NOT_REQUIRED.has(token) || /N{3}/.test(token)) continue;
    if (!REPO_PATH.test(token) && !ROOT_FILES.has(token)) continue;
    if (!exists(join(ROOT, token))) problems.push(`${rel(file)}: path not found: ${token}`);
  }
}

// 2b. The Features line of the status file agrees with the delivery state.
const statusFile = join(ROOT, 'docs/progress/STATUS.md');
const stateFile = join(ROOT, 'docs/progress/feature-status.json');
if (existsSync(statusFile) && existsSync(stateFile)) {
  const line = /^- Features: (\d+) of (\d+) verified; (\d+) of (\d+) in release 1/m.exec(readFileSync(statusFile, 'utf8'));
  if (!line) {
    problems.push('docs/progress/STATUS.md: the line "- Features: N of N verified; N of N in release 1" is missing');
  } else {
    const state = JSON.parse(readFileSync(stateFile, 'utf8')).features ?? {};
    const verified = catalogue.filter((feature) => state[feature.id]?.status === 'verified');
    const phaseOne = catalogue.filter((feature) => feature.phase === 1);
    const actual = [verified.length, catalogue.length, verified.filter((feature) => feature.phase === 1).length, phaseOne.length];
    if (line.slice(1).map(Number).join() !== actual.join()) {
      problems.push(`docs/progress/STATUS.md: the Features line should read "${actual[0]} of ${actual[1]} verified; ${actual[2]} of ${actual[3]} in release 1"`);
    }
  }
}

// 3. CLAUDE.md stays within the size Anthropic recommends.
const claudeLines = readFileSync(join(ROOT, 'CLAUDE.md'), 'utf8').split(/\r?\n/).length;
if (claudeLines > 200) problems.push(`CLAUDE.md has ${claudeLines} lines; keep it under 200 by moving detail into docs or skills`);

// 4. Settings file is strict JSON and its hook scripts exist.
const settingsFile = join(ROOT, '.claude/settings.json');
if (existsSync(settingsFile)) {
  try {
    const settings = JSON.parse(readFileSync(settingsFile, 'utf8'));
    for (const entries of Object.values(settings.hooks ?? {})) {
      for (const entry of entries) {
        for (const hook of entry.hooks ?? []) {
          for (const arg of hook.args ?? []) {
            const script = arg.replace('${CLAUDE_PROJECT_DIR}/', '');
            if (script !== arg && !existsSync(join(ROOT, script))) problems.push(`.claude/settings.json: hook script not found: ${script}`);
          }
        }
      }
    }
  } catch (error) {
    problems.push(`.claude/settings.json is not valid JSON: ${error.message}`);
  }
}

// 4b. Design tokens: every pair of colours used together stays readable (decision 0014).
const tokensFile = join(ROOT, 'docs/design/tokens.json');
try {
  const { color: colours, contrast, type, space, radius, size } = JSON.parse(readFileSync(tokensFile, 'utf8'));
  const color = Object.fromEntries(Object.entries(colours).map(([name, { value }]) => [name, value]));
  for (const [name, value] of Object.entries(color)) {
    if (!/^#[0-9A-F]{6}$/.test(value)) problems.push(`docs/design/tokens.json: ${name} is not a colour like #17693A: ${value}`);
  }
  const values = [colours, ...[type, radius, size].map((group) => Object.fromEntries(Object.entries(group).filter(([, value]) => typeof value === 'object')))];
  const jobs = [...values.flatMap((group) => Object.entries(group).map(([name, value]) => [name, value.for])), ...Object.entries(space)];
  for (const [name, job] of jobs) if (!job) problems.push(`docs/design/tokens.json: ${name} does not say what it is for`);
  // Relative luminance and contrast ratio as WCAG 2 defines them.
  const luminance = (hex) => {
    const [r, g, b] = [1, 3, 5].map((i) => parseInt(hex.slice(i, i + 2), 16) / 255).map((v) => (v <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4));
    return 0.2126 * r + 0.7152 * g + 0.0722 * b;
  };
  for (const [kind, least] of [['text', 4.5], ['edge', 3]]) {
    if (!contrast[kind]?.length) problems.push(`docs/design/tokens.json: no contrast pairs listed for "${kind}"`);
    for (const [front, back] of contrast[kind] ?? []) {
      if (!color[front] || !color[back]) {
        problems.push(`docs/design/tokens.json: contrast pair names an unknown colour: ${front} on ${back}`);
        continue;
      }
      const [dark, light] = [luminance(color[front]), luminance(color[back])].sort((x, y) => x - y);
      const ratio = (light + 0.05) / (dark + 0.05);
      if (!(ratio >= least)) problems.push(`docs/design/tokens.json: ${front} on ${back} has contrast ${ratio.toFixed(2)}; ${kind} needs ${least}`);
    }
  }
} catch (error) {
  problems.push(`docs/design/tokens.json cannot be read: ${error.message}`);
}

// 4c. Rules of the decision records that a search through the source can hold.
try {
  problems.push(...checkSource());
} catch (error) {
  problems.push(`scripts/source-rules.mjs stopped: ${error.message}`);
}

// 4d. Every component of the design system has a page, and the page agrees with the code (decision 0014).
try {
  problems.push(...designPageProblems());
} catch (error) {
  problems.push(`scripts/design-pages.mjs stopped: ${error.message}`);
}

// 4e. No test left without a reason.
problems.push(...reasonProblems());

// 5. Full check only: format, analysis, tests and builds of the product.
let product = '';
if (!QUICK) {
  const without = process.argv.filter((arg) => arg.startsWith('--without=')).map((arg) => arg.slice('--without='.length));
  const { problems: found, tests, builds } = await checkProduct({ release: process.argv.includes('--release'), without, say: console.log });
  problems.push(...found);
  product = `, ${tests} tests, ${builds} builds`;
}

if (problems.length > 0) {
  for (const problem of problems) console.error('ERROR ' + problem);
  console.error(`verify: FAILED with ${problems.length} problem(s)`);
  process.exit(1);
}
console.log(`verify${QUICK ? ' (quick)' : ''}: OK (${catalogue.length} features match the approved scope, ${checkedPaths} documented paths exist, CLAUDE.md ${claudeLines} lines${product})`);
