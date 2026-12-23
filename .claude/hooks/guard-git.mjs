#!/usr/bin/env node
// PreToolUse hook for the Bash and PowerShell tools. It enforces the three git rules that allow no exception:
//   1. no commit on main or master once the repository has its first commit;
//   2. no forced push (`--force`, `-f`, `--mirror` or a `+refspec`), and no push that writes to main or master
//      from another branch, deletes it, or forces it with a lease;
//   3. the default branch is pushed from this machine only while the remote copy has nothing to lose:
//      after the first push it moves through merged pull requests, so a local main that is ahead is not pushed.
// Exit code 2 blocks the tool call and returns the message on stderr to Claude. Any other outcome allows it.
// If the script itself fails it allows the call (see docs/decisions/0002-repository-tooling-on-nodejs.md).
//
// How it reads a command: as a shell would. Heredoc bodies are dropped, quoted text is one word, redirections are
// ignored, and `&&`, `;`, `|`, new lines, `( )` and `{ }` separate commands. `git` counts only where a command
// starts, so the word inside a message or after `echo` is not a command. `bash -c "..."` and its relatives are
// read too, and `cd`, `git -C`, `git switch` and `git checkout` earlier in the same command are followed.
//
// What it does not do. It guards against mistakes, not against a command built to get round it (an alias, a
// script file, `eval` of a variable). It does not block `git merge` on the default branch, because the owner may
// ask for a local merge while no remote exists; rule 3 stops the result from being pushed past a pull request.
//
//   node .claude/hooks/guard-git.mjs --self-test     run the built-in cases against temporary repositories
//
// Live probe: a command that contains the word mahalli-hook-selftest is always blocked. Running
// `echo mahalli-hook-selftest` in a session shows that the hook is loaded; `/start-session` uses it.

import { spawnSync } from 'node:child_process';
import { existsSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const PROTECTED = new Set(['main', 'master']);
const SELF_TEST_MARKER = 'mahalli-hook-selftest';
const SHELLS = new Set(['bash', 'sh', 'zsh', 'dash', 'wsl', 'eval', 'pwsh', 'powershell', 'cmd']);
const POWERSHELL_LIKE = new Set(['pwsh', 'powershell', 'cmd']);
const PREFIXES = new Set(['sudo', 'command', 'env', 'time', 'nohup', 'exec', 'if', 'then', 'else', 'elif', 'do', 'while', 'until', '!', 'call', 'start']);
const CHANGE_DIR = new Set(['cd', 'pushd', 'chdir', 'set-location', 'sl']);
const GIT_OPTIONS_WITH_VALUE = new Set(['-c', '--git-dir', '--work-tree', '--namespace', '--super-prefix', '--config-env']);

const git = (dir, ...args) => {
  const result = spawnSync('git', ['-C', dir, ...args], { encoding: 'utf8', windowsHide: true });
  return result.status === 0 ? result.stdout.trim() : null;
};

/** Git Bash writes a drive as /c/...; Node on Windows needs c:/... */
const native = (path) => (process.platform === 'win32' && /^\/[a-zA-Z]\//.test(path) ? `${path[1]}:${path.slice(2)}` : path);

/** Removes heredoc bodies and PowerShell here-strings, keeping the rest of the line that opens them. */
const withoutHereDocs = (command) =>
  command
    .replace(/<<-?\s*(['"]?)([A-Za-z_][\w.-]*)\1([^\n]*)\n(?:[\s\S]*?\n)?[ \t]*\2[ \t]*(?=\r?\n|$)/g, '$3\n')
    .replace(/@'[\s\S]*?\n'@/g, " '' ")
    .replace(/@"[\s\S]*?\n"@/g, ' "" ');

/** Splits a command line into simple commands, each a list of words with quotes and redirections resolved. */
function simpleCommands(command, powershell) {
  const escape = powershell ? '`' : '\\';
  const commands = [];
  let words = [];
  let word = null;
  let dropNextWord = false;
  const add = (text) => {
    word = (word ?? '') + text;
  };
  const endWord = () => {
    if (word === null) return;
    if (dropNextWord) dropNextWord = false;
    else words.push(word);
    word = null;
  };
  const endCommand = () => {
    endWord();
    dropNextWord = false;
    if (words.length > 0) commands.push(words);
    words = [];
  };
  const openBraces = (text) => text.split('{').length > text.split('}').length;

  for (let i = 0; i < command.length; i += 1) {
    const ch = command[i];
    if (ch === escape) {
      const next = command[i + 1];
      i += 1;
      if (next === '\r' && command[i + 1] === '\n') i += 1;
      else if (next !== undefined && next !== '\n') add(next);
    } else if (ch === "'") {
      let from = i + 1;
      let text = '';
      for (;;) {
        const end = command.indexOf("'", from);
        if (end < 0) {
          text += command.slice(from);
          from = command.length;
          break;
        }
        text += command.slice(from, end);
        from = end + 1;
        if (!(powershell && command[from] === "'")) break;
        text += "'";
        from += 1;
      }
      add(text);
      i = from - 1;
    } else if (ch === '"') {
      let j = i + 1;
      let text = '';
      while (j < command.length && command[j] !== '"') {
        const escapes = command[j] === escape && j + 1 < command.length && (powershell || '$`"\\\n'.includes(command[j + 1]));
        text += escapes ? command[j + 1] : command[j];
        j += escapes ? 2 : 1;
      }
      add(text);
      i = j;
    } else if (ch === ' ' || ch === '\t' || ch === '\r' || (ch === '`' && !powershell)) {
      endWord();
    } else if ('\n;|&()'.includes(ch) || (ch === '{' && word === null) || (ch === '}' && !(word !== null && openBraces(word)))) {
      endCommand();
    } else if (ch === '#' && word === null) {
      const end = command.indexOf('\n', i);
      i = end < 0 ? command.length : end - 1;
    } else if (ch === '<' || ch === '>') {
      if (word !== null && /^\d+$/.test(word)) word = null;
      else endWord();
      while ('<>&'.includes(command[i + 1] ?? ' ')) i += 1;
      dropNextWord = true;
    } else {
      add(ch);
    }
  }
  endCommand();
  return commands;
}

const currentBranch = (dir, state) =>
  state.branches.has(dir) ? state.branches.get(dir) : git(dir, 'symbolic-ref', '--quiet', '--short', 'HEAD');

const previousBranch = (dir) => git(dir, 'rev-parse', '--abbrev-ref', '@{-1}') ?? undefined;

/** The branch `git switch <args>` leaves checked out: a name, null when detached, undefined when it cannot be told. */
function afterSwitch(args, dir) {
  for (let i = 0; i < args.length; i += 1) {
    const arg = args[i];
    if (/^(?:-[a-zA-Z]*[cC]|--create|--force-create|--orphan)$/.test(arg)) return args[i + 1];
    if (arg === '-d' || arg === '--detach') return null;
    if (arg === '-') return previousBranch(dir);
    if (!arg.startsWith('-')) return arg;
  }
  return undefined;
}

/** The same for `git checkout <args>`, which also restores files: `checkout -- a.md`, `checkout main -- a.md`, `checkout a.md`. */
function afterCheckout(args, dir) {
  const named = [];
  let separator = -1;
  for (let i = 0; i < args.length && separator < 0; i += 1) {
    const arg = args[i];
    if (arg === '--') separator = i;
    else if (/^(?:-[a-zA-Z]*[bB]|--orphan)$/.test(arg)) return args[i + 1];
    else if (arg === '-d' || arg === '--detach') return null;
    else if (arg === '-') named.push(previousBranch(dir) ?? '-');
    else if (!arg.startsWith('-')) named.push(arg);
  }
  if (named.length !== 1) return undefined;
  if (separator >= 0) return separator === args.length - 1 ? named[0] : undefined;
  const [name] = named;
  if (PROTECTED.has(name) || git(dir, 'show-ref', '--verify', '--quiet', `refs/heads/${name}`) !== null) return name;
  return existsSync(resolve(dir, name)) ? undefined : name;
}

function checkPush(args, dir, state) {
  const flags = [];
  const positional = [];
  for (let i = 0; i < args.length; i += 1) {
    if (args[i] === '-o') i += 1;
    else if (args[i].startsWith('-')) flags.push(args[i]);
    else positional.push(args[i]);
  }
  const branch = currentBranch(dir, state);
  const nameOf = (ref) => {
    const short = ref.replace(/^refs\/heads\//, '');
    return short === 'HEAD' || short === '@' ? branch ?? short : short;
  };
  const refspecs = positional.slice(1).map((ref) => {
    const plain = ref.replace(/^\+/, '');
    const [source, target = source] = plain.split(':');
    return { forced: ref.startsWith('+'), deletes: plain.startsWith(':'), source: nameOf(source), target: nameOf(target) };
  });

  const everything = flags.includes('--all') || flags.includes('--branches');
  const implicit = refspecs.length === 0 && !everything && PROTECTED.has(branch);
  const protectedTargets = refspecs.filter((ref) => PROTECTED.has(ref.target));
  const forced = flags.some((flag) => flag === '--force' || flag === '--mirror' || /^-[a-zA-Z]*f[a-zA-Z]*$/.test(flag)) || refspecs.some((ref) => ref.forced);
  const leased = flags.some((flag) => flag.startsWith('--force-'));
  const deletes = flags.includes('--delete') || flags.includes('-d') || refspecs.some((ref) => ref.deletes);

  if (forced) {
    return 'Blocked: a forced push (`--force`, `-f`, `--mirror` or a `+` refspec) can destroy commits on the remote. On your own branch use `--force-with-lease`; never force the default branch.';
  }
  if ((leased || deletes) && (protectedTargets.length > 0 || implicit)) {
    return 'Blocked: this would force-push to or delete the default branch. Ask the owner; this is not done from a session.';
  }
  if (protectedTargets.some((ref) => ref.source !== ref.target)) {
    return 'Blocked: this pushes another branch onto the default branch. Open a pull request instead; the owner merges.';
  }

  const candidates = everything ? [...PROTECTED] : [...new Set([...protectedTargets.map((ref) => ref.target), ...(implicit ? [branch] : [])])];
  const remote = positional[0] || git(dir, 'config', '--get', `branch.${branch}.remote`) || 'origin';
  for (const name of candidates) {
    const ahead = Number(git(dir, 'rev-list', '--count', `refs/remotes/${remote}/${name}..refs/heads/${name}`) ?? 0);
    if (ahead > 0) {
      return (
        `Blocked: local "${name}" has ${ahead} commit(s) that the remote does not have, and this would push them straight to the default branch. ` +
        'Move them to a branch and open a pull request; the owner merges.'
      );
    }
  }
  return null;
}

function checkGit(args, state) {
  let dir = state.dir;
  let i = 0;
  for (; i < args.length && args[i].startsWith('-'); i += 1) {
    if (args[i] === '-C') {
      dir = resolve(dir, native(args[i + 1] ?? '.'));
      i += 1;
    } else if (GIT_OPTIONS_WITH_VALUE.has(args[i])) {
      i += 1;
    }
  }
  const subcommand = args[i];
  const rest = args.slice(i + 1);

  if (subcommand === 'switch' || subcommand === 'checkout') {
    const branch = subcommand === 'switch' ? afterSwitch(rest, dir) : afterCheckout(rest, dir);
    if (branch !== undefined) state.branches.set(dir, branch);
    return null;
  }
  if (subcommand === 'commit') {
    const branch = currentBranch(dir, state);
    const hasCommits = git(dir, 'rev-parse', '--verify', '--quiet', 'HEAD') !== null;
    if (hasCommits && PROTECTED.has(branch)) {
      return (
        `Blocked: this would commit on "${branch}". Work never goes straight to the default branch in this repository. ` +
        'Create a branch first (for example `git switch -c feat/s-NNN-short-name`), then commit there.'
      );
    }
    return null;
  }
  if (subcommand === 'push') return checkPush(rest, dir, state);
  return null;
}

function checkCommandLine(command, powershell, state, depth) {
  for (const words of simpleCommands(withoutHereDocs(command), powershell)) {
    let start = 0;
    while (start < words.length && (PREFIXES.has(words[start].toLowerCase()) || /^[A-Za-z_]\w*=/.test(words[start]))) start += 1;
    if (start >= words.length) continue;
    const program = words[start].split(/[\\/]/).pop().toLowerCase().replace(/\.exe$/, '');
    const args = words.slice(start + 1);
    let reason = null;

    if (CHANGE_DIR.has(program)) {
      const target = args.find((arg) => !arg.startsWith('-'));
      const next = target ? resolve(state.dir, native(target)) : state.dir;
      if (existsSync(next)) state.dir = next;
    } else if (SHELLS.has(program) && depth < 3) {
      const flag = args.findIndex((arg) => /^(?:-[a-z]*c|-command|\/c)$/i.test(arg));
      const inner = program === 'eval' ? args : flag >= 0 ? args.slice(flag + 1) : [];
      if (inner.length > 0) reason = checkCommandLine(inner.join(' '), POWERSHELL_LIKE.has(program), state, depth + 1);
    } else if (program === 'git') {
      reason = checkGit(args, state);
    }
    if (reason) return reason;
  }
  return null;
}

/** Returns the reason to block this tool call, or null to allow it. */
export function decide(input) {
  if (input?.tool_name !== 'Bash' && input?.tool_name !== 'PowerShell') return null;
  const command = String(input?.tool_input?.command ?? '');
  if (command.includes(SELF_TEST_MARKER)) {
    return 'guard-git self-test: the hook is active and blocked this command as designed.';
  }
  if (!/\bgit\b/i.test(command)) return null;
  const state = { dir: resolve(native(input.cwd ?? process.cwd())), branches: new Map() };
  return checkCommandLine(command, input.tool_name === 'PowerShell', state, 0);
}

function selfTest() {
  const repo = mkdtempSync(join(tmpdir(), 'mahalli-guard-'));
  const elsewhere = mkdtempSync(join(tmpdir(), 'mahalli-guard-cwd-'));
  const run = (...args) => spawnSync('git', ['-C', repo, ...args], { encoding: 'utf8', windowsHide: true });
  const commitAs = (message) => run('-c', 'user.name=self-test', '-c', 'user.email=self-test@example.invalid', 'commit', '-q', '--allow-empty', '-m', message);
  const bash = (command, cwd = repo) => ({ tool_name: 'Bash', tool_input: { command }, cwd });
  const powershell = (command, cwd = repo) => ({ tool_name: 'PowerShell', tool_input: { command }, cwd });
  const forBash = (path) => path.replaceAll('\\', '/');
  const results = [];
  const extra = [];
  const expect = (name, input, blocked) => {
    const reason = decide(input);
    results.push({ name, ok: (reason !== null) === blocked, reason });
  };

  try {
    run('init', '-q', '-b', 'main');
    writeFileSync(join(repo, 'README.md'), 'self-test\n');
    expect('first commit on an empty main is allowed', bash('git commit -m "chore: first commit"'), false);
    commitAs('init');

    // On main, with one commit.
    expect('commit on main is blocked', bash('git add -A && git commit -m "x"'), true);
    expect('commit on main from PowerShell is blocked', powershell('git commit -m "x"'), true);
    expect('commit inside a PowerShell block is blocked', powershell('git add -A; if ($?) { git commit -m "x" }'), true);
    expect('a quoted git.exe path with the call operator is read', powershell('& "C:\\Program Files\\Git\\cmd\\git.exe" commit -m "x"'), true);
    expect('a quoted git.exe path in Bash is read', bash('"C:/Program Files/Git/cmd/git.exe" commit -m "x"'), true);
    expect('commit with -C on main from another folder is blocked', bash(`git -C "${forBash(repo)}" commit -m "x"`, elsewhere), true);
    expect('cd into the repository then commit on main is blocked', bash(`cd "${forBash(repo)}" && git commit -m "x"`, elsewhere), true);
    expect('commit with quoted -c options on main is blocked', bash('git -c user.name="Dev Name" -c user.email="d@example.invalid" commit -m "x"'), true);
    expect('restoring a file then committing on main is blocked', bash('git checkout -- README.md && git commit -m "x"'), true);
    expect('checkout of a file name then committing on main is blocked', bash('git checkout README.md && git commit -am "x"'), true);
    expect('commit after a redirection is still read', bash('git add -A 2>&1 && git commit -m "x" 2>&1 | tail -3'), true);
    expect('commit inside bash -c is read', bash('bash -c "git commit -m x"'), true);
    expect('branch then commit in one command is allowed', bash('git switch -c feat/s-001-x && git commit -m "x"'), false);
    expect('checkout -b then commit in one command is allowed', bash('git checkout -q -b feat/s-001-x && git commit -m "x"'), false);
    expect('git commit-graph on main is allowed', bash('git commit-graph write'), false);
    expect('git status is allowed', bash('git status --short'), false);
    expect('a non-shell tool is allowed', { tool_name: 'Edit', tool_input: { file_path: 'a.md' }, cwd: repo }, false);
    expect('push --force-with-lease from main is blocked', bash('git push --force-with-lease'), true);

    // On a feature branch.
    run('switch', '-q', '-c', 'feat/s-001-x');
    expect('commit on a feature branch is allowed', bash('git commit -m "feat: x"'), false);
    expect('switching to main then committing is blocked', bash('git switch main; git commit -m "x"'), true);
    expect('switch -q main then commit is blocked', bash('git switch -q main && git commit -m "x"'), true);
    expect('checkout -q main then commit is blocked', bash('git checkout -q main && git commit -m "x"'), true);
    expect('switch - back to main then commit is blocked', bash('git switch - && git commit -m "x"'), true);
    expect('restoring a file from main then committing on a branch is allowed', bash('git checkout main -- README.md && git commit -m "fix: restore"'), false);
    expect('words inside a commit message are ignored', bash('git commit -m "docs: say that git push --force is blocked"'), false);
    expect('git named as an argument is not a command', bash('echo run git push --force later'), false);
    expect('heredoc message is ignored', bash("git commit -F - <<'EOF'\nnever git push --force origin main\nEOF"), false);
    expect('heredoc with a dash in its delimiter is ignored', bash("git commit -F - <<'END-MSG'\nnever git push --force origin main\nEND-MSG"), false);
    expect('a command after a heredoc is still read', bash("cat > note.txt <<EOF\ntext\nEOF\ngit push --force"), true);
    expect('a PowerShell here-string message is ignored', powershell("git commit -m @'\nnever git push --force origin main\n'@"), false);
    expect('push of a feature branch is allowed', bash('git push -u origin feat/s-001-x'), false);
    expect('push --force is blocked', bash('git push --force origin feat/s-001-x'), true);
    expect('push -f is blocked', bash('git push -f'), true);
    expect('push --force in a subshell is blocked', bash('(git push --force)'), true);
    expect('push --force inside bash -c is blocked', bash('bash -c "git push --force"'), true);
    expect('a plus refspec is a forced push', bash('git push origin +feat/s-001-x'), true);
    expect('push --force-with-lease on a feature branch is allowed', bash('git push --force-with-lease origin feat/s-001-x'), false);
    expect('pushing a branch onto main is blocked', bash('git push origin feat/s-001-x:main'), true);
    expect('pushing HEAD onto main from a branch is blocked', bash('git push origin HEAD:main'), true);
    expect('deleting main on the remote is blocked', bash('git push origin --delete main'), true);
    expect('deleting main with an empty source is blocked', bash('git push origin :main'), true);
    expect('the self-test marker is blocked', bash(`echo ${SELF_TEST_MARKER}`), true);

    // The default branch and its remote copy.
    const remote = mkdtempSync(join(tmpdir(), 'mahalli-guard-remote-'));
    extra.push(remote);
    spawnSync('git', ['init', '-q', '--bare', '-b', 'main', remote], { windowsHide: true });
    run('remote', 'add', 'origin', remote);
    run('switch', '-q', 'main');
    expect('the first push of main is allowed', bash('git push -u origin main'), false);
    run('push', '-q', '-u', 'origin', 'main');
    expect('pushing main when the remote already has it is allowed', bash('git push'), false);
    commitAs('local only');
    expect('pushing a main that is ahead of the remote is blocked', bash('git push'), true);
    expect('pushing a main that is ahead is blocked when named', bash('git push origin main'), true);
    expect('... with a redirection', bash('git push 2>&1'), true);
    expect('... with a redirection and a pipe', bash('git push 2>&1 | tail -3'), true);
    expect('... as HEAD', bash('git push origin HEAD'), true);
    expect('... as HEAD with -u', bash('git push -u origin HEAD'), true);
    expect('... as @', bash('git push origin @'), true);
    expect('... with quoted words', bash('git push "origin" "main"'), true);
    expect('... with a push option', bash('git push -o ci.skip origin main'), true);
    expect('... from PowerShell with a redirection', powershell('git push 2>$null'), true);
    expect('push --all with a main that is ahead is blocked', bash('git push --all origin'), true);
    run('switch', '-q', 'feat/s-001-x');
    expect('pushing a feature branch is still allowed', bash('git push -u origin feat/s-001-x'), false);
    expect('pushing a feature branch as HEAD is allowed', bash('git push -u origin HEAD 2>&1'), false);

    // End to end: the script reads JSON on stdin and answers with its exit code.
    const self = fileURLToPath(import.meta.url);
    const viaStdin = (input) => spawnSync(process.execPath, [self], { input: JSON.stringify(input), encoding: 'utf8' });
    const blocked = viaStdin(bash('git push --force'));
    results.push({ name: 'end to end: a blocked call exits 2 with a message', ok: blocked.status === 2 && blocked.stderr.includes('Blocked') });
    results.push({ name: 'end to end: an allowed call exits 0', ok: viaStdin(bash('git status')).status === 0 });
    const garbage = spawnSync(process.execPath, [self], { input: 'not json', encoding: 'utf8' });
    results.push({ name: 'end to end: unreadable input allows the call', ok: garbage.status === 0 });
  } finally {
    rmSync(repo, { recursive: true, force: true });
    rmSync(elsewhere, { recursive: true, force: true });
    for (const folder of extra) rmSync(folder, { recursive: true, force: true });
  }

  const failed = results.filter((result) => !result.ok);
  for (const result of failed) console.error(`ERROR ${result.name}${result.reason ? ` (got: ${result.reason})` : ''}`);
  console.log(`guard-git self-test: ${results.length - failed.length} of ${results.length} cases pass`);
  process.exit(failed.length === 0 ? 0 : 1);
}

if (process.argv.includes('--self-test')) {
  selfTest();
} else {
  let reason = null;
  try {
    reason = decide(JSON.parse(readFileSync(0, 'utf8')));
  } catch {
    reason = null;
  }
  if (reason) {
    console.error(reason);
    process.exit(2);
  }
}
