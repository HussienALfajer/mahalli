# Claude Code project-configuration surface (official docs, state as of December 2026)

Scope note: every finding below comes from Anthropic's official Claude Code documentation at `code.claude.com/docs` (fetched 22-23 December 2026; version numbers in the docs reach v2.1.354). No third-party sources were used. Where a page was too long to read in full, or was read through a summarising fetch, the affected details are listed under that section's Gaps. Target context for the inferences: a greenfield, offline-first, Arabic RTL app, solo developer, Windows 11, Claude Code Desktop app, Claude Opus 5.6.

## 1. Memory and instructions: CLAUDE.md, imports, `.claude/rules/`, AGENTS.md, `/init`, `/memory`, auto memory

### Takeaway
Project instructions live in a short root `CLAUDE.md` (target under 200 lines) that is loaded in full into every session as context (not enforcement), with path-scoped detail pushed into `.claude/rules/*.md` and procedures into skills. Anthropic's current guidance is to write down only what Claude cannot discover by reading the repo (exact commands, misleading spots, decisions, things corrected twice) and to stop describing architecture, using ALL CAPS emphasis, or writing "IMPORTANT".

### Cited Findings
- CLAUDE.md locations, loaded broadest to most specific: managed policy (`C:\Program Files\ClaudeCode\CLAUDE.md` on Windows; `/Library/Application Support/ClaudeCode/CLAUDE.md` on macOS; `/etc/claude-code/CLAUDE.md` on Linux/WSL), user (`~/.claude/CLAUDE.md`), project (`./CLAUDE.md` or `./.claude/CLAUDE.md`), local (`./CLAUDE.local.md`, which you must add to `.gitignore` yourself). — [Source](https://code.claude.com/docs/en/memory.md)
- At launch Claude Code loads `CLAUDE.md` and `CLAUDE.local.md` from the working directory and every ancestor directory; all are concatenated (not overridden), ordered from the highest directory down to the working directory, and within one directory `CLAUDE.local.md` is appended after `CLAUDE.md`. — [Source](https://code.claude.com/docs/en/memory.md)
- `CLAUDE.md` files in subdirectories are not loaded at launch; they load on demand when Claude reads, writes or edits a file in that subdirectory. — [Source](https://code.claude.com/docs/en/memory.md)
- CLAUDE.md content is delivered as a user message after the system prompt, not as part of the system prompt; it is context Claude reads, not enforced configuration. `--append-system-prompt` is the system-prompt-level alternative. — [Source](https://code.claude.com/docs/en/memory.md)
- Block-level HTML comments (`<!-- ... -->`) in CLAUDE.md are stripped before injection, so they can hold maintainer notes at no context cost; comments inside code blocks are preserved. — [Source](https://code.claude.com/docs/en/memory.md)
- Size guidance: "target under 200 lines per CLAUDE.md file". Files over 4 MiB are skipped; `/status` warns at 40,000 characters per file on a 200K window; on-demand instruction files (subdirectory CLAUDE.md, path-scoped rules) are truncated at 40,000 characters on a 200K window and at 150,000 characters on later 1M-window models (v2.1.309+). — [Source](https://code.claude.com/docs/en/memory.md)
- Rule of thumb from the feature overview: "Keep CLAUDE.md under 200 lines. If it's growing, move reference content to skills or split into `.claude/rules/` files." — [Source](https://code.claude.com/docs/en/features-overview.md)
- Style: concrete, verifiable instructions ("Use 2-space indentation", "Run `npm test` before committing"), markdown headers and bullets, no contradictions between files. — [Source](https://code.claude.com/docs/en/memory.md)
- What to put in: "Only write down what Claude can't find by reading the repo, or what it would otherwise spend time rediscovering every session": exact test/typecheck/lint commands and how to run a single test file, places where the code is misleading, decisions not recorded in the repo, anything you corrected twice. — [Source](https://code.claude.com/docs/en/best-practices.md)
- What to leave out: the docs' "What you can stop doing" table lists describing your architecture and file layout in `CLAUDE.md` ("Claude reads the repo itself. Only write down what isn't in there."), IMPORTANT/ALL-CAPS emphasis (it now makes Claude over-apply the line), "think hard" phrases (effort level is the control), and "keep going / don't be lazy" phrases. — [Source](https://code.claude.com/docs/en/best-practices.md)
- "If Claude keeps ignoring a line that is in `CLAUDE.md`, adding IMPORTANT probably won't fix it." — [Source](https://code.claude.com/docs/en/best-practices.md)
- Official minimal CLAUDE.md shape has three headings: `# Commands` (install, run one test file, typecheck), `# Conventions` (e.g. "Use the error helpers in src/lib/errors.ts, never throw raw strings"), `# Gotchas` (e.g. "Integration tests need DATABASE_URL set, see .env.example"). — [Source](https://code.claude.com/docs/en/best-practices.md)
- When to add a line: Claude made the same mistake twice, a review caught something it should have known, you typed the same correction again, or a new teammate would need the same context. Multi-step procedures belong in a skill; instructions for one part of the codebase belong in a path-scoped rule. — [Source](https://code.claude.com/docs/en/memory.md)
- "Put guardrails in hooks. An instruction like 'never edit `.env`' in CLAUDE.md or a skill is a request, not a guarantee." — [Source](https://code.claude.com/docs/en/features-overview.md)
- Imports: `@path/to/file` inside CLAUDE.md; relative paths resolve against the importing file; recursion limit is four hops; imported files still load in full at launch, so imports do not reduce context cost. — [Source](https://code.claude.com/docs/en/memory.md)
- Windows import rule: use forward slashes (`@C:/Users/me/docs/api-conventions.md`); a path written with backslashes is not loaded. Paths with spaces need a backslash escape, quoted paths are not imported, and `@` references inside code spans or code fences are skipped (so write `` `@README.md` `` to mention a file without importing it). — [Source](https://code.claude.com/docs/en/memory.md)
- Imports that point outside the working directory trigger a one-time approval dialog in an interactive terminal session. — [Source](https://code.claude.com/docs/en/memory.md)
- `.claude/rules/`: every `.md` file is discovered recursively. A rule with no `paths` frontmatter loads at launch "with the same priority as `.claude/CLAUDE.md`"; a rule with `paths` loads only when Claude reads, writes or edits a matching file. `paths` is the only frontmatter field read for rules (YAML list or comma-separated string). — [Source](https://code.claude.com/docs/en/memory.md)
- Rule `paths` glob examples: `**/*.ts`, `src/**/*`, `*.md` (any depth), `/*.md` (base directory only), `src/components/*.tsx`, brace expansion `src/**/*.{ts,tsx}`. Patterns are relative to the directory containing the rule's `.claude` folder. A rule whose YAML is invalid loads as if it had no `paths` (i.e. always). — [Source](https://code.claude.com/docs/en/memory.md)
- A path-scoped rule does not fire when a file is changed through a shell command such as `sed -i`; it fires on the Read/Write/Edit tools (and `cat`/`head` of a single file). — [Source](https://code.claude.com/docs/en/memory.md)
- User-level rules in `~/.claude/rules/` load before project rules. — [Source](https://code.claude.com/docs/en/memory.md)
- AGENTS.md is read natively from v2.1.277, but only as a fallback: it is read when no `CLAUDE.md`, `.claude/CLAUDE.md` or `CLAUDE.local.md` exists in the working directory or above (`~/.claude/CLAUDE.md`, managed files and rules do not count). `AGENTS.md` and `.claude/AGENTS.md` are read; `AGENTS.local.md`, `AGENTS.override.md` and `.agents/` are not. — [Source](https://code.claude.com/docs/en/memory.md)
- The "Project instructions" setting has four values: `claude-md-or-agents-md` (default), `claude-md-and-agents-md`, `claude-md`, `managed-only`. — [Source](https://code.claude.com/docs/en/memory.md)
- To share one instruction file with other agents, the documented pattern is a `CLAUDE.md` that contains `@AGENTS.md` plus a Claude-specific section. On Windows the docs prefer this import over a symlink, because symlinks need Administrator or Developer Mode and git checks a symlink out as plain text unless `core.symlinks` is on. — [Source](https://code.claude.com/docs/en/memory.md)
- `/init` generates a starting CLAUDE.md (build commands, test instructions, conventions), or suggests improvements when one exists; it also reads `.cursor/rules/`, `.cursorrules` and `.github/copilot-instructions.md`. Setting `CLAUDE_CODE_NEW_INIT=1` switches to an interactive multi-phase flow that asks which artifacts to create (CLAUDE.md, skills, hooks) and presents a reviewable proposal. — [Source](https://code.claude.com/docs/en/memory.md)
- `/memory` lists the loaded CLAUDE.md, CLAUDE.local.md and memory files, opens them in an editor, toggles auto memory and opens the auto-memory folder. Saying "remember X" saves to auto memory; say "add this to CLAUDE.md" to write to CLAUDE.md instead. — [Source](https://code.claude.com/docs/en/memory.md)
- Auto memory is on by default for local sessions and is stored at `~/.claude/projects/<project>/memory/` (keyed by git repository, shared across its worktrees). `MEMORY.md` is the index (first 200 lines or 25KB loaded at session start); topic files are read on demand. Controls: `autoMemoryEnabled`, `autoMemoryDirectory`, env `CLAUDE_CODE_DISABLE_AUTO_MEMORY=1`. — [Source](https://code.claude.com/docs/en/memory.md)
- Auto memory is machine-local and not committed (the file reference marks `projects/<project>/memory/` as not committed, alongside `settings.local.json` and `~/.claude.json`). — [Source](https://code.claude.com/docs/en/claude-directory.md)
- After `/compact`, the project-root CLAUDE.md is re-read from disk and re-injected; on-demand files reload when next triggered. — [Source](https://code.claude.com/docs/en/memory.md)
- Diagnostics: `/context all` shows a "Memory files" group; `/doctor prompt-audit` (v2.1.283+) audits CLAUDE.md, CLAUDE.local.md, AGENTS.md, rules, skills, commands, subagents and output styles and proposes trims (it cuts directory layouts, dependency lists and architecture overviews, and keeps pitfalls, rationale and conventions that differ from defaults). — [Source](https://code.claude.com/docs/en/memory.md)
- `claudeMdExcludes` (globs on absolute paths) skips named instruction files; `includeGitInstructions` and `attribution` are the settings to adjust when CLAUDE.md commit/PR rules conflict with Claude Code's built-in git instructions. — [Source](https://code.claude.com/docs/en/memory.md)
- `.claudeignore` has no effect; use `Read(...)` deny rules to keep files away from Claude. — [Source](https://code.claude.com/docs/en/permissions.md)
- Context cost by feature: CLAUDE.md and output styles are paid on every request; skill descriptions on every request and bodies only on use; MCP tool names at start with schemas deferred; subagents run in isolated context; hooks cost nothing unless they return output. — [Source](https://code.claude.com/docs/en/features-overview.md)

### Inferences
- For the target project the day-one layout is: a root `CLAUDE.md` of roughly 40-80 lines (commands per platform target, RTL/Arabic conventions that differ from framework defaults, offline-first invariants, gotchas), plus `.claude/rules/*.md` files with `paths` for areas such as database/sync code, UI/RTL components and Android- or Windows-specific code. An architecture tour in CLAUDE.md contradicts current guidance.
- Because CLAUDE.md is advisory, anything that must never happen (editing secrets, committing to the default branch, touching generated migrations) should be a permission `deny` rule or a hook, not a CLAUDE.md sentence.
- If other agents (Codex, Cursor) may be used on the repo, create `AGENTS.md` as the shared file and a `CLAUDE.md` containing `@AGENTS.md`; do not rely on AGENTS.md alone once any CLAUDE.md exists, because the fallback then stops applying.
- `CLAUDE.local.md` and `.claude/settings.local.json` should be in `.gitignore` from the first commit.
- Auto memory will accumulate project learnings outside the repository; for a solo developer on one machine that is acceptable, but anything that must survive a reinstall or reach cloud sessions belongs in committed files.

### Gaps
- The sub-sections of memory.md on managed `claudeMd` deployment and Cowork behaviour were not relevant and are not summarised here.
- No official statement was found on whether CLAUDE.md content should be written in English or in the user's language (relevant for an Arabic project); the `language` setting exists (see section 4) but its exact behaviour was only seen at index level.
- The Anthropic blog post linked from the docs (`https://claude.com/blog/steering-claude-code-skills-hooks-rules-subagents-and-more`) was not fetched.

## 2. Skills: `.claude/skills/<name>/SKILL.md`, frontmatter, discovery, legacy commands

### Takeaway
A skill is a directory with a `SKILL.md` (YAML frontmatter plus instructions); only its name and description sit in context until it is invoked, at which point the body loads and stays for the session. Skills are the current mechanism for repeatable procedures and custom slash commands; `.claude/commands/*.md` still works but is the legacy form.

### Cited Findings
- Locations: personal `~/.claude/skills/<name>/SKILL.md`, project `.claude/skills/<name>/SKILL.md`, nested `<subdir>/.claude/skills/` (loaded when the session starts in or below that directory or first touches files there), plugin `<plugin>/skills/<name>/SKILL.md` (invoked as `/plugin-name:skill-name`), plus managed/enterprise. On a name clash the order is enterprise > personal > project. — [Source](https://code.claude.com/docs/en/skills.md)
- Legacy `.claude/commands/<name>.md` files keep working and accept the same frontmatter except `name` and `paths`; if a skill and a command share a name, the skill wins; new work should use skills. — [Source](https://code.claude.com/docs/en/skills.md)
- Documented skill frontmatter keys: `name`, `description`, `when_to_use`, `argument-hint`, `arguments`, `disable-model-invocation`, `user-invocable`, `allowed-tools`, `disallowed-tools`, `model`, `effort`, `context`, `agent`, `background`, `hooks`, `paths`, `shell`, `metadata`, `license`, `compatibility`. — [Source](https://code.claude.com/docs/en/claude-directory.md)
- All fields are optional (`description` recommended); `name` defaults to the directory name; unknown keys are silently ignored; invalid YAML makes the skill load with no fields set. — [Source](https://code.claude.com/docs/en/skills.md)
- `description` plus `when_to_use` is what Claude uses to decide when to load a skill; the combined listing entry is truncated at 1,536 characters, so the key use case goes first. — [Source](https://code.claude.com/docs/en/skills.md)
- Invocation control: default is both user (`/name`) and Claude; `disable-model-invocation: true` makes it user-only and also removes its description from context; `user-invocable: false` makes it Claude-only. — [Source](https://code.claude.com/docs/en/skills.md)
- `context: fork` runs the skill in a subagent, with `agent` selecting `Explore`, `Plan`, `general-purpose` (default) or a custom agent, and `background` (default true) controlling whether the fork runs in the background. — [Source](https://code.claude.com/docs/en/skills.md)
- `shell` accepts `bash` or `powershell`; the default is bash, or PowerShell on Windows when Git Bash is not installed. A skill with `shell: bash` on Windows without Git Bash fails with an error saying Git Bash was not found. — [Source](https://code.claude.com/docs/en/skills.md)
- Substitutions available in a skill body: `$ARGUMENTS`, `$ARGUMENTS[N]`, `$N`, named `$name` arguments, `${CLAUDE_SESSION_ID}`, `${CLAUDE_EFFORT}`, `${CLAUDE_SKILL_DIR}`, `${CLAUDE_PROJECT_DIR}`. — [Source](https://code.claude.com/docs/en/skills.md)
- Dynamic context injection: inline `` !`command` `` and fenced ` ```! ` blocks run before the skill reaches Claude; a failing command aborts the invocation; `disableSkillShellExecution` turns the feature off. — [Source](https://code.claude.com/docs/en/skills.md)
- Size and structure: keep `SKILL.md` under 500 lines and move reference material into supporting files (`reference.md`, `examples.md`, `scripts/`) that Claude reads only when needed. — [Source](https://code.claude.com/docs/en/skills.md)
- The invoked body stays in context as one message for the rest of the session, so write it as standing instructions; after compaction the most recent invocation of each skill is re-attached with only its first 5,000 tokens (25,000 tokens combined), so key instructions go at the top. — [Source](https://code.claude.com/docs/en/skills.md)
- Listing budget: skill descriptions share 1% of the context window (`skillListingBudgetFraction`); when it overflows, the least-invoked descriptions are dropped first. `/doctor`, `/skill-doctor` (v2.1.252+) and `/context` show what was dropped. — [Source](https://code.claude.com/docs/en/skills.md)
- Permission rules for skills use `Skill`, `Skill(commit)`, `Skill(review-pr *)`; a skill's `allowed-tools` grant ends after the next user message. — [Source](https://code.claude.com/docs/en/skills.md)
- Bundled skills include `/doctor`, `/code-review`, `/batch`, `/debug`, `/loop`, `/claude-api`, `/simplify`, `/ship`, `/steward`, `/init`, `/security-review`, `/skill-doctor`, `/run`, `/verify`, `/run-skill-generator`, `/workflow-authoring`; a project skill named `doctor` replaces `/doctor`, while user skills named `ship`, `ship-local` or `steward` do not load. — [Source](https://code.claude.com/docs/en/skills.md)
- `.claude/skills/` is watched for changes (no restart needed); `/reload-skills` forces a reload; `claude plugin validate .claude/skills` (v2.1.233+) validates skill files. — [Source](https://code.claude.com/docs/en/skills.md)
- Troubleshooting guidance: a skill that does not trigger needs the words a user would say in its description; a skill that triggers too often needs a narrower description or `disable-model-invocation: true`. — [Source](https://code.claude.com/docs/en/skills.md)
- Official example: a release procedure as `.claude/skills/release/SKILL.md` with `disable-model-invocation: true` so only the user can start it. — [Source](https://code.claude.com/docs/en/best-practices.md)
- When to create one: the same prompt typed repeatedly becomes a user-invocable skill; a playbook pasted for the third time becomes a skill. — [Source](https://code.claude.com/docs/en/features-overview.md)
- Skills and custom commands work in `claude -p`: start the prompt with `/skill-name`. — [Source](https://code.claude.com/docs/en/headless.md)

### Inferences
- For a greenfield repo, start with zero or one skill and add them when a prompt repeats; candidates for this project are "add a new screen with RTL checklist", "create a database migration", "release build for Android/Windows", each with `disable-model-invocation: true` when it has side effects.
- On Windows, any skill that injects shell output should declare `shell: powershell` unless Git for Windows is a documented prerequisite of the repo; mixing both silently changes behaviour between machines.
- Descriptions should be written in the language the developer will prompt in (or include those keywords), since matching is on the description text; this is an inference, the docs do not address non-English prompting.

### Gaps
- The skills page was read through a summarising fetch for its first 100K characters; per-field default values other than those listed above were not individually verified.
- The cross-product authoring guide (`https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices`) was not fetched.
- Exact semantics of `arguments`, `metadata`, `license`, `compatibility` were not captured.

## 3. Subagents: `.claude/agents/*.md`, frontmatter, built-ins, delegation

### Takeaway
A subagent is a markdown file whose frontmatter defines name, description, tools and model and whose body is the system prompt; it runs in its own context and returns a summary. Current guidance is to use subagents for isolation of noisy side-tasks and parallel work, not as a default way to "protect context" or get better answers.

### Cited Findings
- Scope priority: managed > `--agents` CLI JSON > project `.claude/agents/` > user `~/.claude/agents/` > plugin `agents/`. Project agents win over personal ones with the same name. — [Source](https://code.claude.com/docs/en/sub-agents.md)
- File format: markdown with YAML frontmatter; the body is the subagent's system prompt; `name` and `description` are required; unknown fields are silently ignored. — [Source](https://code.claude.com/docs/en/sub-agents.md)
- Documented agent frontmatter keys: `name`, `description`, `tools`, `disallowedTools`, `model`, `permissionMode`, `maxTurns`, `autoCompactWindow`, `skills`, `mcpServers`, `hooks`, `memory`, `background`, `effort`, `isolation`, `color`, `initialPrompt`, `omitClaudeMd`, `experimental`. — [Source](https://code.claude.com/docs/en/claude-directory.md)
- `tools` is an allowlist and `disallowedTools` a denylist applied first; `model` accepts `sonnet`, `opus`, `haiku`, `fable`, a full model ID or `inherit`; `memory` accepts `user`, `project` or `local`; `isolation: worktree` gives the agent its own git worktree. — [Source](https://code.claude.com/docs/en/sub-agents.md)
- `memory: project` stores the agent's persistent memory in `.claude/agent-memory/<agent-name>/MEMORY.md` (first 200 lines / 25KB loaded), which the file reference marks as committed; `memory: user` uses `~/.claude/agent-memory/`. — [Source](https://code.claude.com/docs/en/claude-directory.md)
- Model resolution order: per-invocation `model` parameter, then the definition's `model`, then `CLAUDE_CODE_SUBAGENT_MODEL`, then the parent session's model. — [Source](https://code.claude.com/docs/en/sub-agents.md)
- A subagent's `permissionMode` is ignored when the parent session is in `bypassPermissions`, `acceptEdits` or `auto`. — [Source](https://code.claude.com/docs/en/sub-agents.md)
- Built-in agents: `Explore` (read-only search), `Plan` (read-only planning), `general-purpose` (all tools), plus helpers such as `statusline-setup` and `claude-code-guide`. Explore and Plan start without CLAUDE.md and git status. They can be disabled with `permissions.deny: ["Agent(Explore)"]`. — [Source](https://code.claude.com/docs/en/sub-agents.md)
- Delegation is automatic based on `description` (phrases like "use proactively" encourage it), or explicit via an `@agent-<name>` mention, `claude --agent <name>`, or the `agent` setting. — [Source](https://code.claude.com/docs/en/sub-agents.md)
- Subagents can nest up to 3 layers, and combined agent descriptions above 15,000 tokens trigger a warning. — [Source](https://code.claude.com/docs/en/sub-agents.md)
- Forks: `/subtask <task>` (or `/fork`) starts a subagent that inherits the whole conversation and shares the prompt cache; fork mode is on by default from v2.1.302. — [Source](https://code.claude.com/docs/en/sub-agents.md)
- Best practices stated on the page: one focused task per agent, a specific description, a limited tool list, and checking project agents into version control. — [Source](https://code.claude.com/docs/en/sub-agents.md)
- Windows note in the hook-validation example: "On Windows, write the validation script in PowerShell and add `shell: powershell` to the hook entry." — [Source](https://code.claude.com/docs/en/sub-agents.md)
- The "What you can stop doing" table lists "subagents to protect context" and "delegating for a better answer" as habits to drop; current defaults are that subagents run in the background and fork mode is on. — [Source](https://code.claude.com/docs/en/best-practices.md)
- Official examples: a read-only reviewer at `.claude/agents/reviewer.md` with `tools: Read, Grep, Glob`, and `model: haiku` for simple subagents. — [Source](https://code.claude.com/docs/en/best-practices.md)
- Trigger for creating one: a side-task that floods the main conversation with output becomes a subagent. — [Source](https://code.claude.com/docs/en/features-overview.md)
- A subagent in its own worktree takes its starting instruction files from the main conversation, not from its worktree. — [Source](https://code.claude.com/docs/en/worktrees.md)
- Rewind does not restore most subagent edits: only files Claude had already edited in the main conversation are restored; other subagent edits must be reverted with git. — [Source](https://code.claude.com/docs/en/checkpointing.md)
- Output styles do not apply to subagents (other than forks), because subagents run their own system prompt. — [Source](https://code.claude.com/docs/en/output-styles.md)
- In the Desktop app, `--agent` has an equivalent only for user-level subagents: type `@` in a new local session and pick one to run the whole session under it. — [Source](https://code.claude.com/docs/en/desktop.md)

### Inferences
- A greenfield solo project needs at most one or two custom agents at the start; the best-supported candidate is a read-only reviewer (fresh-context review of a diff) because the docs repeatedly recommend a separate reviewing context.
- Since subagent edits are mostly outside checkpoints, agents that write code should be paired with frequent git commits or `isolation: worktree`.

### Gaps
- Which model each built-in agent (Explore, Plan) uses by default was not captured.
- Descriptions and defaults for `color`, `initialPrompt`, `experimental`, `omitClaudeMd`, `background` were confirmed only as existing key names.
- The sub-agents page was read through summarising fetches; the full frontmatter table was not read verbatim.

## 4. Settings and permissions: files, precedence, rule syntax, modes, sandbox, env, model/effort, attribution

### Takeaway
Committed team/project policy goes in `.claude/settings.json`, personal machine overrides in `.claude/settings.local.json`, and cross-project preferences in `~/.claude/settings.json`; precedence is managed > `--settings` > local > project > user, with list values merged. Permission rules are evaluated deny, then ask, then allow; `deny` rules hold in every mode, and a project file cannot set the default mode to `auto` or `bypassPermissions`.

### Cited Findings
- Settings files: user `~/.claude/settings.json`; shared project `.claude/settings.json` (commit it); project-local `.claude/settings.local.json` (personal; Claude Code adds it to the global git excludes when it creates the file, but if you create it by hand you must gitignore it yourself); managed settings. `~/.claude.json` separately holds account state, user/local MCP servers and trust decisions. — [Source](https://code.claude.com/docs/en/settings.md)
- The Desktop app, CLI, VS Code and JetBrains all read the same settings files. — [Source](https://code.claude.com/docs/en/settings.md)
- Precedence, highest first: managed, `--settings` flag, project local, shared project, user. Array values such as `permissions.allow` merge across files rather than replace. — [Source](https://code.claude.com/docs/en/settings.md)
- Settings files are strict JSON (no comments, no trailing commas); the schema is `"$schema": "https://json.schemastore.org/claude-code-settings.json"`; `/status` shows which sources loaded. Most edits hot-reload, but `model`, `effortLevel` and `modelSettings` are read at session start. — [Source](https://code.claude.com/docs/en/settings.md)
- `/config` is terminal-only; in the Desktop app it opens Settings > Code (or Settings > Claude Code), and permission rules/configuration are managed by editing settings files directly. — [Source](https://code.claude.com/docs/en/desktop.md)
- Project and local settings files cannot set `permissions.defaultMode` to `auto` or `bypassPermissions` (user or managed only); `autoMode` configuration is ignored in project settings. — [Source](https://code.claude.com/docs/en/settings.md)
- Workspace trust: committed `permissions.allow`, `permissions.additionalDirectories`, `extraKnownMarketplaces` and most `env` values wait until the folder is trusted; `deny` and `ask` rules apply immediately. — [Source](https://code.claude.com/docs/en/settings.md)
- Cloud sessions read only the committed `.claude/settings.json`, not user or local settings. — [Source](https://code.claude.com/docs/en/settings.md)
- File-reference "commit" column: commit `CLAUDE.md`, `.claude/rules/*.md`, `.claude/settings.json`, `.mcp.json`, `.worktreeinclude`, `.claude/skills/`, `.claude/commands/`, `.claude/output-styles/`, `.claude/agents/`, `.claude/workflows/*.js`, `.claude/agent-memory/<name>/`; do not commit `.claude/settings.local.json`. — [Source](https://code.claude.com/docs/en/claude-directory.md)
- Permission rule evaluation: deny first, then ask, then allow; the first match wins and specificity does not matter, so an allow rule cannot carve an exception out of a deny rule. — [Source](https://code.claude.com/docs/en/permissions.md)
- Rule format is `Tool` or `Tool(specifier)`. For Bash, `*` matches any text including spaces; `Bash(git log *)` also matches the bare command; `Bash(ls *)` differs from `Bash(ls*)`; the `:*` suffix is the legacy equivalent of a trailing ` *`. Compound commands are split on `&&`, `||`, `;`, `|` and each part must be allowed. — [Source](https://code.claude.com/docs/en/permissions.md)
- Bash allow/deny rules are not a security boundary (alternate paths such as `sh -c` or an absolute binary path can bypass a pattern). — [Source](https://code.claude.com/docs/en/permissions.md)
- PowerShell tool rules use the same shape: `PowerShell(Get-ChildItem *)`, `PowerShell(git commit *)`, deny `PowerShell(Remove-Item *)`; aliases (`gci`, `ls`, `dir`) are canonicalised and matching is case-insensitive. — [Source](https://code.claude.com/docs/en/permissions.md)
- Read/Edit rules use gitignore-style patterns: `//path` is absolute, `~/path` is home-relative, `/path` is relative to the settings file's project root, `path` or `./path` is relative to the current directory; `Read(.env)` is equivalent to `Read(**/.env)`. — [Source](https://code.claude.com/docs/en/permissions.md)
- Windows path rule: paths are normalised to POSIX form before matching (`C:\Users\alice` becomes `/c/Users/alice`), so write `//c/**/.env`, or `//**/.env` to match all drives. — [Source](https://code.claude.com/docs/en/permissions.md)
- `Edit(...)` rules cover all file-editing tools; `Write(path)`, `Glob(path)` and `Grep(path)` specifiers do not match and should be written as `Edit(...)` / `Read(...)`. A `Read` deny also blocks edits to the same path and is applied best-effort to Bash commands such as `cat .env`. — [Source](https://code.claude.com/docs/en/permissions.md)
- Other rule forms: `WebFetch(domain:example.com)`, `mcp__server__tool`, `mcp__server__*`, `Agent(Explore)`, `Skill(name)`, `Workflow(<name>)`. — [Source](https://code.claude.com/docs/en/permissions.md)
- "Yes, and don't ask again" saves Bash/WebFetch rules to `.claude/settings.local.json`. — [Source](https://code.claude.com/docs/en/permissions.md)
- Official starter permissions block: `allow: ["Bash(pnpm tsc --noEmit)"]`, `ask: ["Bash(git push *)"]`, `deny: ["Read(./.env)", "Read(./.env.local)", "Read(./secrets/**)"]`. `deny` rules hold in every mode including auto and bypassPermissions, and the docs advise keeping the enforced set small ("If you ever find yourself at forty of them, most are probably preferences"). — [Source](https://code.claude.com/docs/en/best-practices.md)
- `/fewer-permission-prompts` writes a read-only allowlist into `.claude/settings.json`; `autoMode` tuning (`environment`, `allow`, `soft_deny`) must live in `~/.claude/settings.json`. — [Source](https://code.claude.com/docs/en/best-practices.md)
- Permission modes: `default` (shown as Manual), `acceptEdits`, `plan`, `auto`, `dontAsk`, `bypassPermissions`. The starting mode comes from `--permission-mode`, then `permissions.defaultMode`, then the built-in default. — [Source](https://code.claude.com/docs/en/permission-modes.md)
- Built-in defaults: terminal and VS Code sessions start in `auto` from v2.1.283 (native Windows needs v2.1.233+); `claude -p` and SDK runs start in Manual from v2.1.302. — [Source](https://code.claude.com/docs/en/permission-modes.md)
- Desktop: the app applies `permissions.defaultMode` to new local sessions; a mode picked in the selector is remembered per folder and outranks the project's `defaultMode`. Desktop offers Manual, Accept edits, Plan and Auto, `dontAsk` when set as the default, and Bypass permissions only after enabling "Allow bypass permissions mode" in Settings on Pro/Max/Ultra. — [Source](https://code.claude.com/docs/en/desktop.md)
- `acceptEdits` auto-approves file edits plus `mkdir`, `touch`, `rm`, `rmdir`, `mv`, `cp`, `sed` in scope, and with the PowerShell tool also `Set-Content`, `Add-Content`, `Clear-Content`, `Remove-Item`. — [Source](https://code.claude.com/docs/en/permission-modes.md)
- Auto mode uses a classifier and "does not guarantee safety"; on entering it, broad allow rules such as `Bash(*)` or `PowerShell(*)` are dropped; it blocks by default things like `curl | bash`, production deploys, force pushes and `git reset --hard`. — [Source](https://code.claude.com/docs/en/permission-modes.md)
- Protected paths (`.git`, `.vscode`, `.idea`, `.husky`, `.claude`, `.mcp.json`, shell rc files and similar) prompt in default/acceptEdits modes and go to the classifier in auto mode. — [Source](https://code.claude.com/docs/en/permission-modes.md)
- Model selection precedence: `/model` in session, `--model`, `ANTHROPIC_MODEL`, the `model` setting, then `ANTHROPIC_DEFAULT_MODEL`. The `opus` alias resolves to Opus 5.6 and `sonnet` to Sonnet 5.6 on the Anthropic API (both need Claude Code v2.1.354+); Opus 5.6 is the default on Pro, Max, Ultra, Team and the Anthropic API. — [Source](https://code.claude.com/docs/en/model-config.md)
- Effort: levels `low`, `medium`, `high`, `xhigh`, `max` on Opus 4.7+/Sonnet 5+/Haiku 5.5/Fable; the default is `medium` on Opus 5.5+ and Sonnet 5.5+. Resolution order: `CLAUDE_CODE_EFFORT_LEVEL`, in-session `/effort`, `--effort`, settings (`modelSettings` or `effortLevel`), model default. — [Source](https://code.claude.com/docs/en/model-config.md)
- `effortLevel` accepts `low|medium|high|xhigh` (not `max`) and is ignored in the user settings file for Opus 5.5, Sonnet 5.5, Haiku 5.5, Fable 5.2 and newer, but works in project, local, managed and `--settings`. Skill and subagent frontmatter `effort:` applies while that skill or agent runs. — [Source](https://code.claude.com/docs/en/model-config.md)
- `ultrathink` in a prompt raises reasoning for that turn; `/effort ultracode` (or `"ultracode": true`) turns on dynamic-workflow orchestration and is not a model effort level. — [Source](https://code.claude.com/docs/en/model-config.md)
- In Desktop the model is chosen from the picker under the prompt box (equivalent of `--model` / `ANTHROPIC_MODEL`). — [Source](https://code.claude.com/docs/en/desktop.md)
- Setting keys confirmed to exist in the settings reference index: `permissions.allow`, `permissions.ask`, `permissions.deny`, `permissions.defaultMode`, `permissions.additionalDirectories`, `env`, `hooks`, `disableAllHooks`, `attribution` (`attribution.commit`, `attribution.pr`, `attribution.sessionUrl`), `includeCoAuthoredBy` (deprecated in favour of `attribution`), `includeGitInstructions`, `language`, `outputStyle`, `statusLine`, `defaultShell`, `cleanupPeriodDays`, `plansDirectory`, `enabledPlugins`, `extraKnownMarketplaces`, `enableAllProjectMcpServers`, `enabledMcpjsonServers`, `disabledMcpjsonServers`, `skillOverrides`, `sandbox.*`, `worktree.*`. — [Source](https://code.claude.com/docs/en/settings-reference.md)
- Sandboxing of shell commands is described as available "on macOS, Linux, and WSL2" (`/sandbox`, `sandbox.enabled`). — [Source](https://code.claude.com/docs/en/best-practices.md)
- Windows detail: "Yes, don't ask again" approvals made in a worktree stay with that worktree on Windows instead of being saved to the main checkout's `.claude/settings.local.json`. — [Source](https://code.claude.com/docs/en/worktrees.md)
- Desktop on Windows does not read PowerShell profiles; set `PATH` in user or system environment variables and restart the app. — [Source](https://code.claude.com/docs/en/desktop.md)

### Inferences
- Day-one `.claude/settings.json` for this project: `$schema`, a small `permissions` block (deny reads of `.env*`, keystores and signing material; ask on `git push`; allow the exact build/test/lint commands for both `Bash(...)` and `PowerShell(...)` forms, since on Windows Claude may use either tool), and the quality hooks from section 5. Leave `defaultMode` out of the project file (auto cannot be set there anyway) and choose the mode in the Desktop selector.
- The native-Windows sandbox appears unavailable (docs name only macOS, Linux and WSL2), so on Windows 11 without WSL the protection layers are deny rules, hooks and the permission mode. This is inferred from wording, not an explicit "not supported on Windows" statement.
- Write deny rules for secrets with both relative forms (`Read(./.env)`) and, if absolute paths are needed, the POSIX-normalised `//c/...` form.
- `"language": "arabic"` in user settings is the likely way to get Arabic replies while keeping repository files in English, but the accepted values were not verified.
- Pinning `"model": "opus"` in project settings tracks the alias (currently Opus 5.6); pin a full model ID only if reproducibility matters more than staying current.

### Gaps
- settings-reference.md is about 503K characters and only its first 100K were read through a summariser: types, defaults and accepted values for most keys (including `language`, `attribution.*`, `defaultShell`, `sandbox.*`, `worktree.*`, `env`) are unverified beyond their names.
- permissions.md sections on symlinks, network paths, working directories (`additionalDirectories`, `/add-dir`), sandbox interaction, and the "example configurations" were not read.
- sandboxing.md / sandbox-setup.md were not fetched; native Windows sandbox support is unconfirmed either way.
- permission-modes.md was read through a summariser for its first 100K of 130K characters.
- The exact full model ID string for Opus 5.6 (e.g. `claude-opus-5-6`) was not seen verbatim; the docs example shown was `claude-opus-5-5`.

## 5. Hooks: events, configuration, matchers, exit codes and JSON, quality hooks, Windows

### Takeaway
Hooks are the deterministic layer: shell commands, HTTP calls, MCP tool calls, prompts or agents that the harness runs at lifecycle events, configured under `hooks` in any settings file. Exit code 2 blocks (where the event supports blocking), exit 0 with JSON on stdout gives fine-grained decisions, and on Windows each hook should declare `shell: "powershell"` or the machine must have Git for Windows.

### Cited Findings
- The hooks reference lists 35 events, including `SessionStart` (matchers `startup`, `resume`, `clear`, `compact`, `fork`), `SessionEnd`, `UserPromptSubmit`, `PreToolUse`, `PermissionRequest`, `PostToolUse`, `PostToolUseFailure`, `Stop`, `SubagentStart`, `SubagentStop`, `Notification`, `PreCompact`, `PostCompact`, `InstructionsLoaded`, `ConfigChange`, `CwdChanged`, `FileChanged`, `WorktreeCreate`, `WorktreeRemove`, `TaskCreated`, `TaskCompleted`. — [Source](https://code.claude.com/docs/en/hooks.md)
- Hook locations: `~/.claude/settings.json`, `.claude/settings.json`, `.claude/settings.local.json`, managed settings, a plugin's `hooks/hooks.json`, and skill or subagent frontmatter. — [Source](https://code.claude.com/docs/en/hooks.md)
- Configuration shape: `hooks.<Event>` is an array of `{ "matcher": ..., "hooks": [ { "type": ..., ... } ] }`; handler types are `command`, `http`, `mcp_tool`, `prompt` and `agent`; handler fields include `command`, `args`, `if`, `timeout`, `statusMessage`, `async`, `shell`, `onFailure`. — [Source](https://code.claude.com/docs/en/hooks.md)
- Matcher syntax: `"*"`, `""` or omitted matches everything; a string made only of letters, digits, `_`, `-`, spaces, `,` and `|` is an exact name or list (`Edit|Write`); anything else is treated as an unanchored JavaScript regex (e.g. `mcp__memory__.*`). Matchers are case-sensitive. — [Source](https://code.claude.com/docs/en/hooks.md)
- The `if` field narrows a handler with permission-rule syntax (e.g. `"Bash(git *)"`, `"Edit(*.ts)"`, `"PowerShell(Remove-Item *)"`) and is available on tool events such as `PreToolUse` and `PostToolUse`. — [Source](https://code.claude.com/docs/en/hooks.md)
- Exit codes: 0 is success (stdout parsed as JSON if it starts with `{`); 2 is a blocking error whose stderr is fed back as the reason; any other code is a non-blocking error. Exit 2 blocks the tool call on `PreToolUse`, the prompt on `UserPromptSubmit`, and stopping on `Stop`/`SubagentStop`; on `PostToolUse` the tool has already run and stderr is shown to Claude. — [Source](https://code.claude.com/docs/en/hooks.md)
- JSON output fields include `continue`, `stopReason`, `suppressOutput`, `systemMessage`, `decision`/`reason`, and `hookSpecificOutput` with `hookEventName`, `permissionDecision` (`allow`, `deny`, `ask`, `defer`), `permissionDecisionReason`, `updatedInput`, `additionalContext`. — [Source](https://code.claude.com/docs/en/hooks.md)
- `permissionDecision` and `additionalContext` must sit inside `hookSpecificOutput`; at the top level they are silently ignored. Output that does not start with `{` (for example because a shell profile printed a banner first) is treated as plain text, so the JSON is ignored without an error. — [Source](https://code.claude.com/docs/en/hooks-guide.md)
- Hook input arrives as JSON on stdin with common fields such as `session_id`, `transcript_path`, `cwd`, `permission_mode`, `hook_event_name`, `tool_name`, `tool_input`; scripts are referenced via `$CLAUDE_PROJECT_DIR`. — [Source](https://code.claude.com/docs/en/hooks.md)
- A hook's `"deny"` blocks the tool even in `bypassPermissions` mode; `PreToolUse` hooks fire before any permission-mode check. A hook returning `"allow"` does not override deny rules from settings. — [Source](https://code.claude.com/docs/en/hooks-guide.md)
- Default timeouts: 10 minutes for `command`, `http` and `mcp_tool` (30 seconds on `UserPromptSubmit`), 30 seconds for `prompt`, 60 seconds for `agent`; all `SessionEnd` hooks share a 1.5-second budget. — [Source](https://code.claude.com/docs/en/hooks-guide.md)
- `Stop` hooks fire whenever Claude finishes responding, not on user interrupts; API errors fire `StopFailure` instead. — [Source](https://code.claude.com/docs/en/hooks-guide.md)
- Stop-hook loop guard: Claude Code overrides a Stop hook after eight consecutive blocks with no tool call in between; scripts should read `stop_hook_active` from the input and exit 0 when it is `true`; the cap is `CLAUDE_CODE_STOP_HOOK_BLOCK_CAP`. — [Source](https://code.claude.com/docs/en/hooks-guide.md)
- Official "typecheck on stop" hook: a `Stop` command hook running `pnpm tsc --noEmit 1>&2 || exit 2`. — [Source](https://code.claude.com/docs/en/best-practices.md)
- Official "format on edit" hook: `PostToolUse` with matcher `Edit|Write` running `f=$(jq -r '.tool_input.file_path') && npx prettier --write --ignore-unknown "$f"`. — [Source](https://code.claude.com/docs/en/best-practices.md)
- Official "block protected files" hook: a `PreToolUse` hook with matcher `Edit|Write` running `"$CLAUDE_PROJECT_DIR"/.claude/hooks/protect-files.sh`, a bash + `jq` script that normalises Windows backslashes, checks the path against patterns such as `.env`, `package-lock.json`, `.git/`, and exits 2; the guide pairs it with an `Edit(/.env)` deny rule. — [Source](https://code.claude.com/docs/en/hooks-guide.md)
- Edits made through shell commands bypass `Edit|Write` matchers; the guide suggests a `Stop` hook that scans the working tree or a matcher on `Bash|PowerShell`. — [Source](https://code.claude.com/docs/en/hooks-guide.md)
- Other documented patterns: a `SessionStart` hook with the `compact` matcher to re-inject reminders after compaction; a `Notification` hook for desktop alerts (the Windows example calls `powershell.exe -Command` with a `System.Windows.Forms.MessageBox`); a prompt-type or agent-type `Stop` hook that verifies tests pass (agent hooks run up to 50 tool turns). — [Source](https://code.claude.com/docs/en/hooks-guide.md)
- Windows shell selection: `shell: "powershell"` runs the hook in PowerShell and `"bash"` uses Git Bash; the default is bash, or PowerShell when Git Bash is not installed. In PowerShell, use `&` before a quoted script path and `$env:CLAUDE_PROJECT_DIR`. — [Source](https://code.claude.com/docs/en/hooks.md)
- Windows exec form: a hook with `args` (exec form) needs a real `.exe`; `.cmd`/`.bat` shims such as `npx` need shell form or `node <script>`. — [Source](https://code.claude.com/docs/en/hooks.md)
- Windows failure mode: an error containing `blocking because Git Bash wasn't found` means a failed or timed-out hook blocked the tool call because Claude Code could not find Git Bash; fixes are `onFailure`, `shell: "powershell"`, installing Git for Windows, or `CLAUDE_CODE_GIT_BASH_PATH`. — [Source](https://code.claude.com/docs/en/hooks-guide.md)
- Bash examples in the guide require `jq`; if it is missing the guide says to install it or parse JSON with Python/Node.js. — [Source](https://code.claude.com/docs/en/hooks-guide.md)
- `/hooks` is a read-only browser of configured hooks; settings edits are normally picked up automatically; `disableAllHooks` turns everything off; project hooks are subject to workspace trust in interactive sessions. — [Source](https://code.claude.com/docs/en/hooks-guide.md)
- `claude -p` without `--bare` runs the hooks in a project's `.claude/settings.json` even in a folder that was never trusted. — [Source](https://code.claude.com/docs/en/headless.md)
- In a Desktop worktree session, hooks are read from the main checkout's root and `${CLAUDE_PROJECT_DIR}` points there; the worktree path is in the hook input's `cwd` field. — [Source](https://code.claude.com/docs/en/worktrees.md)

### Inferences
- For a Windows-first solo project the most robust hook implementation is a small cross-platform script (Node.js or PowerShell) under `.claude/hooks/`, invoked in shell form with `"shell": "powershell"`; the official bash + `jq` examples assume Git Bash and `jq` are installed, which is an extra prerequisite on Windows.
- The three day-one hooks worth having are the ones Anthropic itself documents: format on edit (`PostToolUse`, `Edit|Write`), protect files (`PreToolUse`), and a fast static check on `Stop` (typecheck or analyser, not the full test suite, because Stop fires after every response). The Stop script must honour `stop_hook_active`.
- Hook scripts that must locate edited files in Desktop worktree sessions should read `cwd` from stdin rather than rely on `CLAUDE_PROJECT_DIR`.

### Gaps
- hooks.md is about 308K characters; only the first 100K were read through a summariser. Per-event input schemas, the full 35-event behaviour table, async hooks, `mcp_tool` hook fields and the security-considerations section were not read in detail.
- No official PowerShell version of the protect-files or formatter hook was found on the pages read; a PowerShell port would be original work, not a documented snippet.

## 6. MCP: `.mcp.json`, scopes, context cost, tool search

### Takeaway
Project-shared MCP servers are declared in a committed `.mcp.json` at the repository root (with `${VAR}` expansion for secrets), while personal servers live in `~/.claude.json`. Tool search is on by default, so only tool names and server instructions load at session start and schemas load on demand; adding servers is cheap in context but still adds processes and trust surface.

### Cited Findings
- Scopes: local (default; stored in `~/.claude.json` under the project path), project (`.mcp.json` at the project root, committed, requires an approval prompt before first use), user (`~/.claude.json`). Precedence: managed, then local, project, user, plugin, claude.ai connectors. — [Source](https://code.claude.com/docs/en/mcp.md)
- `.mcp.json` shape: `{"mcpServers": {"<name>": {"type": "http", "url": "...", "headers": {...}}}}`; environment expansion `${VAR}` and `${VAR:-default}` works in `command`, `args`, `env`, `url` and `headers`. — [Source](https://code.claude.com/docs/en/mcp.md)
- CLI management: `claude mcp add --transport http <name> <url>`, `claude mcp add <name> -- <command> [args...]` for stdio, `claude mcp list|get|remove`, `/mcp` in a session, `claude mcp reset-project-choices`; SSE transport is deprecated. — [Source](https://code.claude.com/docs/en/mcp.md)
- Approval of project servers is controlled by `enableAllProjectMcpServers`, `enabledMcpjsonServers`, `disabledMcpjsonServers`. — [Source](https://code.claude.com/docs/en/mcp.md)
- Tool search: "Only tool names and server instructions load at session start"; it is enabled by default, there is no fixed per-server tool cap, and it works on Opus 4 / Sonnet 4 / Haiku 4.5 and later. — [Source](https://code.claude.com/docs/en/mcp.md)
- `ENABLE_TOOL_SEARCH` values: unset or `true` (deferred), `auto` (load upfront while definitions total under 10% of the context window), `auto:N`, `false` (all upfront); it can be set in the settings `env` field. Denying the `ToolSearch` tool also makes MCP tools load upfront. — [Source](https://code.claude.com/docs/en/mcp.md)
- Per-server `"alwaysLoad": true` in the server's configuration exempts it from deferral (use for a small number of tools needed every turn); `"alwaysLoad": false` forces deferral (v2.1.287+). — [Source](https://code.claude.com/docs/en/mcp.md)
- Server instructions and upfront tool descriptions are cut at 4,096 characters; descriptions loaded through tool search at 16,384 characters. — [Source](https://code.claude.com/docs/en/mcp.md)
- Desktop loads MCP servers from `~/.claude.json` and `.mcp.json` like the CLI, and additionally from the chat app's `claude_desktop_config.json` into local Code-tab sessions; the standalone CLI does not read `claude_desktop_config.json`. Desktop also has a Connectors UI. — [Source](https://code.claude.com/docs/en/desktop.md)
- In a Desktop worktree session, `.mcp.json` servers are read from the main checkout's root. — [Source](https://code.claude.com/docs/en/worktrees.md)
- `claude -p` without `--bare` connects the servers in a project's `.mcp.json` with no trust dialog or per-server approval prompt. — [Source](https://code.claude.com/docs/en/headless.md)
- `.mcp.json` is a protected path for edits (prompted in default/acceptEdits modes). — [Source](https://code.claude.com/docs/en/permission-modes.md)
- When to add MCP: when you keep copying data from a browser tab or another tool into the conversation. — [Source](https://code.claude.com/docs/en/features-overview.md)
- `/context all` shows token use per MCP tool. — [Source](https://code.claude.com/docs/en/memory.md)

### Inferences
- An offline-first greenfield app does not need a `.mcp.json` on day one; add one only when a concrete external system (issue tracker, device farm, design tool) is being copy-pasted from. Keep secrets out of the file by using `${VAR}` references.
- Since tool search defers schemas, the main cost of many connectors is not context but startup processes and prompt-injection surface, so project scope should hold only servers the repo genuinely depends on.

### Gaps
- The mcp.md section noting Windows-specific stdio launch details (for example whether `cmd /c` wrapping is still required for `npx` servers on native Windows) was not read; the page's first part was read via a summariser and only the tool-search section was read verbatim.
- MCP output limits (`MAX_MCP_OUTPUT_TOKENS`), MCP resources, MCP prompts-as-commands and MCP-served skills were seen only as section headings.

## 7. Plugins and marketplaces

### Takeaway
A plugin is a directory (manifest at `.claude-plugin/plugin.json`) that bundles skills, agents, hooks, MCP servers and other components as one installable, versioned unit, usually fetched from a marketplace. A single repository should use plain `.claude/` configuration; a plugin is for sharing the same setup across projects or people.

### Cited Findings
- Definition: "a directory of skills, agents, hooks, MCP servers, or other components that Claude Code installs and loads as one unit"; the manifest `.claude-plugin/plugin.json` gives the name and optional version/description. Example layout: `skills/review/SKILL.md`, `agents/reviewer.md`, `hooks/hooks.json`, `.mcp.json`. — [Source](https://code.claude.com/docs/en/plugins/overview.md)
- A plugin with a JavaScript hooks module (which can also draw panes and add commands) is called a mod. — [Source](https://code.claude.com/docs/en/plugins/overview.md)
- Plugins can also ship output styles (`output-styles/`) and workflows (`workflows/`). — [Source](https://code.claude.com/docs/en/output-styles.md)
- Plugin skills are namespaced (`/my-plugin:review`). — [Source](https://code.claude.com/docs/en/plugins/overview.md)
- When to use: "Skills, subagents, hooks, and MCP servers all work on their own, without a plugin." Use a plugin to package several as one unit: install one to get someone else's setup with updates, make one to share your setup, install it in many projects, or publish versioned releases. — [Source](https://code.claude.com/docs/en/plugins/overview.md)
- Trigger from the feature overview: a second repository needing the same setup is the signal to make a plugin. — [Source](https://code.claude.com/docs/en/features-overview.md)
- Cost of an enabled plugin: names and descriptions of its model-invocable skills, agents and commands are in context on every turn in every session; its MCP servers run alongside each session; its hooks fire; "what the plugin runs, it runs as you". — [Source](https://code.claude.com/docs/en/plugins/overview.md)
- A marketplace is a repository or directory with `.claude-plugin/marketplace.json`; plugins are installed by name such as `commit-commands@claude-plugins-official`; Anthropic's official marketplace is added automatically the first time an interactive terminal session starts. — [Source](https://code.claude.com/docs/en/plugins/overview.md)
- Install scopes: user (all projects on the machine), project (enabled for everyone through the committed `.claude/settings.json`, though each collaborator still installs it locally), local (you, this repo only). User-scope installs are shared between terminal, Desktop local sessions and VS Code. — [Source](https://code.claude.com/docs/en/plugins/overview.md)
- Cloud sessions do not load plugins from local settings. — [Source](https://code.claude.com/docs/en/plugins/overview.md)
- Management surfaces: `/plugin` in the CLI, a plugin manager UI in Desktop; `claude plugin disable` turns one off without uninstalling; `--plugin-dir` loads one from a folder during development. — [Source](https://code.claude.com/docs/en/plugins/overview.md)
- Plugin-shipped agents ignore the `hooks`, `mcpServers` and `permissionMode` frontmatter fields. — [Source](https://code.claude.com/docs/en/sub-agents.md)
- Example official plugin: `skill-creator@claude-plugins-official` for writing and evaluating skills. — [Source](https://code.claude.com/docs/en/skills.md)

### Inferences
- The target project should not author a plugin at the start; repo-local `.claude/` files are simpler and travel with the repository. Revisit only if a second repository (for example a companion backend or a second product) needs the same skills and hooks.
- Installing third-party plugins at project scope adds always-on context and code that runs with the developer's privileges; for a solo developer, user-scope installs of a few vetted plugins (for example a code-intelligence/LSP plugin for the chosen language) are the lower-commitment option.

### Gaps
- plugins/create.md, plugins/components.md, plugins/manifest-reference.md, plugins/install.md, plugins/security.md and plugins/code-intelligence.md were not fetched: the full component list (LSP servers, `bin`, monitors, settings), manifest fields and the exact `enabledPlugins` / `extraKnownMarketplaces` JSON shapes are unverified.
- Which code-intelligence plugins exist for the project's eventual language stack was not checked.

## 8. Session mechanics: plan mode, checkpoints, compaction, worktrees, headless, output styles, status line, scheduling, Desktop vs CLI

### Takeaway
The Desktop Code tab runs the same engine and reads the same project files as the CLI, but it is interactive-only (no `-p`, no `--allowedTools`, `/config` replaced by Settings) and adds visual session management, worktree toggles and local scheduled tasks. Checkpoints cover only edits made by Claude's file tools in the main conversation, so git remains the real safety net.

### Cited Findings
- Plan mode: entered with `Shift+Tab`, `--permission-mode plan` or a `/plan` prefix; Claude researches and proposes without editing, then offers approval options; plans are stored in `~/.claude/plans/` or `plansDirectory`. — [Source](https://code.claude.com/docs/en/permission-modes.md)
- Checkpoints: every prompt that starts a turn creates a checkpoint; snapshots are kept for the 100 most recent checkpoints in a session and deleted by the retention sweep (about 30 days, `cleanupPeriodDays`). — [Source](https://code.claude.com/docs/en/checkpointing.md)
- `/rewind` (alias `/undo`, or `Esc` twice on an empty prompt) offers: Restore code and conversation, Restore conversation, Restore code, Summarize from here, Summarize up to here. — [Source](https://code.claude.com/docs/en/checkpointing.md)
- Checkpoint limits: files changed only by Bash commands are not tracked; most subagent edits are not restored; restoring can discard external changes to files Claude edited; symlinked/hard-linked paths are skipped; "Checkpoints are designed for quick, session-level recovery" and do not replace git. — [Source](https://code.claude.com/docs/en/checkpointing.md)
- Context commands: `/clear` between unrelated tasks, `/compact <focus>` to summarise with a focus, `/usage` for consumption, `/btw` for side questions, `/rename` and `claude --resume <name>` / `--continue` for returning to sessions. — [Source](https://code.claude.com/docs/en/best-practices.md)
- Current defaults listed by the docs: 1M-token window on most current models, automatic compaction, subagents in the background, fork mode on; "aggressive context management" is in the list of habits to stop. — [Source](https://code.claude.com/docs/en/best-practices.md)
- Worktrees (CLI): `claude --worktree <name>` (or `-w`) creates `.claude/worktrees/<name>/` on branch `worktree-<name>`, branching from the remote default branch unless `worktree.baseRef` is `"head"`; the docs advise adding `.claude/worktrees/` to `.gitignore`. — [Source](https://code.claude.com/docs/en/worktrees.md)
- `.worktreeinclude` at the project root (gitignore syntax) copies matching gitignored files such as `.env` into every new worktree; it applies to `--worktree`, subagent worktrees and Desktop parallel sessions. — [Source](https://code.claude.com/docs/en/worktrees.md)
- Worktree exit behaviour: gitignored files do not count as work and can be lost when a clean worktree is removed; on Windows, removing a worktree deletes only links (junctions/symlinks), not their targets. — [Source](https://code.claude.com/docs/en/worktrees.md)
- Desktop worktrees: a per-session Worktree toggle (off by default) with default location `<project-root>/.claude/worktrees/`; sessions that run in their own worktree need Git (Git for Windows on Windows). — [Source](https://code.claude.com/docs/en/desktop.md)
- In a Desktop worktree session, settings, hooks, skills, agents, commands and `.mcp.json` are read from the main checkout's root, while `CLAUDE.md` and `.claude/rules/` load from the worktree. — [Source](https://code.claude.com/docs/en/worktrees.md)
- Headless: `claude -p "<prompt>"` runs non-interactively and, without `--bare`, loads hooks, skills, commands, subagents, MCP servers, auto memory and CLAUDE.md as an interactive session would. `--bare` skips all of those, needs `ANTHROPIC_API_KEY` (no subscription login), and is "the recommended mode for scripted and SDK calls" that will become the `-p` default in a future release. — [Source](https://code.claude.com/docs/en/headless.md)
- Headless flags: `--output-format text|json|stream-json`, `--json-schema`, `--allowedTools`, `--permission-mode`, `--permission-prompts none` (v2.1.259+), `--append-system-prompt`, `--continue` / `--resume`, `--max-budget-usd`; exit code 0 on success. — [Source](https://code.claude.com/docs/en/headless.md)
- Output styles: built-ins besides Default are Proactive, Concise, Explanatory and Learning; custom styles are markdown files in `~/.claude/output-styles` or `.claude/output-styles` with frontmatter `name`, `description`, `keep-coding-instructions` (default `false`), `force-for-plugin`. — [Source](https://code.claude.com/docs/en/output-styles.md)
- Selecting a style: `/output-style <name>` or the `outputStyle` setting; the command and menus save to `.claude/settings.local.json`. In the Desktop app, set `outputStyle` in a settings file. Style names in the setting are case-sensitive (`Explanatory`). — [Source](https://code.claude.com/docs/en/output-styles.md)
- A custom output style without `keep-coding-instructions: true` drops Claude Code's built-in software-engineering instructions; an output style is an instruction, not a guarantee, and does not replace CLAUDE.md or hooks. — [Source](https://code.claude.com/docs/en/output-styles.md)
- Status line: a `statusLine` settings key exists, and a built-in `statusline-setup` agent configures it. — [Source](https://code.claude.com/docs/en/sub-agents.md)
- Three scheduling options: cloud scheduled tasks (run in Anthropic's cloud on a fresh clone, minimum interval 1 hour), Desktop local scheduled tasks (run on your machine with local files, only while the app is open and the computer awake), and `/loop` (inside an open session, minimum 1 minute). — [Source](https://code.claude.com/docs/en/desktop-scheduled-tasks.md)
- Desktop local tasks: created from the Scheduled page or by asking Claude; each has its own permission mode and optional Worktree checkbox; the prompt is stored at `~/.claude/scheduled-tasks/<task-name>/SKILL.md` (frontmatter `name`, `description`); a missed schedule produces exactly one catch-up run for the last seven days. — [Source](https://code.claude.com/docs/en/desktop-scheduled-tasks.md)
- Desktop vs CLI: both share CLAUDE.md, `CLAUDE.local.md`, MCP config, hooks, skills and settings; Desktop has no `--print`/`--output-format` ("Desktop is interactive only") and no per-session `--allowedTools`/`--disallowedTools`; agent teams and Code Mode are CLI-only; dynamic workflows run in Desktop. — [Source](https://code.claude.com/docs/en/desktop.md)
- Desktop runs its own bundled copy of Claude Code, updated with the app; its version (shown by `/status`) can differ from the terminal `claude` command. — [Source](https://code.claude.com/docs/en/desktop.md)
- Moving between surfaces: `/desktop` or `claude --desktop` opens a CLI session in the app; `/resume` in Desktop picks up CLI sessions. — [Source](https://code.claude.com/docs/en/desktop.md)
- Desktop preview servers are configured in `.claude/launch.json` (`version`, `configurations[]` with `name`, `runtimeExecutable`, `runtimeArgs`, `port`, `cwd`, `env`, `url`). — [Source](https://code.claude.com/docs/en/desktop.md)
- Desktop environments are Local, Cloud, SSH and WSL; on Windows, auto-memory notes from a WSL session usually stay separate from notes saved outside WSL. — [Source](https://code.claude.com/docs/en/desktop.md)
- Background items (subagents, background commands, workflows) are listed with `/tasks`. — [Source](https://code.claude.com/docs/en/agents.md)
- Verification helpers named in the best-practices page: `/goal`, `/code-review`, `/verify`, plus brainstorming to a `SPEC.md` and starting a fresh session to implement. — [Source](https://code.claude.com/docs/en/best-practices.md)

### Inferences
- Because the developer works mostly in Desktop, project behaviour must be expressed in files (settings, hooks, skills), not CLI flags; anything that would be `--allowedTools` in a script becomes a `permissions.allow` rule.
- Add `.claude/worktrees/` to `.gitignore` and create a `.worktreeinclude` listing local env/signing files on day one, so Desktop parallel sessions start working without manual copying.
- Mixed WSL/native use splits auto memory and changes shell behaviour; pick native Windows (Local environment) and stay with it unless a toolchain forces WSL.
- A `.claude/launch.json` is worthwhile only if the app has a web/dev-server preview; for native Android/Windows targets it may not apply.

### Gaps
- statusline.md was not fetched: the `statusLine` JSON shape and script contract are unverified.
- checkpointing.md does not state Desktop-app rewind UI specifics; how rewind is exposed in the Desktop Code tab was not confirmed.
- scheduled-tasks.md (`/loop` details), context-window.md, commands.md, interactive-mode.md and desktop-wsl.md were not fetched.
- model-config.md's final 48K characters (auto-compact window settings such as `autoCompactWindow`, extended-context details) were not read.
- setup.md (Windows install prerequisites, whether Git for Windows is required or optional for the CLI) was not fetched; the Desktop page says Git is needed only for worktree sessions.

## 9. New in 2026: dynamic workflows, agent teams, Projects, cloud scheduled tasks, Claude Code on the web, review and approvals products

### Takeaway
The 2026 additions that affect repository setup are dynamic workflows (`.claude/workflows/*.js`, triggered by `ultracode`), cloud scheduled tasks (formerly "routines"), and the Claude Ship family (Code Review, PR Steward, Claude Approvals with `.claude/approvals.yml` and `REVIEW.md`). Most are optional for a solo greenfield project and several remain preview or experimental.

### Cited Findings
- The docs list five ways to run agents in parallel: subagents; agent view (`claude agents`, research preview); agent teams (experimental, disabled by default, teammates not isolated in worktrees); Projects (cloud threads in claude.ai/code or the desktop app, public beta); and dynamic workflows. — [Source](https://code.claude.com/docs/en/agents.md)
- A dynamic workflow is a JavaScript script that orchestrates many subagents; it is triggered by the keyword `ultracode` in a prompt, by asking to "use a workflow", or session-wide with `/effort ultracode`; `/workflows` shows progress. — [Source](https://code.claude.com/docs/en/workflows.md)
- Saved workflows live in `.claude/workflows/` (project, committed) or `~/.claude/workflows/` and run as `/<name>`; project wins over personal. Scripts start with `export const meta = { name, description }` and use `agent()`, `pipeline()`, `parallel()`, `phase()`, `log()`, `args`; no imports, filesystem or shell access. — [Source](https://code.claude.com/docs/en/workflows.md)
- Workflow limits and controls: 16 concurrent agents by default, 1,000 `agent()` calls per run, a "Large workflow" warning above 25 agents or 1.5M projected tokens; `workflowSizeGuideline` (`small`, `medium` default, `large`, `unrestricted`); `"disableWorkflows": true` or `CLAUDE_CODE_DISABLE_WORKFLOWS=1` to turn them off; allow rule `Workflow(<name>)`. — [Source](https://code.claude.com/docs/en/workflows.md)
- Workflows run in the CLI, Desktop (with an approval card), IDE extensions, `claude -p` and the Agent SDK; a bundled `/deep-research` workflow and a `/workflow-authoring` skill exist. — [Source](https://code.claude.com/docs/en/workflows.md)
- Agent teams are available in the CLI, not in Desktop. — [Source](https://code.claude.com/docs/en/desktop.md)
- Cloud scheduled tasks ("formerly routines") are a saved configuration of a prompt, one or more repositories and connectors that runs on Anthropic-managed infrastructure on a schedule, on API calls or on GitHub events; they are in research preview in Claude Code. — [Source](https://code.claude.com/docs/en/routines.md)
- Cloud task details: created on the web, in Desktop, or with `/schedule` (alias `/routines`); each repository is cloned at the start of a run and Claude creates `claude/`-prefixed branches; schedules more frequent than once per hour are rejected; scheduled runs are limited to 100 per hour per account. — [Source](https://code.claude.com/docs/en/routines.md)
- Cloud runs use auto mode by default for permission prompts and have no access to local files (fresh clone). — [Source](https://code.claude.com/docs/en/desktop-scheduled-tasks.md)
- Cloud sessions (including Claude Code on the web) read only the committed `.claude/settings.json` and do not load plugins from local settings; Desktop can also start cloud sessions. — [Source](https://code.claude.com/docs/en/settings.md)
- The docs index describes Claude Ship as "Code Review, PR Steward, and Claude Approvals", lists Code Review as a Team/Enterprise feature, and has pages for `REVIEW.md` customisation and an approvals policy file. — [Source](https://code.claude.com/docs/llms.txt)
- Local counterparts shipped as bundled skills: `/code-review`, `/ship`, `/steward`, `/security-review`, `/verify`, `/batch`. — [Source](https://code.claude.com/docs/en/skills.md)
- `/batch` splits a large change into 5-30 independent units worked in parallel worktrees; `/loop 15m ...` repeats a prompt in-session; `/schedule` creates a cloud task and requires a claude.ai login; the docs advise protecting `main` with a branch rule before running unattended agents. — [Source](https://code.claude.com/docs/en/best-practices.md)
- Model line-up relevant to configuration: Opus 5.6 and Sonnet 5.6 (v2.1.354+), Haiku 5.5, Fable 5.2 (selected explicitly with `/model fable`, may bill to usage credits, not the default on any plan). — [Source](https://code.claude.com/docs/en/model-config.md)
- Native AGENTS.md reading (v2.1.277+) and the `/doctor prompt-audit` configuration audit (v2.1.283+) are 2026 additions to the instruction system. — [Source](https://code.claude.com/docs/en/memory.md)

### Inferences
- For a solo greenfield project, none of the 2026 orchestration features need repository files on day one. The ones most likely to pay off later are a committed `.claude/workflows/` script for a repeated multi-agent job and a cloud scheduled task for nightly checks once the repo is on GitHub with a protected default branch.
- Because cloud sessions and cloud tasks see only committed configuration, anything they depend on (permissions, hooks, skills, CLAUDE.md) must be in the repository and must not assume Windows-only tooling: cloud runs execute on Anthropic-managed Linux VMs (the VM operating system is an assumption; the pages read say "Anthropic-managed cloud infrastructure" without naming the OS).
- PowerShell-only hooks will therefore not run as intended in cloud sessions; if cloud use is planned, hooks should be cross-platform (for example Node.js scripts) or guarded.
- Claude Approvals and hosted Code Review target team workflows (Team/Enterprise plans per the index); a solo developer gets the equivalent locally from `/code-review` and `/ship`.

### Gaps
- claude-ship.md, code-review.md, code-review-customize.md (`REVIEW.md`), approvals.md and approvals-policy.md (`.claude/approvals.yml`) were not fetched: file formats, plan requirements and pricing are unverified beyond the index descriptions.
- agent-teams.md, agent-view.md, claude-projects.md, claude-code-on-the-web.md, ship-command.md, goal.md and ultrareview.md were not fetched.
- Plan availability and usage-limit details for cloud scheduled tasks beyond the hourly caps were not captured.
- changelog.md was not consulted, so features introduced in the last weeks before 23 December 2026 that are not yet reflected on the pages read may be missing.
