// The part of `node scripts/verify.mjs` that needs the product's tools: format, analysis, tests and builds
// (layers 1 and 2 of decision 0004). What it needs is in place after `node scripts/setup.mjs`.
//
// Lanes run at the same time, the parts of a lane one after another. A small machine gets a single lane, because tests
// that wait for a program to do something fail when nothing gets its turn.

import { spawn, spawnSync } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { availableParallelism } from 'node:os';
import { join } from 'node:path';
import { ROOT } from './catalogue.mjs';
import { dartProgram, flutterProgram, PINNED } from './flutter.mjs';
import { placeLibraries } from './setup.mjs';
import { countProblems, LAST_RUN } from './test-count.mjs';

const WINDOWS = process.platform === 'win32';
const OUT = join(ROOT, '.dart_tool', 'mahalli');

/** Runs a program and gives its exit code and everything it said. Batch files need a shell on Windows. */
function run(program, args, folder = '.') {
  const shell = WINDOWS && program.endsWith('.bat');
  const quote = (text) => (/^[\w./:=\\@+-]+$/.test(text) ? text : `"${text}"`);
  const child = shell
    ? spawn([program, ...args].map(quote).join(' '), { cwd: join(ROOT, folder), shell: true })
    : spawn(program, args, { cwd: join(ROOT, folder) });
  let output = '';
  child.stdout.on('data', (part) => (output += part));
  child.stderr.on('data', (part) => (output += part));
  return new Promise((done) => {
    child.on('error', (error) => done({ code: 1, output: String(error) }));
    child.on('close', (code) => done({ code, output }));
  });
}

const tail = (text, lines = 25) => text.trimEnd().split(/\r?\n/).slice(-lines).map((line) => `    ${line}`).join('\n');

/** A command that is right when it ends well. */
const command = (name, program, args, folder) => ({
  name,
  go: async () => {
    const { code, output } = await run(program(), typeof args === 'function' ? args() : args, folder);
    return code === 0 ? [] : [`${name} failed:\n${tail(output)}`];
  },
});

/** The tests of one package. Reads what the test runner writes for programs, so that no count depends on its wording. */
const tests = (folder, counts) => ({
  name: `tests of ${folder}`,
  go: async () => {
    const report = join(OUT, `${folder.replace('/', '-')}.json`);
    rmSync(report, { force: true });
    const program = folder === 'apps/client' ? flutterProgram() : dartProgram();
    const { code, output } = await run(program, ['test', ...(folder === 'apps/client' ? ['--no-pub'] : []), '--file-reporter', `json:${report}`], folder);
    const problems = [];
    const known = new Map();
    let count = 0;
    for (const line of existsSync(report) ? readFileSync(report, 'utf8').split('\n') : []) {
      if (!line.startsWith('{')) continue;
      const event = JSON.parse(line);
      if (event.type === 'testStart') known.set(event.test.id, { name: event.test.name, said: [] });
      const test = known.get(event.testID);
      if (event.type === 'error') test?.said.push(event.error);
      if (event.type === 'print') test?.said.push(event.message);
      if (event.type !== 'testDone') continue;
      if (!event.hidden) count += 1;
      if (event.skipped) problems.push(`${folder}: a skipped test proves nothing; run it or remove it: ${test.name}`);
      else if (event.result !== 'success') problems.push(`${folder}: test failed: ${test.name}\n${tail(test.said.join('\n'))}`);
    }
    if (code !== 0 && problems.length === 0) problems.push(`the tests of ${folder} did not run:\n${tail(output)}`);
    if (problems.length === 0) counts[folder] = count;
    return problems;
  },
});

const ownDartFiles = () =>
  spawnSync('git', ['ls-files', '--cached', '--others', '--exclude-standard', '*.dart'], { cwd: ROOT, encoding: 'utf8' })
    .stdout.split('\n')
    .filter((file) => file && !file.endsWith('.g.dart') && existsSync(join(ROOT, file)));

/**
 * Builds and tests the product.
 *
 * `release` builds what a customer would get instead of the debug builds, which are faster. The debug build of Android is
 * the one for the emulator, whose engine the journey of layer 3 has fetched already; the engine of another processor
 * would be a download of 180 MB. `without` names builds that another machine makes: `android` or `windows`.
 */
export async function checkProduct({ release = false, without = [], say = () => {} } = {}) {
  let flutter;
  try {
    flutter = flutterProgram();
    placeLibraries();
  } catch (error) {
    return { problems: [error.message], tests: 0, builds: 0 };
  }
  const packages = join(ROOT, '.dart_tool/package_config.json');
  if (!existsSync(packages) || JSON.parse(readFileSync(packages, 'utf8')).flutterVersion !== PINNED) {
    return { problems: [`the packages were not fetched with Flutter ${PINNED}; run: node scripts/setup.mjs`], tests: 0, builds: 0 };
  }
  mkdirSync(OUT, { recursive: true });

  const counts = {};
  const mode = release ? '--release' : '--debug';
  const build = (what, program, args, folder) => ({ ...command(`the build of ${what}`, program, args, folder), isBuild: true });
  const lanes = [
    [
      command('the format', dartProgram, () => ['format', '--output=none', '--set-exit-if-changed', ...ownDartFiles()]),
      command('the analysis', dartProgram, ['analyze', '--fatal-infos', 'apps', 'packages']),
    ],
    [
      ...['packages/rules', 'packages/sync', 'apps/server'].map((folder) => tests(folder, counts)),
      build('the server', dartProgram, ['build', 'cli', '--output', join(OUT, 'server')], 'apps/server'),
    ],
    [tests('packages/data', counts)],
    // The approved images belong to Windows (decision 0004): another system draws letters slightly differently.
    // One after another, because the client's tests and builds write to the same folders.
    [
      ...(WINDOWS ? [tests('apps/client', counts)] : []),
      ...(WINDOWS && !without.includes('windows') ? [build('the Windows client', () => flutter, ['build', 'windows', mode], 'apps/client')] : []),
      ...(without.includes('android')
        ? []
        : [build('the Android client', () => flutter, ['build', 'apk', mode, ...(release ? ['--split-per-abi'] : ['--target-platform', 'android-x64'])], 'apps/client')]),
    ],
  ];

  const problems = [];
  const started = Date.now();
  await Promise.all(
    (availableParallelism() >= 8 ? lanes : [lanes.flat()]).map(async (lane) => {
      for (const part of lane) {
        const found = await part.go();
        problems.push(...found);
        say(`${String(Math.round((Date.now() - started) / 1000)).padStart(4)}s  ${found.length ? 'FAILED  ' : 'ok  '}${part.name}`);
      }
    }),
  );

  writeFileSync(LAST_RUN, JSON.stringify(counts));
  problems.push(...countProblems(counts));
  return {
    problems,
    tests: Object.values(counts).reduce((sum, count) => sum + count, 0),
    builds: lanes.flat().filter((part) => part.isBuild).length,
  };
}
