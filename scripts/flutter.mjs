// Finds the Flutter version that .fvmrc pins, so that no script depends on what `flutter` means on the PATH.
// Looked for in this order: MAHALLI_FLUTTER_ROOT, FVM's folder of versions, the PATH.

import { spawnSync } from 'node:child_process';
import { existsSync, readFileSync } from 'node:fs';
import { homedir } from 'node:os';
import { delimiter, join, resolve } from 'node:path';
import { ROOT } from './catalogue.mjs';

export const PINNED = JSON.parse(readFileSync(join(ROOT, '.fvmrc'), 'utf8')).flutter;
const exe = (name) => (process.platform === 'win32' ? `${name}.bat` : name);

function versionOf(root) {
  const file = join(root, 'bin/cache/flutter.version.json');
  if (!existsSync(file)) return null;
  return JSON.parse(readFileSync(file, 'utf8')).frameworkVersion;
}

export function flutterRoot() {
  const candidates = [
    process.env.MAHALLI_FLUTTER_ROOT,
    join(process.env.FVM_CACHE_PATH ?? join(homedir(), 'fvm'), 'versions', PINNED),
    ...(process.env.PATH ?? '').split(delimiter).filter((dir) => dir && existsSync(join(dir, exe('flutter')))).map((dir) => resolve(dir, '..')),
  ].filter(Boolean);
  const found = candidates.map((root) => ({ root, version: versionOf(root) }));
  const match = found.find(({ version }) => version === PINNED);
  if (match) return match.root;
  const seen = found.filter(({ version }) => version).map(({ root, version }) => `${root} (${version})`);
  throw new Error(
    `Flutter ${PINNED}, pinned in .fvmrc, is not on this machine${seen.length ? `; found ${seen.join(', ')}` : ''}. ` +
      `Install it with "fvm install ${PINNED}" or set MAHALLI_FLUTTER_ROOT to its folder.`,
  );
}

/** The command line of `flutter`, for a script that goes on while it runs. */
export const flutterProgram = () => join(flutterRoot(), 'bin', exe('flutter'));

/** The Dart program itself, not the batch file around it. */
export const dartProgram = () => join(flutterRoot(), 'bin/cache/dart-sdk/bin', process.platform === 'win32' ? 'dart.exe' : 'dart');

/** Runs `flutter` or `dart` of the pinned version. Batch files need a shell on Windows, so arguments are quoted here. */
export function runTool(tool, args, options = {}) {
  const program = join(flutterRoot(), 'bin', exe(tool));
  const quote = (text) => (/^[\w./:=\\@+-]+$/.test(text) ? text : `"${text.replaceAll('"', '\\"')}"`);
  const windows = process.platform === 'win32';
  return spawnSync(windows ? [program, ...args].map(quote).join(' ') : program, windows ? [] : args, {
    cwd: ROOT,
    stdio: 'inherit',
    shell: windows,
    ...options,
  });
}
