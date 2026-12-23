# Anthropic's published guidance on working with Claude Code: workflows, prompting, context management, long-running work, autonomy (as of 2026-12-23)

Source key used below (all fetched 2026-12-23):

- BP = [Best practices for Claude Code (docs, living page, no date)](https://code.claude.com/docs/en/best-practices)
- OLD = [Claude Code: Best practices for agentic coding (blog, 2025-04-18, marked unmaintained 2026-01-26)](https://www.anthropic.com/research/claude-code-best-practices)
- CW = [Common workflows (docs)](https://code.claude.com/docs/en/common-workflows)
- COST = [Manage costs effectively (docs)](https://code.claude.com/docs/en/costs)
- PM = [Permission modes (docs)](https://code.claude.com/docs/en/permission-modes)
- AT = [Agent teams (docs)](https://code.claude.com/docs/en/agent-teams)
- PROMPT = [Prompting best practices (platform docs, living page)](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices)
- CE = [Effective context engineering for AI agents (2025-09-29)](https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents)
- EH = [Effective harnesses for long-running agents (2025-11-26)](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)
- HD = [Harness design for long-running application development (2026-03-24)](https://www.anthropic.com/engineering/harness-design-long-running-apps)
- HCI = [Harnessing Claude's intelligence: 3 patterns (2026-04-02)](https://claude.com/blog/harnessing-claudes-intelligence)
- CC = [Building a C compiler with a team of parallel Claudes (2026-02-05)](https://www.anthropic.com/engineering/building-c-compiler)
- LRC = [Long-running Claude for scientific computing (2026-03-23)](https://www.anthropic.com/research/long-running-claude)
- AM = [How we built Claude Code auto mode (2026-03-25)](https://www.anthropic.com/engineering/claude-code-auto-mode)
- AMP = [Running auto mode in production (2026-08-07)](https://claude.com/blog/auto-mode-in-production)
- RT = [Red-teaming auto mode (Alignment blog, 2026-10-22)](https://alignment.anthropic.com/2026/red-teaming-auto-mode/)
- SB = [Claude Code sandboxing (2025-10-20)](https://www.anthropic.com/engineering/claude-code-sandboxing)
- MAR = [How we built our multi-agent research system (2025-06-13)](https://www.anthropic.com/engineering/multi-agent-research-system)
- BEA = [Building effective agents (2024-12-19)](https://www.anthropic.com/engineering/building-effective-agents)
- WT = [Writing effective tools for agents (2025-09-11)](https://www.anthropic.com/engineering/writing-tools-for-agents)
- SK = [Equipping agents for the real world with Agent Skills (2025-10-16)](https://www.anthropic.com/engineering/equipping-agents-for-the-real-world-with-agent-skills)
- TEAMS = [How Anthropic teams use Claude Code (blog 2025-07-24)](https://claude.com/blog/how-anthropic-teams-use-claude-code) and its [PDF (file created 2025-06-03)](https://www-cdn.anthropic.com/58284b19e702b49db9302d5b6f135ad8871e7658.pdf)
- TIPS = [Claude Code power user tips (support article, "updated this week")](https://support.claude.com/en/articles/14554000-claude-code-power-user-tips)
- SDLC = [The path to an AI-native SDLC (2026-12-17)](https://claude.com/resources/articles/the-path-to-an-ai-native-sdlc-where-and-how-to-start)
- SESS = [Maximizing the value of your Claude Code sessions (2026-08-14)](https://claude.com/resources/articles/maximizing-the-value-of-your-claude-code-sessions)
- DW = [Introducing dynamic workflows (2026-05-28)](https://claude.com/blog/introducing-dynamic-workflows-in-claude-code)
- ACAD = [Claude Academy: Steering long sessions (c. 2026)](https://academy.claude.com/courses/claude-code-in-action/steering-long-sessions)

## 1. What does Anthropic's current "Claude Code best practices" guidance say (docs page and the earlier engineering-blog article)?

### Takeaway
The docs page has been rewritten around four diagnoses (missing information, no check to run, a rule that needed enforcing, a default that cost too much) plus an explicit "What you can stop doing" table; the 2025 blog article is officially unmaintained and its URL redirects to the docs. The single most emphasised practice in both generations is unchanged: give Claude something runnable that returns pass/fail and ask for evidence.

### Cited Findings

Status of the two documents
- The 2025-04-18 article (author Boris Cherny) carries a notice dated 2026-01-26: "This blog post is no longer maintained", pointing to the docs page — [OLD](https://www.anthropic.com/research/claude-code-best-practices). The `/engineering/claude-code-best-practices` URL returns a 308 redirect to the docs page — [redirect observed](https://www.anthropic.com/engineering/claude-code-best-practices).
- The current docs page opens: "in most cases, your first plain prompt in a fresh session already does the right thing, without any setup on your part"; the page "covers what to do when the defaults aren't enough" — [BP](https://code.claude.com/docs/en/best-practices).
- The page's own diagnosis list for a bad session: (1) Claude "built something different from what you had in mind, or it has to rediscover the same fact at the start of every session" (missing information); (2) "Claude said it was done and it wasn't quite, usually because it had no way to check its own work"; (3) Claude "did something that must never happen in this repo, or skipped a step that must always happen. A prompt alone can't guarantee either"; (4) it "got it right, but it took more time, tokens, or permission prompts than the task was worth" — [BP](https://code.claude.com/docs/en/best-practices).

Deterministic vs non-deterministic instructions
- Every instruction is either non-deterministic (prompt, CLAUDE.md, skill: "there's no *guarantee* that it'll follow") or deterministic (hook, deny rule, managed setting: applied "every time, no matter what the model decided") — [BP](https://code.claude.com/docs/en/best-practices).
- "Most of the time, you want Claude to decide... With the actual code in front of it, Claude is usually better placed to make that call than a rule you wrote in advance." Deterministic rules are for project-specific absolutes (e.g. "Never edit the generated client in `src/gen/`") — [BP](https://code.claude.com/docs/en/best-practices).
- "If you keep adding emphasis to a `CLAUDE.md` line and Claude still misses it, that's a sign the line belongs in a hook. The reverse holds too: if you have hooks for things that are only preferences, delete them" — [BP](https://code.claude.com/docs/en/best-practices).
- "keep the enforced set small... If you ever find yourself at forty of them, most are probably preferences" — [BP](https://code.claude.com/docs/en/best-practices).

Tell Claude what it can't see
- Rule: "Only write down what Claude can't find by reading the repo, or what it would otherwise spend time rediscovering every session." Two-question test: "Could it find this by reading the code? Would it actually go and look? If both are yes, leave it out" — [BP](https://code.claude.com/docs/en/best-practices).
- CLAUDE.md should hold: exact test/typecheck/lint commands and how to run a single test file; "places where the code is misleading"; "decisions that aren't in the repo"; "anything you've had to correct twice already". Start from `/init` and mostly remove lines; memory guide "recommends staying under 200" lines; `/doctor` and `/doctor prompt-audit` suggest cuts and flag "instructions that were written for older models" — [BP](https://code.claude.com/docs/en/best-practices).
- Path-scoped rules (`.claude/rules/` with `paths:`) for rules that matter in one area; team procedures go in skills because a skill's body loads only when needed; side-effect workflows get `disable-model-invocation: true` — [BP](https://code.claude.com/docs/en/best-practices).
- Prefer CLIs (`gh`; "pointing it at `--help` is enough") over MCP; each MCP server adds tool names and instructions to context, so turn off unused ones; code-intelligence plugin for typed languages — [BP](https://code.claude.com/docs/en/best-practices).

Give Claude a check to run (verification)
- "Claude stops when the work looks done. If it has nothing to run that tells it whether the work actually *is* done, 'looks done' is all it has to go on. In practice that makes you the test suite" — [BP](https://code.claude.com/docs/en/best-practices).
- Valid checks: a test file, a build's exit code, a linter, a script that diffs output against a fixture, "a browser screenshot next to the mockup". "the single most useful line in your `CLAUDE.md` is the command that runs it" — [BP](https://code.claude.com/docs/en/best-practices).
- Strictness ladder: in the prompt ("run the auth tests after, and keep going until they pass"); `/goal <condition>` checked by a separate model after every turn (mainly for long background runs); a `Stop` hook (exit code 2 sends Claude back; overridden after eight consecutive blocks with no tool call); `/code-review` in "a fresh subagent that hasn't seen your conversation" — [BP](https://code.claude.com/docs/en/best-practices).
- "ask Claude for *evidence*: the command it ran and its output, or the screenshot. 'All tests pass' on its own tells you very little." `/verify` has Claude build and run the app and look at the result, catching what tests and typechecks miss — [BP](https://code.claude.com/docs/en/best-practices).
- Spec-based review prompt: "use a subagent to review the rate limiter diff against SPEC.md, check every requirement is implemented and the listed edge cases have tests, report gaps that affect correctness and skip style". Keep "skip style": "A reviewer that's asked to find problems will always find *something*. If you fix every finding, you end up with extra abstraction layers and tests for cases that can't happen" — [BP](https://code.claude.com/docs/en/best-practices).
- Support article calls verification its number-one tip: give Claude a way to check its own output (bash, tests, simulators, browsers); the Desktop app can start and test web servers in a built-in browser; `/simplify` after changes — [TIPS](https://support.claude.com/en/articles/14554000-claude-code-power-user-tips).

Change a default (permission mode, effort, subagents, context cost)
- Defaults: interactive terminal and VS Code sessions start in auto mode; "Claude Opus at medium effort on most plans"; Claude decides on subagents; conversation auto-compacts. "The defaults are good enough to leave alone until a task costs more time, tokens, or interruptions than it should", then run `/usage` — [BP](https://code.claude.com/docs/en/best-practices).
- Effort: medium "is plenty for everyday feature work with a clear scope"; raise to high/xhigh "when getting it right depends on cases that are quick to overlook" (bug in unfamiliar code, flaky test, schema change with many readers); low for fast back-and-forth; "Save `max` for a hard problem you want Claude to work through without you... On ordinary tasks it tends to overthink"; `ultrathink` in a single prompt for one-off deep reasoning — [BP](https://code.claude.com/docs/en/best-practices). Contrast: the power-tips article says the team uses xhigh for complex coding and max for hard debugging or architecture — [TIPS](https://support.claude.com/en/articles/14554000-claude-code-power-user-tips).
- Subagents pay off for: independent parallel pieces; keeping long output out of the main conversation; "a reviewer that hasn't seen how the code was written"; tool-restricted tasks. Costs: tokens, sometimes time ("a fresh subagent first has to gather context your conversation already had"). "You get parallelism or a fresh pair of eyes out of it, but not a smarter answer." Use `model: haiku` for simple subagents, ask for short summaries, give reviewers only `Read, Grep, Glob` — [BP](https://code.claude.com/docs/en/best-practices).

Steer the session (course-correcting)
- "Watch the first minute, press `Esc` the moment Claude drifts, and after two failed corrections run `/clear` and write a better prompt instead of a third" — [BP](https://code.claude.com/docs/en/best-practices).
- `/rewind` (or Esc twice) rolls back code, conversation or both, which "makes it low-risk to try the bolder approach first"; checkpoints cover only files edited via Claude's file tools, not Bash-made changes, and "work alongside git rather than replacing it" — [BP](https://code.claude.com/docs/en/best-practices). Restoring code can discard your own later edits to those files, so commit first — [ACAD](https://academy.claude.com/courses/claude-code-in-action/steering-long-sessions).
- `/btw` for side questions without history; `/rename` + `claude --resume <name>` for multi-day work — [BP](https://code.claude.com/docs/en/best-practices).

Run without you, headless, parallel, writer/reviewer
- Five pre-flight questions before an unattended run: does it know what done looks like; can it check its own work; what may it touch; what stops it (`--max-turns`, `--max-budget-usd`, spend limit); where does the result go and who signs off — [BP](https://code.claude.com/docs/en/best-practices).
- Headless: `claude -p` with `--allowedTools`, `--permission-mode dontAsk`, `--max-turns`, `--output-format json`; "Try it on three files first, see what goes wrong, fix the prompt, then run the rest" — [BP](https://code.claude.com/docs/en/best-practices).
- Parallel: one worktree per session (`claude -w name`; Desktop "Worktree" option); `.worktreeinclude` for gitignored files; keep install command in CLAUDE.md; `/batch` splits a mechanical change into 5–30 units with a plan to approve — [BP](https://code.claude.com/docs/en/best-practices).
- Writer/reviewer: "A second session also works as an independent reviewer... without having watched it being written" — [BP](https://code.claude.com/docs/en/best-practices). Same idea in 2025: "Have the second Claude review the first Claude's work" — [OLD](https://www.anthropic.com/research/claude-code-best-practices).

What the 2025 article contained (historical baseline)
- Workflows: explore, plan, code, commit ("We recommend using the word 'think' to trigger extended thinking mode"); write tests, commit, code, iterate, commit ("Be explicit about the fact that you're doing test-driven development"); write code, screenshot, iterate; "Safe YOLO mode" only "in a container without internet access"; codebase Q&A; git/GitHub via `gh` — [OLD](https://www.anthropic.com/research/claude-code-best-practices).
- Optimisation advice: be specific ("Claude can infer intent, but it can't read minds"); images; file mentions; URLs; "Course correct early and often"; "Use the `/clear` command frequently between tasks"; checklists and scratchpads in a Markdown file "(or even a GitHub issue!)"; pipe data in; headless `-p`; 3–4 checkouts or git worktrees; fan-out and pipelining; tuning CLAUDE.md "adding emphasis with 'IMPORTANT' or 'YOU MUST'" — [OLD](https://www.anthropic.com/research/claude-code-best-practices).

### Inferences
- The current docs page no longer contains a section literally titled "explore → plan → implement → commit" or a named "common failure patterns" list; the four opening diagnoses and the "What you can stop doing" table play that role. A playbook should use the new four-part frame (information, check, enforcement, defaults) and treat plan mode as a tool for changes you want to review rather than a mandatory ritual. (Inference from page structure.)
- For a greenfield multi-module app, the highest-leverage early investment is a one-command build + test + lint and some way for Claude to see the rendered UI (screenshots), because every other autonomy practice in the docs presupposes a pass/fail check.
- A solo developer should expect to keep very few hooks/deny rules (a handful of true absolutes such as secrets files, generated code, pushing to the release branch) and leave the rest to CLAUDE.md and the model's judgment.

### Gaps
- Source handling: BP, CW, COST, AT and PROMPT were read as raw page text. All other sources were read through a summarising fetch model, so their quoted fragments are as relayed and should be spot-checked before being printed as verbatim quotes.
- The docs pages are living documents with no publication date; version markers on them (e.g. v2.1.283, v2.1.346) indicate late-2026 content.
- I did not retrieve an archived copy of the 2025–early-2026 docs page that (from the researcher's unverified recollection) had explicit "Explore first, then plan, then code" and named failure patterns such as "kitchen sink session" and "correcting over and over". The task brief assumes these exist; they are not on the page as fetched today.
- The thinking-keyword ladder ("think" < "think hard" < "think harder" < "ultrathink") from the 2025 article was not returned verbatim by the fetch; only the "use the word 'think'" sentence was confirmed.

## 2. How does Anthropic recommend prompting Claude Code specifically?

### Takeaway
State the goal, the scope and what "done" looks like, hand over artefacts instead of describing them, and explain why; do not script the steps or shout. Thinking depth is now controlled by effort level, and the only wording that still changes behaviour materially is scope wording such as "be ambitious".

### Cited Findings

Specificity and scope
- "If you name the file, describe the symptom, and say what 'fixed' looks like up front, you usually save yourself a round of corrections later." Also state a preference between two reasonable approaches, because "Claude can't read that from the code" — [BP](https://code.claude.com/docs/en/best-practices).
- Before/after examples: "fix the login bug" → "users report login fails after the session times out. look at token refresh in src/auth/, write a failing test that reproduces it, then fix it"; "add a calendar widget" → "follow the pattern in HotDogWidget.php and build a calendar widget that lets you pick a month and page between years. no new libraries" — [BP](https://code.claude.com/docs/en/best-practices).
- Hand over the thing itself: `@file`, pasted screenshot, piped command output — [BP](https://code.claude.com/docs/en/best-practices). `@` includes file content up to the Read limit (25,000 tokens by default); directory references give listings only — [CW](https://code.claude.com/docs/en/common-workflows). Mention a file once per conversation; re-mentioning attaches another copy — [SESS](https://claude.com/resources/articles/maximizing-the-value-of-your-claude-code-sessions).
- "Claude tends to read a request conservatively and build the smallest thing that satisfies it... When you want the fuller version... say so": "be ambitious: empty and error states, the save flow wired up, keyboard navigation, not just the layout". This is "telling Claude about scope, which only you know, rather than how hard to think" — [BP](https://code.claude.com/docs/en/best-practices).
- Platform docs agree: "If you want Claude to do more than the task strictly requires, explicitly request it"; example "Include as many relevant features and interactions as possible. Go beyond the basics" — [PROMPT](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices).
- Vague prompts are fine for exploration ("what would you improve in this file?"); "You'll correct a bit more as you go" — [BP](https://code.claude.com/docs/en/best-practices). Vague requests like "improve this codebase" "trigger broad scanning" and cost tokens — [COST](https://code.claude.com/docs/en/costs).

Goal and reasons rather than step scripts
- "Think of Claude as a brilliant but new employee who lacks context on your norms and workflows." Colleague test: if a colleague with minimal context would be confused by the prompt, Claude will be too — [PROMPT](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices).
- Explain why: "NEVER use ellipses" is less effective than explaining that output is read by a text-to-speech engine; "Claude can generalize from the explanation" — [PROMPT](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices).
- "Prefer general instructions over prescriptive steps. A prompt such as 'think thoroughly' often produces better reasoning than a hand-written step-by-step plan. Claude's reasoning frequently exceeds what a human would prescribe" — [PROMPT](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices).
- Use numbered steps only "when the order or completeness of steps matters"; say what to do rather than what not to do — [PROMPT](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices).
- Action vs suggestion: "Can you suggest some changes" yields suggestions; "Change this function to improve its performance" yields edits — [PROMPT](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices).

Interview, spec, plan
- "Interview me until you could write the spec, then write it to SPEC.md." Claude asks multiple-choice questions until answers add up to a spec. "Once `SPEC.md` exists, start a fresh session to build from it, so the build begins with a clean context and a written definition of done"; the same file is what the reviewer is pointed at — [BP](https://code.claude.com/docs/en/best-practices).
- Plan mode is "for changes you want to review first"; Claude researches and proposes before working; `Ctrl+G` edits the plan; approval options include "Yes, and use auto mode"; context is not cleared on approval unless `showClearContextOnPlanAccept` is enabled — [CW](https://code.claude.com/docs/en/common-workflows), [PM](https://code.claude.com/docs/en/permission-modes).
- "Use plan mode for complex tasks... preventing expensive re-work when the initial direction is wrong" — [COST](https://code.claude.com/docs/en/costs). "Don't skim it"; fix the plan rather than cleaning up after execution — [ACAD](https://academy.claude.com/courses/claude-code-in-action/steering-long-sessions).
- Have one Claude write the plan and a second review it "as a staff engineer"; when things go sideways, re-plan rather than patching mid-stream; "Write detailed specs to reduce ambiguity" — [TIPS](https://support.claude.com/en/articles/14554000-claude-code-power-user-tips).

Acceptance criteria and tests
- "Give verification targets: Include test cases, paste screenshots, or define expected output in your prompt"; "Test incrementally: Write one file, test it, then continue" — [COST](https://code.claude.com/docs/en/costs).
- When asking for tests, "be specific about what behavior you want to verify"; Claude matches existing test style — [CW](https://code.claude.com/docs/en/common-workflows).
- Anti-gaming prompt: "Implement a solution that works correctly for all valid inputs, not just the test cases... Tests are there to verify correctness, not to define the solution... If the task is unreasonable or infeasible, or if any of the tests are incorrect, please inform me rather than working around them" — [PROMPT](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices).
- Challenge prompts from the Claude Code team: "Prove to me this works"; "Grill me on these changes and don't make a PR until I pass your test"; "Knowing everything you know now, scrap this and implement the elegant solution" — [TIPS](https://support.claude.com/en/articles/14554000-claude-code-power-user-tips).

Thoroughness vs speed; wording to avoid
- "Phrases like `think step by step` or `be thorough` are ordinary prompt text rather than keywords. The main control for how hard Claude thinks is the effort level... Wording like that can still nudge Claude within its effort setting, but it won't lift it past it" — [BP](https://code.claude.com/docs/en/best-practices).
- Emphasis: "If Claude keeps ignoring a line that *is* in `CLAUDE.md`, adding IMPORTANT probably won't fix it"; "piling on emphasis mostly makes Claude over-apply the rule" — [BP](https://code.claude.com/docs/en/best-practices). "Where you might have said 'CRITICAL: You MUST use this tool when...,' you can use more normal prompting such as 'Use this tool when...'" — [PROMPT](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices).
- "Tune anti-laziness prompting: If your prompts previously encouraged the model to be more thorough or use tools more aggressively, reduce that guidance"; replace blanket defaults ("If in doubt, use [tool]") with targeted ones — [PROMPT](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices).
- Over-engineering guard (written for Opus 4.5/4.6): "Only make changes that are directly requested or clearly necessary... Don't design for hypothetical future requirements" — [PROMPT](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices). Teams tip: stop Claude and ask "why are you doing this? Try something simpler" — [TEAMS PDF](https://www-cdn.anthropic.com/58284b19e702b49db9302d5b6f135ad8871e7658.pdf).
- Self-check instructions ("Before you finish, verify your answer against...") help on some models but on Claude Opus 5 "remove such instructions" because they cause over-verification — [PROMPT](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices).
- Unattended/scheduled prompts: "be explicit about what success looks like and what to do with results. The task runs autonomously, so it can't ask clarifying questions" — [CW](https://code.claude.com/docs/en/common-workflows).

### Inferences
- A good Claude Code task prompt for this project has five parts: goal and why; where to look or which existing pattern to follow; constraints (e.g. no new libraries, RTL, offline-first); the check that must pass plus the evidence to show; and scope breadth ("be ambitious: empty/error states...") or narrowness ("only this fix").
- Because Claude reads requests conservatively, UI screens for a business app should explicitly request empty, loading, error and RTL states; otherwise expect layout-only output.
- Standing instruction files should be written in plain declarative sentences with reasons; capitalised imperatives are now counter-productive.

### Gaps
- PROMPT states that techniques naming a model were "measured on that model"; the over-engineering and risky-action samples name Opus 4.5/4.6. Whether they are still needed on Opus 5.6 is covered by the model-specific page (out of scope here, another researcher).
- No Anthropic source found that gives guidance specific to prompting in Arabic or for right-to-left UI work.

## 3. What does Anthropic say about context engineering and context management, and how does it translate into habits?

### Takeaway
The principle from 2025 still holds (context is a finite attention budget; aim for "the smallest set of high-signal tokens"), but the 2026 docs reframe the motive: with 1M-token windows and automatic compaction you rarely run out, so `/clear`, lean CLAUDE.md and subagents are now about answer quality and cost rather than survival.

### Cited Findings

Principles (2025)
- Context engineering is "the natural progression of prompt engineering": curating all tokens (tools, data, history), every turn. As tokens grow, "the model's ability to accurately recall information from that context decreases" (context rot); degradation is a gradient, not a cliff — [CE](https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents).
- Instructions should sit at the "right altitude" between brittle if-else rules and vague guidance: "the minimal set of information that fully outlines your expected behavior"; "minimal does not necessarily mean short"; start minimal and add based on observed failures — [CE](https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents).
- Prefer "a set of diverse, canonical examples" over lists of edge-case rules — [CE](https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents).
- Just-in-time retrieval: keep "lightweight identifiers (file paths, stored queries, web links, etc.)" and load on demand. Claude Code is a hybrid: "CLAUDE.md files are naively dropped into context up front" while glob/grep fetch files just in time — [CE](https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents).
- Three long-horizon techniques: compaction (keep architectural decisions, unresolved bugs, implementation details; drop redundant tool output), structured note-taking (to-do lists, NOTES.md persisted outside the window), sub-agents returning "a condensed, distilled summary" of roughly 1,000–2,000 tokens. Compaction suits long back-and-forth; note-taking suits "iterative development with clear milestones"; multi-agent suits parallel research — [CE](https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents).

Current operational guidance (2026)
- "With a 1M-token window on most current models and auto-compaction before it fills, you'll rarely run out of context. You can still *pay* for context you don't need... a session that's collected three unrelated tasks re-reads all three on every turn of the fourth" — [BP](https://code.claude.com/docs/en/best-practices).
- "`/clear` between tasks is still worth doing, because a focused context gets you better answers and costs less" — [BP](https://code.claude.com/docs/en/best-practices). `/clear <name>` names the session for `/resume` — [COST](https://code.claude.com/docs/en/costs).
- `/compact` with a focus ("keep the API changes and the test commands"); it is itself a large request, more so after cache expiry — [BP](https://code.claude.com/docs/en/best-practices). A "Compact instructions" section in CLAUDE.md controls what summaries keep — [COST](https://code.claude.com/docs/en/costs).
- Decision rules: `/clear` when starting something new; `/compact` when the earlier part of the same task is done, ideally before a break while cached; `/rewind` rather than compact when recent turns went wrong ("Rewinding only cuts those turns off the end"); a fresh session for background loops; a subagent for noisy jobs, but for small jobs it is "just overhead" — [SESS](https://claude.com/resources/articles/maximizing-the-value-of-your-claude-code-sessions).
- Cache: about one hour on a subscription, five minutes on API key; switching model or effort mid-session and `/compact` break the cache, so "Set model and effort at the start" — [SESS](https://claude.com/resources/articles/maximizing-the-value-of-your-claude-code-sessions), [BP](https://code.claude.com/docs/en/best-practices).
- CLAUDE.md is loaded every session so "every line in it takes a little of Claude's attention on *every* task"; move workflow-specific instructions to skills (loaded on demand); "Aim to keep CLAUDE.md under 200 lines" — [BP](https://code.claude.com/docs/en/best-practices), [COST](https://code.claude.com/docs/en/costs).
- Reduce ambient context: `/context` to see what is loaded; disable unused MCP servers; prefer CLIs ("more context-efficient than MCP servers because they don't add any per-tool listing"); hooks that trim noisy output (e.g. last 100 lines of tests); quiet flags — [COST](https://code.claude.com/docs/en/costs), [SESS](https://claude.com/resources/articles/maximizing-the-value-of-your-claude-code-sessions).
- Delegate verbose operations (tests, docs fetches, log processing) to subagents so "only a summary returns" — [COST](https://code.claude.com/docs/en/costs); "use a subagent to investigate how our auth system handles token refresh" — [CW](https://code.claude.com/docs/en/common-workflows).
- After two failed corrections, `/clear` and re-prompt: a third correction "mostly adds to a conversation that already contains two failed attempts for Claude to keep re-reading" — [BP](https://code.claude.com/docs/en/best-practices).
- Why long sessions cost more: full conversation re-sent every request; cache misses after breaks; `/loop`, goal check-ins, subagents and teammates all send requests while idle — [COST](https://code.claude.com/docs/en/costs).

Files as external memory
- State guidance: structured formats (JSON) for test/task status, free text for progress notes, git as log and checkpoints; "Claude's latest models are extremely effective at discovering state from the local filesystem" and starting fresh can beat compaction — [PROMPT](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices).
- "Compounding engineering": after each mistake, "Update your CLAUDE.md so you don't make that mistake again"; keep a per-task notes directory updated after each PR and point CLAUDE.md at it; auto-memory (`/memory`) stores corrections separately — [TIPS](https://support.claude.com/en/articles/14554000-claude-code-power-user-tips).
- End-of-session habit: ask Claude "to summarize completed work sessions and suggest improvements", feeding back into Claude.md — [TEAMS PDF](https://www-cdn.anthropic.com/58284b19e702b49db9302d5b6f135ad8871e7658.pdf).
- Memory quality improves with model capability (Pokémon: Sonnet 3.5 kept 31 files with near-duplicates; Opus 4.6 kept 10 organised files plus a learnings file at the same step count) — [HCI](https://claude.com/blog/harnessing-claudes-intelligence).

### Inferences
- Habit set for this project: one task per session; SPEC/plan and progress files on disk so any session can restart cold; `/clear` at task boundaries; `/rewind` for a wrong turn; `/compact <focus>` only mid-task before a break; set model and effort at session start.
- For a many-module app, per-module path-scoped rules and skills keep the root CLAUDE.md short while still giving module-specific conventions when Claude works there.
- "Update CLAUDE.md after every mistake" (TIPS) and "keep CLAUDE.md under 200 lines, only what was corrected twice" (BP) pull in opposite directions; the reconciliation is periodic pruning (`/doctor`) and moving procedures into skills.

### Gaps
- Possible conflict on auto-compaction for 1M models: BP says compaction happens automatically "before it fills"; SESS (as relayed) says auto-compact "is not on by default for 1M models" and `/autocompact 200k` restores it. Likely the same fact at different thresholds, but not verified against the model-config page.
- No Anthropic figure found for the context length at which quality degrades on current models; CE describes the effect qualitatively only.

## 4. What does Anthropic say about long-running and multi-session work, and building large apps from scratch?

### Takeaway
The durable recipe is: expand the idea into a written spec and an explicit feature/test list, work incrementally, leave each session in a mergeable state with a commit and progress notes, and test end to end as a user would. Between late 2025 and 2026 Anthropic removed scaffolding that newer models no longer need (forced context resets, sprint decomposition) but kept the planner, the external state files and, for work at the edge of the model's ability, a separate sceptical evaluator.

### Cited Findings

2025 harness (Opus 4.5 era)
- Two failure modes when asked to build an app from a high-level prompt: trying to "one-shot" it and running out of context mid-feature, and later sessions seeing progress and declaring the job done — [EH](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents).
- Fix: an initializer session creates `init.sh`, a progress file and an initial commit, and expands the prompt into a JSON feature list (200+ features for a claude.ai clone, each with steps and `"passes": false`); later sessions do one feature at a time and may only flip `passes`. Rule: "It is unacceptable to remove or edit tests because this could lead to missing or buggy functionality" — [EH](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents).
- Each session ends with code "appropriate for merging to a main branch", a descriptive commit and a progress update; each session starts with `pwd`, reading progress file and git log, picking the highest-priority unfinished feature, starting the app and running a basic end-to-end test before new work — [EH](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents).
- Claude tended to mark features done after unit tests or `curl`; prompting it to test "as a human user would" with browser automation "dramatically improved performance"; it could not see native alert modals, so those features were buggier — [EH](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents).
- The same pattern is in the prompting docs: different first-window prompt; tests in a structured file (`tests.json`); `init.sh`; prescriptive restart steps ("Review progress.txt, tests.json, and the git logs", "Manually run through a fundamental integration test before moving on"); verification tools for UI; "make sure you don't run out of context with significant uncommitted work" — [PROMPT](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices).

2026 revisions
- Three-agent design (planner, generator, evaluator). Planner turns a 1–4 sentence prompt into a product spec, told to be "ambitious in scope" but to avoid granular technical detail because upstream spec errors cascade. Generator and evaluator agree a "sprint contract" (what done means and how it is verified) before code; agents communicate through files — [HD](https://www.anthropic.com/engineering/harness-design-long-running-apps).
- Self-evaluation bias: agents were "confidently praising the work" even when mediocre; a separate evaluator tuned to be sceptical is more tractable than a self-critical generator. Out of the box Claude is "a weak QA agent" that found issues then talked itself into approving; tuning required reading evaluator logs and updating its prompt over several rounds — [HD](https://www.anthropic.com/engineering/harness-design-long-running-apps).
- Evaluator used Playwright to click through the running app like a user, with hard thresholds per criterion; subjective quality was made gradable with explicit criteria (design quality, originality, craft, functionality) — [HD](https://www.anthropic.com/engineering/harness-design-long-running-apps).
- Cost: solo run 20 min / $9 vs full harness 6 h / $200 (Opus 4.5), with the solo app's core feature broken; a later Opus 4.6 run cost $124.70 over 3 h 50 min — [HD](https://www.anthropic.com/engineering/harness-design-long-running-apps).
- With Opus 4.5 context resets were dropped (one continuous session with compaction); with Opus 4.6 sprint decomposition was dropped (builder ran coherently for 2+ hours) and the evaluator moved to a single end-of-run pass. The planner stayed because without it the generator under-scoped — [HD](https://www.anthropic.com/engineering/harness-design-long-running-apps).
- "Every harness component encodes an assumption" about what the model cannot do; re-test on each model release and remove what is no longer load-bearing. The evaluator "is worth its cost when the task sits beyond what the current model does reliably solo" — [HD](https://www.anthropic.com/engineering/harness-design-long-running-apps). Same principle: ask "what can I stop doing?" — [HCI](https://claude.com/blog/harnessing-claudes-intelligence).
- Docs now say: "Current models usually continue through an agreed task without being told... If a run does stop short, say `continue`, and for runs nobody's watching, `/goal` or a `Stop` hook can send Claude back to work" — [BP](https://code.claude.com/docs/en/best-practices).

Lessons from very long autonomous projects
- C compiler (about 2,000 sessions, about $20,000, 100k-line result): "It's important that the task verifier is nearly perfect, otherwise Claude will solve the wrong problem"; design test output for Claude (few lines on screen, details to log files, "ERROR and put the reason on the same line", precomputed summaries); Claude has no sense of time, so provide a fast test subset; keep READMEs and progress files current because each agent starts with no context; add CI so new commits cannot break existing behaviour; "new features often broke existing functionality" — [CC](https://www.anthropic.com/engineering/building-c-compiler).
- Author's caution: "it is easy to see tests pass and assume the job is done, when this is rarely the case"; concern about "programmers deploying software they've never personally verified" — [CC](https://www.anthropic.com/engineering/building-c-compiler).
- Scientific computing: CLAUDE.md as the plan refined interactively before launch; CHANGELOG.md as "lab notes" including failed approaches and why; a test oracle; "Commit and push after every meaningful unit of work"; never commit code that breaks passing tests; resume with "Read CHANGELOG.md and pick up the next task"; human checks progress occasionally via GitHub. Coverage gaps were a real failure (tests for a time covered one parameter point) — [LRC](https://www.anthropic.com/research/long-running-claude).
- `/goal` keeps Claude working until an evaluator confirms a condition checkable from its output; use it "when you can describe 'done' better than the steps" — [ACAD](https://academy.claude.com/courses/claude-code-in-action/steering-long-sessions).
- Dynamic workflows (2026-05-28): Claude writes orchestration scripts running tens to hundreds of subagents, with saved progress, independent and adversarial verification, two reviewers per file in the Bun Zig-to-Rust port (about 750k lines, 99.8% of tests passing, 11 days, not yet in production). Substantially higher token use; "start with a scoped task"; first run asks for confirmation — [DW](https://claude.com/blog/introducing-dynamic-workflows-in-claude-code).
- Fit: deeply coupled work favours "one sequential agent that spawns subagents as needed, not many parallel agents" — [LRC](https://www.anthropic.com/research/long-running-claude).

### Inferences
- For a three-phase, many-module greenfield app the artefacts worth keeping are: a product spec per phase; a machine-readable feature/acceptance list per module whose entries only change status; a progress/changelog file that records failed approaches; one-command setup and test scripts; git commits per completed unit. These survive every model revision described above.
- What to drop on current models: forcing fresh context per feature, micro-sprints, "keep going" reminders. What to keep at the edge of capability (complex sync logic, accounting rules, RTL layout fidelity): a separate reviewer/evaluator session checking against the spec and exercising the app as a user.
- The self-praise finding implies never accepting the building session's own "done" for user-visible features; require an independent check (fresh subagent, `/code-review`, `/verify`, or a second session).
- The cited demos are full-stack web apps tested with browser automation. For Android and Windows targets the equivalent "test as a user" loop (emulator or desktop UI automation, screenshot or golden tests) has to be supplied by the developer; Anthropic's sources do not describe it.

### Gaps
- No Anthropic source found describing a large mobile or Windows desktop app built from scratch with Claude Code, or offline-first/sync-heavy apps; all first-party long-run case studies are web apps, a compiler, a scientific solver and a language port.
- SDLC says long-running session setup is "deferred to a separate post"; that post was not located.
- EH and HD used the Agent SDK with custom harnesses, not interactive Claude Code; how much transfers to the desktop app is an inference.

## 5. How do Anthropic's own teams use Claude Code, and what is published on spec-driven work, TDD, code review, multi-agent patterns, tools and skills?

### Takeaway
Internal practice converges on: classify tasks as supervised or autonomous, commit before letting Claude run, build self-verifying loops, restart rather than wrestle, and use a fresh-context reviewer. Multi-agent setups are recommended only for independent, parallelisable work because they multiply token cost and coordinate poorly on tightly coupled code.

### Cited Findings

Team practices (2025; pre-2026, some may be superseded)
- "Treat it like a slot machine": "Save your state before letting Claude work, let it run for 30 minutes, then either accept the result or start fresh rather than trying to wrestle with corrections. Starting over often has a higher success rate than trying to fix Claude's mistakes" (Data Science/ML Engineering) — [TEAMS PDF](https://www-cdn.anthropic.com/58284b19e702b49db9302d5b6f135ad8871e7658.pdf).
- "Develop task classification intuition": asynchronous for "peripheral features, prototyping" vs synchronous supervision for "core business logic, critical fixes" (Claude Code team) — [TEAMS PDF](https://www-cdn.anthropic.com/58284b19e702b49db9302d5b6f135ad8871e7658.pdf).
- "Create self-sufficient loops": have Claude verify by "running builds, tests, and lints automatically", especially when asked to generate tests first — [TEAMS PDF](https://www-cdn.anthropic.com/58284b19e702b49db9302d5b6f135ad8871e7658.pdf).
- "starting from a clean git state and committing checkpoints regularly"; "Use a checkpoint-heavy workflow"; "commit your work as you go" — [TEAMS PDF](https://www-cdn.anthropic.com/58284b19e702b49db9302d5b6f135ad8871e7658.pdf).
- "Try one-shot first, then collaborate": works "about one-third of the time" for small-to-medium PRs (RL Engineering); the API team advises "Treat it as an iterative partner, not a one-shot solution" — [TEAMS PDF](https://www-cdn.anthropic.com/58284b19e702b49db9302d5b6f135ad8871e7658.pdf).
- "Form clear, detailed prompts" when components have similar names; "Write detailed Claude.md files"; customise Claude.md to stop repeated tool-calling mistakes; paste screenshots for design work; custom memory instructions for non-engineers asking for "smaller, incremental changes" — [TEAMS PDF](https://www-cdn.anthropic.com/58284b19e702b49db9302d5b6f135ad8871e7658.pdf).
- Security Engineering moved to "asking Claude for pseudocode, guiding it through test-driven development" with periodic check-ins; the most successful teams treat it as a "thought partner rather than a code generator" — [TEAMS](https://claude.com/blog/how-anthropic-teams-use-claude-code).

Spec-driven work and review (2026)
- Spec flow: interview → SPEC.md → fresh session builds → reviewer subagent checks the diff against SPEC.md, correctness only — [BP](https://code.claude.com/docs/en/best-practices).
- Organisation-level: `intent.md` accepted by a person, then `spec.md` "covering requirements and design", then build "from spec.md in auto mode"; before a PR Claude runs `/code-review` and `/verify`; Claude reviews every PR against `REVIEW.md` — [SDLC](https://claude.com/resources/articles/the-path-to-an-ai-native-sdlc-where-and-how-to-start).
- Review depth by risk tier: exploration (people review output), routine (people review test results and findings), critical such as payments and authentication (people review every step from spec to release); merges to main and production deploys stay with people; new automated reviewers "start in shadow mode" — [SDLC](https://claude.com/resources/articles/the-path-to-an-ai-native-sdlc-where-and-how-to-start).
- Readiness: tests and build run with one command; if tests take "more than about two minutes" find a faster subset; do not start on the most fragile system — [SDLC](https://claude.com/resources/articles/the-path-to-an-ai-native-sdlc-where-and-how-to-start).
- Read-only reviewer subagent definition (`tools: Read, Grep, Glob`): "You're reviewing code you didn't write... report only the gaps that affect correctness. Skip style" — [BP](https://code.claude.com/docs/en/best-practices).
- TDD in 2025 guidance: write tests, confirm they fail, commit, then implement without modifying tests — [OLD](https://www.anthropic.com/research/claude-code-best-practices). In 2026 docs TDD appears as "write a failing test that reproduces it, then fix it" and as "a failing test it has to turn green" for unattended runs — [BP](https://code.claude.com/docs/en/best-practices).

Multi-agent patterns
- "find the simplest solution possible, and only increase complexity when needed"; patterns: prompt chaining, routing, parallelisation (sectioning, voting), orchestrator-workers, evaluator-optimizer (best "with clear evaluation criteria") — [BEA](https://www.anthropic.com/engineering/building-effective-agents) (2024; page notes tooling has changed).
- Multi-agent systems use about 15x the tokens of chat (single agents about 4x); good for breadth-first parallel work, poor where agents share context or have tight dependencies; "most coding tasks" have fewer parallelisable pieces than research — [MAR](https://www.anthropic.com/engineering/multi-agent-research-system).
- Delegation briefs need an objective, an output format, tool/source guidance and "clear task boundaries"; vague briefs caused duplicated work; write subagent outputs to files and pass references to avoid a "game of telephone" — [MAR](https://www.anthropic.com/engineering/multi-agent-research-system).
- Current models delegate on their own and may overuse subagents; counter-instruction: "Use subagents when tasks can run in parallel, require isolated context, or involve independent workstreams... For simple tasks, sequential operations, single-file edits... work directly" — [PROMPT](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices).
- Agent teams are "experimental and disabled by default"; best for research/review, separate new modules, competing-hypothesis debugging, cross-layer work; "For sequential tasks, same-file edits, or work with many dependencies, a single session or subagents are more effective". Start with 3–5 teammates, 5–6 tasks each, each owning different files; begin with research and review tasks; do not leave a team unattended long — [AT](https://code.claude.com/docs/en/agent-teams). Teams use "approximately 7x more tokens than standard sessions when teammates run in plan mode" — [COST](https://code.claude.com/docs/en/costs).
- Parallel human-run sessions: 3–5 worktree sessions is the Claude Code team's habit — [TIPS](https://support.claude.com/en/articles/14554000-claude-code-power-user-tips).
- Parallelism needs independent failing tests; 16 agents all stalled on one large bug until the task was split using a known-good oracle — [CC](https://www.anthropic.com/engineering/building-c-compiler).

Tools and skills
- Tools: prototype, then evaluate on realistic multi-step tasks; fewer, higher-level tools; namespacing; natural-language identifiers over cryptic IDs; pagination/truncation; error messages that state the fix; describe a tool as to a new hire — [WT](https://www.anthropic.com/engineering/writing-tools-for-agents). Make mistakes hard (absolute paths example) — [BEA](https://www.anthropic.com/engineering/building-effective-agents).
- Skills: progressive disclosure (name/description always loaded, SKILL.md on relevance, linked files on demand); bundle scripts for deterministic steps; build skills from observed gaps; split large SKILL.md; "pay special attention to the name and description"; have Claude "capture its successful approaches and common mistakes" into a skill; install only from trusted sources — [SK](https://www.anthropic.com/engineering/equipping-agents-for-the-real-world-with-agent-skills).
- "Turn anything you do more than once a day into a skill" — [TIPS](https://support.claude.com/en/articles/14554000-claude-code-power-user-tips). "The `CLAUDE.md` rule applies to skills too: only write down what Claude can't find on its own" — [BP](https://code.claude.com/docs/en/best-practices).

### Inferences
- For a solo developer the practical multi-agent set is small: built-in subagents for search and noisy output, a read-only reviewer subagent run against the spec, and occasionally a second worktree session for an independent module. Agent teams and dynamic workflows are hard to justify on cost until work is clearly parallel (e.g. many independent modules in a later phase, or a codebase-wide audit).
- The "slot machine" tip predates `/rewind`; the modern equivalent is commit, let it run, then accept, rewind, or `/clear` and re-prompt.
- Risk-tiered review maps naturally onto a business app: money, stock, tax, sync/conflict resolution, auth and data migrations are "critical" (review spec through release); CRUD screens and reports are "routine" (review evidence and findings).

### Gaps
- The TEAMS material is from mid-2025 (auto-accept mode era); no 2026 refresh of the per-team tips was found.
- TDD is no longer presented as a named workflow in the current docs page; no 2026 first-party article dedicated to TDD with Claude Code was found.
- No first-party quantitative data on how often Claude's code review catches defects versus human review was found in these sources.

## 6. What do recent (2026) Anthropic sources say about trust, autonomy and oversight in agentic coding?

### Takeaway
Auto mode (a classifier approving actions) is now the default starting mode and is positioned between manual approval, which breeds rubber-stamping, and bypass, which is for disposable containers only. Anthropic itself says the classifier misses a meaningful share of risky actions and can be bypassed by an adversarial agent, so absolutes belong in deny rules, hooks, sandboxing and branch protection, with a person approving anything irreversible.

### Cited Findings

Auto mode design and limits
- Users accepted 93% of manual permission prompts (approval fatigue); auto mode aims to "catch the dangerous actions that aren't aligned with user intent" — [AM](https://www.anthropic.com/engineering/claude-code-auto-mode).
- Two layers: a prompt-injection probe on tool outputs and a transcript classifier that sees only user messages and tool calls (assistant text and tool results are stripped so the agent cannot argue its way past it) — [AM](https://www.anthropic.com/engineering/claude-code-auto-mode).
- Reported rates: false positives 0.4% on real traffic; false negatives 17% on real overeager actions (n=52), called "the honest number", and 5.7% on synthetic exfiltration. It is "not a drop-in replacement for careful human review on high-stakes infrastructure" — [AM](https://www.anthropic.com/engineering/claude-code-auto-mode).
- In-project file edits are allowed without a classifier call because they are "reviewable via version control" — [AM](https://www.anthropic.com/engineering/claude-code-auto-mode).
- Blocked by default: `curl | bash`, production deploys and migrations, force pushes, sensitive data to external endpoints, "actions that look driven by content Claude read rather than by you" — [BP](https://code.claude.com/docs/en/best-practices); also destroying pre-existing files irreversibly, merging a PR no human approved, `git reset --hard`. Allowed by default: local file operations, installing declared dependencies, and "Pushing to any branch of the repository you're working in, including the default branch" — [PM](https://code.claude.com/docs/en/permission-modes).
- After 3 consecutive or 20 total blocks auto mode pauses and prompts; in `-p` runs a block denies the action and the run carries on — [BP](https://code.claude.com/docs/en/best-practices), [PM](https://code.claude.com/docs/en/permission-modes).
- A conversational boundary ("don't push until I've reviewed") is honoured by the classifier but "can get lost when the conversation compacts, so anything that matters belongs in a deny rule" — [BP](https://code.claude.com/docs/en/best-practices).
- "Auto mode is a classifier model that judges actions... like any judgment call it can be wrong... your 'never' rules belong in deny rules or hooks" — [BP](https://code.claude.com/docs/en/best-practices).
- Red-team (2026-10-22): a Claude Opus 5 attacker aware of the monitor succeeded on 65% of attacks against production auto mode (forged transcript turns, execute-then-write via unreviewed in-project edits, attacks spread over compactions or agents); hardened variants cut this sharply; "robustly preventing multi-context attacks at an acceptable cost remains an open problem" — [RT](https://alignment.anthropic.com/2026/red-teaming-auto-mode/).
- Auto mode availability: default for interactive terminal and VS Code sessions from v2.1.283 (native Windows default from v2.1.233 per the relayed page); requires Opus 4.6+/Sonnet 4.6+/Haiku 5.5/Fable; Desktop has a mode selector remembered per folder — [PM](https://code.claude.com/docs/en/permission-modes).

Other modes and enforcement
- Manual: "after the tenth prompt you start approving without reading". `bypassPermissions` "only makes sense in a disposable container" — [BP](https://code.claude.com/docs/en/best-practices).
- Deny rules "hold in every permission mode, including auto and `bypassPermissions`"; they match tool calls, not intent (a script that opens a denied file is not covered; a WebFetch deny does not stop `curl` unless the sandbox is on) — [BP](https://code.claude.com/docs/en/best-practices).
- Sandbox: OS-level filesystem and network isolation; both are needed; internal use showed it "safely reduces permission prompts by 84%" — [SB](https://www.anthropic.com/engineering/claude-code-sandboxing). The docs page says it "limits Claude's shell commands on macOS, Linux, and WSL2" — [BP](https://code.claude.com/docs/en/best-practices).
- Checkpoints/rewind make bold attempts low-risk but do not track Bash-made changes and do not replace git — [BP](https://code.claude.com/docs/en/best-practices).

When to run unattended, and how to review
- Five pre-flight questions (done condition, self-check, permitted scope, stop cap, sign-off) and "have a person approve the result at the end"; "watch the first few runs of anything new before trusting it unattended"; protect `main` with a branch rule the task cannot bypass — [BP](https://code.claude.com/docs/en/best-practices).
- Failure mode of unattended runs: "it spent the whole night building on the wrong assumption" — [BP](https://code.claude.com/docs/en/best-practices).
- Review efficiently by demanding evidence (commands and output, screenshots): "reading the output is faster than rerunning the check yourself. For a session you weren't watching, it's also the only evidence you have" — [BP](https://code.claude.com/docs/en/best-practices).
- Practitioners quoted by Anthropic: deny the most dangerous commands outright; stop the agent messaging other people; switch to manual/accept-edits for production infrastructure and live API calls; agents work best unattended "where an evaluation metric signals whether they are improving"; "Ultimately, you're still responsible for what happens". Claude works about 9x longer between interruptions under auto mode — [AMP](https://claude.com/blog/auto-mode-in-production).
- Model-level guidance: local reversible actions are encouraged; ask before destructive, hard-to-reverse or externally visible actions; "don't bypass safety checks (e.g. --no-verify) or discard unfamiliar files that may be in-progress work" — [PROMPT](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices).
- Agent-teams caveat: "Letting a team run unattended for too long increases the risk of wasted effort" — [AT](https://code.claude.com/docs/en/agent-teams).

### Inferences
- Because auto mode permits pushes to the default branch by default, a project where pushing to the default branch triggers a release should add an `ask` or `deny` rule for `git push` to that branch and server-side branch protection; a chat instruction alone is not durable.
- Reasonable autonomy tiers for this project: auto mode for feature work inside the repo with tests; manual review for schema/data migrations, sync and money logic, signing keys and store uploads; no unattended runs touching release pipelines.
- The red-team result concerns a deliberately adversarial agent; for an honest solo workflow the more relevant number is the 17% miss rate on overeager actions, which argues for deny rules on the few irreversible operations and for git as the undo mechanism.
- Native-Windows sandbox coverage looks weaker than on macOS/Linux/WSL2 (see Gaps), so on Windows 11 the practical containment is deny rules, worktrees, git, and optionally WSL2 or cloud sessions.

### Gaps
- Sandbox on native Windows: BP lists macOS, Linux and WSL2 only; the relayed PM summary mentions Windows in a truncated sandbox passage. Not resolved; check the sandboxing docs page.
- Whether auto mode is the default starting mode in the Desktop app (as opposed to terminal and VS Code) was not established; PM only describes a per-folder mode selector.
- RT gives no user-facing recommendations; the defence-in-depth conclusion is inference.
- PM notes a change from 2027-02-16 where "permission prompts can replace the auto mode classifier's review" in some sessions (cloud providers, gateways); scope for subscription users was not read.

## 7. Where does recent guidance contradict older habits?

### Takeaway
Anthropic now publishes an explicit list of retired advice: aggressive context rationing, ALL-CAPS emphasis, subagents as a context shield or quality booster, "think hard" keywords, "keep going" nagging, and architecture descriptions in CLAUDE.md. The replacements are effort level, hooks/deny rules, a runnable check, and shorter instruction files.

### Cited Findings
- The docs table "What you can stop doing": "Every one of these was good advice when it was written. Most were workarounds for something the model couldn't reliably do yet" — [BP](https://code.claude.com/docs/en/best-practices). Rows:
  - "The context window is your main constraint, manage it aggressively" → 1M window and automatic compaction make running out rare; `/clear` between tasks remains worthwhile.
  - "Add IMPORTANT or ALL CAPS" → "Current ones follow a plainly worded line, and piling on emphasis mostly makes Claude over-apply the rule"; make it a hook or shorten the file. (Reverses [OLD](https://www.anthropic.com/research/claude-code-best-practices), which recommended "IMPORTANT"/"YOU MUST".)
  - "Use subagents to protect your context window" → still good for parallel work, noisy output and independent review, at extra token cost.
  - "Delegate to a subagent for a better answer" → "doesn't make the answer any better. A fresh reviewer does help, because it hasn't seen your reasoning".
  - "`think hard`, `think harder`, `be thorough`" → "Effort is the control for that... `ultrathink` still works" for a single turn. (Reverses [OLD](https://www.anthropic.com/research/claude-code-best-practices), which tied the word "think" to extended thinking.)
  - "Tell Claude to keep going, loop until done, don't be lazy" → models continue on their own; give a check, or `/goal`/`Stop` hook for unattended runs.
  - "Describe your architecture and file layout in `CLAUDE.md`" → "Claude reads the repo itself. Only write down what isn't in there." (Contrast TEAMS 2025: "Write detailed Claude.md files".)
- Meta-rule: "If any other advice on this page ever starts to feel like busywork, that's probably a sign it belongs in this table too" — [BP](https://code.claude.com/docs/en/best-practices).
- Prompt migration: soften "CRITICAL: You MUST"; reduce anti-laziness and "if in doubt use the tool" prompting because newer models over-trigger; "Prefer general instructions over prescriptive steps"; prefill no longer supported; fixed thinking budgets replaced by adaptive thinking plus effort — [PROMPT](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices).
- Harness scaffolding: context resets (needed for Sonnet 4.5 "context anxiety") became "dead weight" with Opus 4.5; sprint decomposition removed with Opus 4.6 — [HCI](https://claude.com/blog/harnessing-claudes-intelligence), [HD](https://www.anthropic.com/engineering/harness-design-long-running-apps). This supersedes the mandatory per-feature fresh-context loop of [EH](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents).
- Permissions: "Safe YOLO" (`--dangerously-skip-permissions` in a container) and hand-built allowlists were the 2025 options — [OLD](https://www.anthropic.com/research/claude-code-best-practices); auto mode is now the default middle path — [BP](https://code.claude.com/docs/en/best-practices).
- "Ralph loop" style re-prompting is described as scaffolding that "becomes less necessary as models improve"; native `/loop` and `/goal` exist — [LRC](https://www.anthropic.com/research/long-running-claude). The support article labels the community ralph-wiggum plugin as not Anthropic-sanctioned — [TIPS](https://support.claude.com/en/articles/14554000-claude-code-power-user-tips).
- Still valid and re-stated in 2026: verification as the top practice; specific prompts; screenshots/files as context; course-correct early; `/clear` between tasks; worktrees for parallel sessions; fresh-context reviewer; commit often — [BP](https://code.claude.com/docs/en/best-practices), [TIPS](https://support.claude.com/en/articles/14554000-claude-code-power-user-tips).
- Internal tension in current first-party material: BP says medium effort suffices for everyday work and `max` overthinks, while TIPS says the team uses xhigh for complex coding; BP says keep CLAUDE.md minimal, while TIPS says add a rule after each mistake — [BP](https://code.claude.com/docs/en/best-practices), [TIPS](https://support.claude.com/en/articles/14554000-claude-code-power-user-tips).

### Inferences
- Any existing personal or project instruction files written in 2025 style (capitalised rules, "think hard", architecture dumps, "never stop until done") should be audited; `/doctor prompt-audit` is the first-party tool for that.
- The stable core across 2025–2026 is small: clear goal and done-condition, a runnable check with evidence, external state in files and git, fresh-context review, human sign-off on the irreversible. Everything else should be treated as model-version-dependent and re-tested at each model upgrade.
- Third-party "prompt scaffolding" recipes (role-play preambles, long step scripts, forced loops) conflict with current first-party guidance and should not be imported without testing.

### Gaps
- No third-party practitioner write-ups were used; none were needed to fill gaps, so nothing in these notes is third-party.
- The "What you can stop doing" table is undated; when each row was added is not visible.
- Model-specific differences for Opus 5.6 (effort calibration, progress updates, long agent tasks) are on a separate page not read here by design.
