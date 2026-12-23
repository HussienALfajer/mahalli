#!/usr/bin/env node
// Prepares a fresh checkout for building: puts the stored SQLite libraries where the build looks for them, then
// fetches the Dart packages. Run it once after cloning, and again after `flutter clean` or an update of the sqlite3
// package. The build never downloads SQLite (decision 0006): a missing or damaged file stops it.
//
//   node scripts/setup.mjs                  both steps
//   node scripts/setup.mjs --libraries      only the SQLite libraries

import { createHash } from 'node:crypto';
import { copyFileSync, existsSync, mkdirSync, readdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { ROOT } from './catalogue.mjs';
import { runTool } from './flutter.mjs';

const sha256 = (file) => createHash('sha256').update(readFileSync(file)).digest('hex');

export function placeLibraries() {
  const [, version] = /\n {2}sqlite3:\n(?: {4}.*\n)*? {4}version: "([^"]+)"/.exec(readFileSync(join(ROOT, 'pubspec.lock'), 'utf8').replaceAll('\r', '')) ?? [];
  if (!version) throw new Error('pubspec.lock does not name the sqlite3 package');
  const store = join(ROOT, 'third_party/sqlite3mc', `sqlite3-${version}`);
  if (!existsSync(store)) throw new Error(`third_party/sqlite3mc has no files for sqlite3 ${version}; see its README.md`);

  const expected = new Map(
    readFileSync(join(store, 'SHA256SUMS'), 'utf8').trim().split(/\r?\n/).map((line) => line.split(/\s+\*?/)).map(([hash, name]) => [name, hash]),
  );
  for (const name of readdirSync(store).filter((name) => name !== 'SHA256SUMS')) {
    if (expected.get(name) !== sha256(join(store, name))) throw new Error(`${name} in third_party/sqlite3mc is damaged or not listed in SHA256SUMS`);
  }
  for (const [name, hash] of expected) {
    // The place and the name the build hook of package:sqlite3 reuses a file from, if its hash is the expected one.
    const folder = join(ROOT, '.dart_tool/hooks_runner/shared/sqlite3/build', `download-${hash.slice(0, 8)}`);
    const target = join(folder, name.endsWith('.dll') ? 'sqlite3mc.dll' : 'libsqlite3mc.so');
    if (existsSync(target) && sha256(target) === hash) continue;
    mkdirSync(folder, { recursive: true });
    copyFileSync(join(store, name), target);
  }
  return expected.size;
}

if (process.argv[1]?.endsWith('setup.mjs')) {
  if (!process.argv.includes('--libraries')) {
    const { status } = runTool('flutter', ['pub', 'get', '--enforce-lockfile']);
    if (status !== 0) process.exit(status ?? 1);
  }
  console.log(`setup: ${placeLibraries()} SQLite libraries in place`);
}
