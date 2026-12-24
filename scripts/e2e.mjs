#!/usr/bin/env node
// Layer 3 of decision 0004: one journey on the real application, on Windows and on an Android emulator at the same time,
// with the real encrypted databases, the real key stores and the real server.
//
// Usage: node scripts/e2e.mjs [--avd <name>]
//
// It starts an emulator of its own, without a window and without writing to it, and stops it again. One that is running
// already belongs to somebody else's work, and the journey switches the network of its device off and on.
// It never uses a real phone: Flutter uninstalls the application after such a test, and with it a shop's data.
// The two clients meet through the small HTTP service below, which also switches the sync server on and off.

import { spawn, spawnSync } from 'node:child_process';
import { createWriteStream, existsSync, mkdirSync, mkdtempSync, rmSync } from 'node:fs';
import { createServer } from 'node:http';
import { createServer as createSocketServer } from 'node:net';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { ROOT } from './catalogue.mjs';
import { dartProgram, flutterProgram } from './flutter.mjs';

const CLIENT = join(ROOT, 'apps', 'client');
const LOGS = join(CLIENT, 'build', 'e2e');
const JOURNEY = join('integration_test', 'journey_test.dart');
const MINUTE = 60_000;

const started = Date.now();
const say = (text) => console.log(`${((Date.now() - started) / 1000).toFixed(0).padStart(4)}s  ${text}`);
const freePort = () =>
  new Promise((done) => {
    const socket = createSocketServer();
    socket.listen(0, '127.0.0.1', () => {
      const { port } = socket.address();
      socket.close(() => done(port));
    });
  });
const pause = (ms) => new Promise((done) => setTimeout(done, ms));

// The sync server, as it is started in earnest: a program of its own that is killed, not asked, when it goes down.

const folder = mkdtempSync(join(tmpdir(), 'mahalli-e2e-'));
const place = ['--data', join(folder, 'data'), '--keys', join(folder, 'keys')];
const serverPort = await freePort();
const serverRun = ['run', 'mahalli_server:server'];
let server;

async function serverUp() {
  if (server) return;
  const program = spawn(dartProgram(), [...serverRun, 'serve', ...place, '--port', String(serverPort)], { cwd: join(ROOT, 'apps', 'server') });
  server = await new Promise((done, failed) => {
    let output = '';
    const read = (part) => {
      output += part;
      const pid = /pid (\d+)/.exec(output)?.[1];
      if (pid) done(Number(pid));
    };
    program.stdout.on('data', read);
    program.stderr.on('data', read);
    program.on('exit', () => failed(new Error(`The server did not start:\n${output}`)));
  });
}

function serverDown() {
  if (!server) return;
  process.kill(server);
  server = undefined;
}

function joiningCode() {
  const { stdout, stderr } = spawnSync(dartProgram(), [...serverRun, 'create-shop', ...place, '--name', 'e2e'], {
    cwd: join(ROOT, 'apps', 'server'),
    encoding: 'utf8',
  });
  const code = /: ([A-Z0-9]{4}-[A-Z0-9]{4})\s*$/.exec(stdout)?.[1];
  if (!code) throw new Error(`No joining code:\n${stdout}${stderr}`);
  return code;
}

// Where the two clients meet.

const told = new Map();
const waiting = new Map();
const tell = (name, value) => {
  told.set(name, value);
  waiting.get(name)?.forEach((answer) => answer(value));
  waiting.delete(name);
};
const ask = (name) => (told.has(name) ? told.get(name) : new Promise((answer) => waiting.set(name, [...(waiting.get(name) ?? []), answer])));

const requests = {
  start: ({ who }) => {
    say(`${who}: the application is running`);
    tell(`started ${who}`, true);
    return { server: `http://127.0.0.1:${serverPort}` };
  },
  note: ({ who, text }) => say(`${who}: ${text}`),
  tell: ({ name, value }) => tell(name, value),
  ask: async ({ name }) => ({ value: await ask(name) }),
  up: async ({ who }) => {
    if (who === 'android') network(true);
    await serverUp();
  },
  // A phone that names itself also loses its network. What the two clients tell each other here goes through the cable.
  down: ({ who }) => {
    if (who === 'android') network(false);
    serverDown();
  },
  code: () => ({ code: joiningCode() }),
};

const control = createServer(async (request, response) => {
  let body = '';
  for await (const part of request) body += part;
  try {
    const answer = await requests[request.url.slice(1)](JSON.parse(body));
    response.end(JSON.stringify(answer ?? {}));
  } catch (error) {
    response.statusCode = 500;
    response.end(String(error));
  }
});
const controlPort = await freePort();
control.requestTimeout = 0;
control.listen(controlPort, '127.0.0.1');

// The emulator.

const sdk = process.env.ANDROID_HOME ?? process.env.ANDROID_SDK_ROOT ?? join(process.env.LOCALAPPDATA ?? '', 'Android', 'Sdk');
const tool = (...parts) => [join(sdk, ...parts), join(sdk, ...parts) + '.exe'].find(existsSync) ?? join(sdk, ...parts);
const adb = (...args) => spawnSync(tool('platform-tools', 'adb'), args, { encoding: 'utf8' }).stdout?.trim() ?? '';
const emulators = () => [...adb('devices').matchAll(/^(emulator-\d+)\s+device$/gm)].map(([, serial]) => serial);
let ownEmulator;
let serial;

function network(on) {
  for (const what of ['wifi', 'data']) adb('-s', serial, 'shell', 'svc', what, on ? 'enable' : 'disable');
}

async function emulator() {
  const wanted = process.argv.indexOf('--avd');
  const known = spawnSync(tool('emulator', 'emulator'), ['-list-avds'], { encoding: 'utf8' }).stdout.split(/\r?\n/).filter((name) => /^[\w.-]+$/.test(name));
  const avd = wanted > 0 ? process.argv[wanted + 1] : known[0];
  if (!avd) throw new Error('No Android emulator is set up on this machine.');
  say(`starting the emulator ${avd}`);
  const taken = [...adb('devices').matchAll(/^emulator-(\d+)/gm)].map(([, port]) => Number(port));
  const port = [5590, 5592, 5594, 5596, 5598].find((free) => !taken.includes(free));
  spawn(tool('emulator', 'emulator'), ['-avd', avd, '-port', String(port), '-read-only', '-no-snapshot-save', '-no-window', '-no-audio', '-no-boot-anim'], { stdio: 'ignore' });
  ownEmulator = `emulator-${port}`;
  for (const end = Date.now() + 4 * MINUTE; Date.now() < end; await pause(1000)) {
    if (emulators().includes(ownEmulator) && adb('-s', ownEmulator, 'shell', 'getprop', 'sys.boot_completed') === '1') return ownEmulator;
  }
  throw new Error(`The emulator ${avd} did not start within four minutes.`);
}

// The two clients.

mkdirSync(LOGS, { recursive: true });
const clients = [];

function client(who, device) {
  const log = join(LOGS, `${who}.log`);
  const output = createWriteStream(log);
  // One line, because a batch file needs a shell on Windows and Node does not quote arguments for a shell.
  const command = `"${flutterProgram()}" test ${JOURNEY} -d ${device} -r expanded --no-pub --dart-define=CONTROL=http://127.0.0.1:${controlPort}`;
  const program = spawn(command, { cwd: CLIENT, shell: true });
  clients.push(program);
  let text = '';
  for (const stream of [program.stdout, program.stderr]) {
    stream.on('data', (part) => {
      text += part;
      output.write(part);
    });
  }
  return new Promise((done, failed) => {
    const fail = (how) => failed(new Error(`${who} failed (${how}); the whole output is in ${log}\n${text.split('\n').slice(-60).join('\n')}`));
    program.on('exit', (code) => {
      output.end();
      if (code === 0 && /All tests passed!/.test(text)) return done();
      fail(`exit code ${code}`);
    });
    // One failed round is enough: the other client would wait for this one until its time is up.
    program.stdout.on('data', () => {
      if (/ \[E\]\s/.test(text)) setTimeout(fail, 1000, 'a round failed');
    });
  });
}

const kill = (pid) => (process.platform === 'win32' ? spawnSync('taskkill', ['/T', '/F', '/PID', String(pid)]) : process.kill(pid));

try {
  // One build at a time: both write to the same folders. The Windows one is made while the emulator starts.
  const android = emulator();
  android.catch(() => {});
  const onWindows = client('windows', 'windows');
  await Promise.race([ask('started windows'), onWindows]);
  serial = await android;
  for (const port of [serverPort, controlPort]) adb('-s', serial, 'reverse', `tcp:${port}`, `tcp:${port}`);
  const onAndroid = client('android', serial);
  const late = pause(12 * MINUTE).then(() => {
    throw new Error('The journey did not end within twelve minutes.');
  });
  late.catch(() => {});
  await Promise.race([Promise.all([onWindows, onAndroid]), late]);
  say('OK: the journey passed on Windows and on Android, each as the first and as the second work device');
} catch (error) {
  console.error(String(error.message ?? error));
  process.exitCode = 1;
} finally {
  for (const { pid, exitCode } of clients) if (exitCode === null) kill(pid);
  serverDown();
  if (serial) network(true);
  control.closeAllConnections();
  control.close();
  if (ownEmulator) adb('-s', ownEmulator, 'emu', 'kill');
  await pause(500);
  rmSync(folder, { recursive: true, force: true, maxRetries: 5, retryDelay: 200 });
  process.exit();
}
