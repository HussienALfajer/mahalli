#!/usr/bin/env node
// Feature catalogue tooling for Mahalli. No dependencies; needs Node.js 20 or later.
//
//   node scripts/catalogue.mjs check        compare the module tables with the scope lock and the status file
//   node scripts/catalogue.mjs stats        counts by module, phase, evidence and status
//   node scripts/catalogue.mjs list [code]  one line per feature, optionally for one module code
//   node scripts/catalogue.mjs init-status  create docs/progress/feature-status.json if it is missing
//   node scripts/catalogue.mjs lock         rewrite the scope lock (only after the owner approves a scope change);
//                                           it also retires removed IDs and adds or drops their status entries
//
// Where each fact lives:
//   docs/product/modules/*.md            definition of every feature (ID, text, phase, differentiator, evidence, note)
//   docs/product/catalogue.lock.json     fingerprint of the approved rows and the list of retired IDs; `check` fails on drift
//   docs/progress/feature-status.json    delivery state of every feature; the only file a build session updates
//
// IDs rise down each table and are never reused: a removed feature leaves a gap, and its ID stays in the lock's
// `retired` list so that no later feature can take it.

import { createHash } from 'node:crypto';
import { existsSync, readdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

export const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const MODULES_DIR = join(ROOT, 'docs/product/modules');
const LOCK_FILE = join(ROOT, 'docs/product/catalogue.lock.json');
const STATUS_FILE = join(ROOT, 'docs/progress/feature-status.json');
const SPECS_DIR = join(ROOT, 'docs/specs');

export const EVIDENCE = ['sourced', 'inferred', 'field'];
export const STATUSES = ['not_started', 'specified', 'in_progress', 'implemented', 'verified', 'deferred'];
const NEEDS_SLICE = ['specified', 'in_progress', 'implemented', 'verified'];

const hash = (text) => 'sha256:' + createHash('sha256').update(text, 'utf8').digest('hex').slice(0, 16);
const splitRow = (line) => line.split(/(?<!\\)\|/).slice(1, -1).map((cell) => cell.trim());

/** Reads every module file and returns the features plus any format problems. */
export function readCatalogue() {
  const features = [];
  const problems = [];
  const seen = new Set();
  const files = readdirSync(MODULES_DIR).filter((name) => /^\d{2}-[a-z0-9-]+\.md$/.test(name)).sort();
  if (files.length === 0) problems.push('no module files found in docs/product/modules');

  for (const file of files) {
    const text = readFileSync(join(MODULES_DIR, file), 'utf8');
    const code = text.match(/^- Module code: `([A-Z]{3,4})`/m)?.[1];
    if (!code) {
      problems.push(`${file}: missing "- Module code: \`XXX\`" line`);
      continue;
    }
    const rows = text.split(/\r?\n/).filter((line) => /^\s*\|\s*F-/.test(line));
    if (rows.length === 0) problems.push(`${file}: no feature rows`);
    let lastNumber = 0;
    rows.forEach((line, index) => {
      const cells = splitRow(line.trim());
      const where = `${file} row ${index + 1}`;
      if (cells.length !== 6) {
        problems.push(`${where}: expected 6 cells, found ${cells.length}`);
        return;
      }
      const [id, featureText, phase, differentiator, evidence, note] = cells;
      const number = Number(new RegExp(`^F-${code}-(\\d{3})$`).exec(id)?.[1] ?? NaN);
      if (Number.isNaN(number)) problems.push(`${where}: ID ${id} does not have the form F-${code}-NNN`);
      else if (number <= lastNumber) problems.push(`${where}: ID ${id} is out of order; IDs rise down the table and are never reused`);
      else lastNumber = number;
      if (seen.has(id)) problems.push(`${where}: duplicate ID ${id}`);
      seen.add(id);
      if (!featureText) problems.push(`${where}: empty feature text`);
      if (!['1', '2', '3'].includes(phase)) problems.push(`${where}: phase "${phase}" is not 1, 2 or 3`);
      if (!['yes', 'no'].includes(differentiator)) problems.push(`${where}: differentiator "${differentiator}" is not yes or no`);
      if (!EVIDENCE.includes(evidence)) problems.push(`${where}: evidence "${evidence}" is not one of ${EVIDENCE.join(', ')}`);
      features.push({
        id,
        module: code,
        file,
        text: featureText,
        phase: Number(phase),
        differentiator: differentiator === 'yes',
        evidence,
        note,
      });
    });
  }
  return { features, problems };
}

const fingerprint = (feature) => ({
  phase: feature.phase,
  differentiator: feature.differentiator,
  evidence: feature.evidence,
  text: hash(feature.text),
  note: hash(feature.note),
});
const DRIFT = { text: 'feature text changed', note: 'note changed' };

const readJson = (file) => JSON.parse(readFileSync(file, 'utf8'));
const writeJson = (file, value) => writeFileSync(file, JSON.stringify(value, null, 2) + '\n', 'utf8');

/** Returns a list of problems; an empty list means the catalogue, the lock and the status file agree. */
export function check() {
  const { features, problems } = readCatalogue();
  const ids = new Set(features.map((feature) => feature.id));

  if (!existsSync(LOCK_FILE)) {
    problems.push('docs/product/catalogue.lock.json is missing');
  } else {
    const lockFile = readJson(LOCK_FILE);
    const lock = lockFile.features ?? {};
    const retired = new Set(lockFile.retired ?? []);
    for (const feature of features) {
      if (retired.has(feature.id)) {
        problems.push(`scope drift: ${feature.id} was retired; its number cannot be used again`);
        continue;
      }
      const locked = lock[feature.id];
      if (!locked) {
        problems.push(`scope drift: ${feature.id} is in ${feature.file} but not in the approved scope lock`);
        continue;
      }
      const current = fingerprint(feature);
      for (const key of Object.keys(current)) {
        // A lock written before notes were fingerprinted has no `note`; the next `lock` adds it.
        if (key === 'note' && locked.note === undefined) continue;
        if (current[key] !== locked[key]) {
          problems.push(`scope drift: ${feature.id} ${DRIFT[key] ?? `${key} is ${current[key]}, approved value is ${locked[key]}`}`);
        }
      }
    }
    for (const id of Object.keys(lock)) {
      if (!ids.has(id)) problems.push(`scope drift: ${id} is in the approved scope lock but missing from the module files`);
    }
  }

  if (!existsSync(STATUS_FILE)) {
    problems.push('docs/progress/feature-status.json is missing (run: node scripts/catalogue.mjs init-status)');
  } else {
    const status = readJson(STATUS_FILE).features ?? {};
    const specs = existsSync(SPECS_DIR) ? readdirSync(SPECS_DIR) : [];
    const hasSpec = (slice) => specs.some((name) => name.startsWith(`${slice}-`) && name.endsWith('.md'));
    for (const id of ids) if (!status[id]) problems.push(`status: ${id} has no entry in feature-status.json`);
    for (const [id, entry] of Object.entries(status)) {
      if (!ids.has(id)) {
        problems.push(`status: ${id} is not a catalogue feature`);
        continue;
      }
      if (!STATUSES.includes(entry.status)) problems.push(`status: ${id} has unknown status "${entry.status}"`);
      if (NEEDS_SLICE.includes(entry.status) && !/^S-\d{3}$/.test(entry.slice ?? '')) {
        problems.push(`status: ${id} is ${entry.status} but names no slice (expected S-NNN)`);
      } else if (entry.slice && !hasSpec(entry.slice)) {
        problems.push(`status: ${id} names slice ${entry.slice}, which has no spec file in docs/specs`);
      }
      if (entry.status === 'verified' && !(/^\d{4}-\d{2}-\d{2}$/.test(entry.verified?.date ?? '') && entry.verified?.evidence)) {
        problems.push(`status: ${id} is verified without verified.date (YYYY-MM-DD) and verified.evidence`);
      }
      if (entry.status !== 'verified' && entry.verified) {
        problems.push(`status: ${id} carries verification data but its status is ${entry.status}`);
      }
    }
  }
  return problems;
}

function count(items, keyOf) {
  const totals = new Map();
  for (const item of items) totals.set(keyOf(item), (totals.get(keyOf(item)) ?? 0) + 1);
  return totals;
}

function stats() {
  const { features } = readCatalogue();
  const status = existsSync(STATUS_FILE) ? readJson(STATUS_FILE).features ?? {} : {};
  const lines = ['module  file                                       total  p1  p2  p3  diff'];
  const byFile = new Map();
  for (const feature of features) byFile.set(feature.file, [...(byFile.get(feature.file) ?? []), feature]);
  for (const [file, list] of byFile) {
    const phase = (n) => String(list.filter((f) => f.phase === n).length).padStart(3);
    const diff = String(list.filter((f) => f.differentiator).length).padStart(4);
    lines.push(`${list[0].module.padEnd(7)} ${file.padEnd(42)} ${String(list.length).padStart(5)} ${phase(1)} ${phase(2)} ${phase(3)} ${diff}`);
  }
  const total = (predicate) => features.filter(predicate).length;
  lines.push('');
  lines.push(`features: ${features.length}   phase 1: ${total((f) => f.phase === 1)}   phase 2: ${total((f) => f.phase === 2)}   phase 3: ${total((f) => f.phase === 3)}`);
  lines.push(`differentiators: ${total((f) => f.differentiator)}   ` + EVIDENCE.map((e) => `${e}: ${total((f) => f.evidence === e)}`).join('   '));
  const byStatus = count(features, (f) => status[f.id]?.status ?? 'no entry');
  lines.push('status: ' + [...byStatus].map(([name, n]) => `${name} ${n}`).join(', '));
  const phaseOne = features.filter((f) => f.phase === 1);
  const done = phaseOne.filter((f) => status[f.id]?.status === 'verified').length;
  lines.push(`phase 1 verified: ${done} of ${phaseOne.length}`);
  return lines.join('\n');
}

function list(code) {
  const { features } = readCatalogue();
  const status = existsSync(STATUS_FILE) ? readJson(STATUS_FILE).features ?? {} : {};
  return features
    .filter((feature) => !code || feature.module === code.toUpperCase())
    .map((f) => `${f.id}  p${f.phase}  ${(status[f.id]?.status ?? '-').padEnd(11)}  ${f.text.length > 100 ? f.text.slice(0, 97) + '...' : f.text}`)
    .join('\n');
}

function lock() {
  const { features, problems } = readCatalogue();
  if (problems.length > 0) return problems;
  const previous = existsSync(LOCK_FILE) ? readJson(LOCK_FILE) : {};
  const ids = new Set(features.map((feature) => feature.id));
  const reused = (previous.retired ?? []).filter((id) => ids.has(id));
  if (reused.length > 0) return reused.map((id) => `${id} was retired; its number cannot be used again. Give the new feature the next free number in its module.`);
  const retired = [...new Set([...(previous.retired ?? []), ...Object.keys(previous.features ?? {})])].filter((id) => !ids.has(id)).sort();

  const locked = {};
  for (const feature of features) locked[feature.id] = fingerprint(feature);
  writeJson(LOCK_FILE, {
    note: 'Fingerprint of the approved feature scope. Never edit by hand. Regenerate with `node scripts/catalogue.mjs lock` only after the owner approves a scope change.',
    count: features.length,
    retired,
    features: locked,
  });

  // The status file follows the approved scope: a new feature starts as not_started, a retired one leaves.
  if (existsSync(STATUS_FILE)) {
    const statusFile = readJson(STATUS_FILE);
    const entries = {};
    for (const feature of features) entries[feature.id] = statusFile.features?.[feature.id] ?? { status: 'not_started', slice: null };
    writeJson(STATUS_FILE, { ...statusFile, features: entries });
  }
  return [];
}

function initStatus() {
  if (existsSync(STATUS_FILE)) return ['docs/progress/feature-status.json already exists; it was left unchanged'];
  const { features, problems } = readCatalogue();
  if (problems.length > 0) return problems;
  const entries = {};
  for (const feature of features) entries[feature.id] = { status: 'not_started', slice: null };
  writeJson(STATUS_FILE, {
    note: 'Delivery state per feature. Statuses: ' + STATUSES.join(', ') + '. A verified entry also carries verified: { date, evidence }.',
    features: entries,
  });
  return [];
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const [command, argument] = process.argv.slice(2);
  const report = (problems, okMessage) => {
    if (problems.length > 0) {
      for (const problem of problems) console.error('ERROR ' + problem);
      process.exit(1);
    }
    console.log(okMessage);
  };
  if (command === 'check') report(check(), `catalogue: OK (${readCatalogue().features.length} features match the approved scope)`);
  else if (command === 'stats') console.log(stats());
  else if (command === 'list') console.log(list(argument));
  else if (command === 'lock') report(lock(), 'catalogue: scope lock rewritten');
  else if (command === 'init-status') report(initStatus(), 'catalogue: feature-status.json created');
  else {
    console.error('usage: node scripts/catalogue.mjs <check|stats|list [code]|init-status|lock>');
    process.exit(2);
  }
}
