# Agent-ready documentation for a greenfield project built with Claude Code (as of December 2026)

Research date: 2026-12-23. Anthropic pages were fetched live on that date; where a page is a living doc (code.claude.com, platform.claude.com) the content reflects the December 2026 version. "First-party" = Anthropic. Everything else is labelled third-party with its author. Quotes taken from pages I read in full are verbatim; quotes from Anthropic engineering articles came through a fetch-and-extract step and should be treated as near-verbatim.

Source keys used below:

- [H1] Anthropic, "Effective harnesses for long-running agents", Justin Young, 26 Nov 2025 — https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents
- [H2] Anthropic, "Harness design for long-running application development", Prithvi Rajasekaran, 24 Mar 2026 — https://www.anthropic.com/engineering/harness-design-long-running-apps
- [CE] Anthropic, "Effective context engineering for AI agents", 29 Sep 2025 — https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents
- [SKB] Anthropic, "Equipping agents for the real world with Agent Skills", 16 Oct 2025 — https://www.anthropic.com/engineering/equipping-agents-for-the-real-world-with-agent-skills
- [SKP] Anthropic docs, "Skill authoring best practices" — https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices
- [BP] Claude Code docs, "Best practices for Claude Code" — https://code.claude.com/docs/en/best-practices
- [MEM] Claude Code docs, "How Claude remembers your project" — https://code.claude.com/docs/en/memory
- [FO] Claude Code docs, "Extend Claude Code" — https://code.claude.com/docs/en/features-overview
- [STEER] Anthropic blog, "Steering Claude Code: when to use CLAUDE.md, skills, hooks, and subagents", 18 Jun 2026 — https://claude.com/blog/steering-claude-code-skills-hooks-rules-subagents-and-more
- [PR] Anthropic docs, "Prompting best practices" — https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices
- [CC] Anthropic, "Building a C compiler with a team of parallel Claudes", Nicholas Carlini, 5 Feb 2026 — https://www.anthropic.com/engineering/building-c-compiler
- [ML] Anthropic docs, "Multilingual support" — https://platform.claude.com/docs/en/build-with-claude/multilingual-support

---

## 1. Spec-driven development with coding agents: the document set, feature-spec granularity, and "agent-ready" fields

### Takeaway
Anthropic does not prescribe a fixed document set; its consistent guidance is (a) write down only what the agent cannot get from the repo, (b) give every unit of work a written definition of done plus a check the agent can run, and (c) keep the product spec at the level of deliverables rather than detailed technical design. Third-party frameworks (Spec Kit, Kiro, BMAD) supply concrete per-feature templates (user stories, Given/When/Then acceptance criteria, numbered requirements, clarification markers), but independent review finds their full workflows heavy for small changes, so borrow the templates, not the ceremony.

### Cited Findings

**First-party (Anthropic)**

- The test for what to document: "Only write down what Claude can't find by reading the repo, or what it would otherwise spend time rediscovering every session." Examples of what cannot be found: "A decision your team made in a meeting", "A deploy process that lives in one person's head". — [BP](https://code.claude.com/docs/en/best-practices)
- Two-question filter before writing anything down for Claude: "Could it find this by reading the code?" and "Would it actually go and look?" — "If both are yes, leave it out." — [BP](https://code.claude.com/docs/en/best-practices)
- Spec-then-fresh-session is an explicit Anthropic workflow: have Claude interview you ("Interview me until you could write the spec, then write it to SPEC.md"), then "Once `SPEC.md` exists, start a fresh session to build from it, so the build begins with a clean context and a written definition of done. It's also the file you'll point the reviewer at later". — [BP](https://code.claude.com/docs/en/best-practices)
- The interview is expected to pin down scope boundaries explicitly: Claude asks about "per-user versus per-key limits, what happens to requests over the limit, what's out of scope." — [BP](https://code.claude.com/docs/en/best-practices)
- Every task needs a runnable check: "Claude stops when the work looks done. If it has nothing to run that tells it whether the work actually *is* done, 'looks done' is all it has to go on." Acceptable checks: a test file, a build's exit code, a linter, a script that diffs output against a fixture, a browser screenshot next to the mockup. — [BP](https://code.claude.com/docs/en/best-practices)
- A spec doubles as the review standard: "use a subagent to review the rate limiter diff against SPEC.md, check every requirement is implemented and the listed edge cases have tests, report gaps that affect correctness and skip style". Anthropic warns to keep "skip style" because "A reviewer that's asked to find problems will always find *something*." — [BP](https://code.claude.com/docs/en/best-practices)
- Scope must be stated in full because the agent under-builds by default: "Claude tends to read a request conservatively and build the smallest thing that satisfies it"; the example prompt lists "empty and error states, the save flow wired up, keyboard navigation, not just the layout". — [BP](https://code.claude.com/docs/en/best-practices)
- For unattended work the first question is "Does it know what done looks like? A goal condition, a spec file, or a failing test it has to turn green." — [BP](https://code.claude.com/docs/en/best-practices)
- Product spec altitude: in Anthropic's three-agent harness the planner expands a 1–4 sentence prompt into a full product spec and is told to stay on product context and high-level technical design rather than detailed implementation, because if granular technical details are wrong "the errors in the spec would cascade into the downstream implementation"; it is better to constrain agents on the deliverables and let them work out the path. — [H2](https://www.anthropic.com/engineering/harness-design-long-running-apps)
- Scale reference points from Anthropic's own runs: the initializer produced a feature list of over 200 features for a claude.ai clone [H1]; the planner produced "a 16-feature spec spread across ten sprints" for a game maker, and one sprint contract alone had 27 acceptance criteria [H2]. — [H1](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents); [H2](https://www.anthropic.com/engineering/harness-design-long-running-apps)
- "Sprint contract": before any code, the generator proposes what it will build and how success will be verified, an evaluator reviews it, and they iterate until agreed — "done" is fixed before implementation. — [H2](https://www.anthropic.com/engineering/harness-design-long-running-apps)
- Granularity, 2025 guidance: each coding session works on only one feature; Anthropic called this critical to stop the agent doing too much at once. — [H1](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)
- Granularity, 2026 update: with Opus 4.6 the author removed the sprint decomposition because the model could "natively handle the job without this sort of decomposition"; the planner stayed (without it "the generator under-scoped") and so did an evaluator pass. General lesson: "every component in a harness encodes an assumption about what the model can't do on its own", and those assumptions go stale. — [H2](https://www.anthropic.com/engineering/harness-design-long-running-apps)
- Self-assessment is unreliable: agents "tend to respond by confidently praising the work"; "Out of the box, Claude is a poor QA agent"; a separate, sceptically-tuned evaluator is "far more tractable" than making the builder self-critical. — [H2](https://www.anthropic.com/engineering/harness-design-long-running-apps)
- Feature-list entry format used by Anthropic: `category`, `description`, `steps` (end-to-end verification steps), `passes` (starts `false`). Example description: "New chat button creates a fresh conversation." — [H1](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)
- Anthropic's current docs list, among retired advice, "Describe your architecture and file layout in `CLAUDE.md`" — "Claude reads the repo itself. Only write down what isn't in there." — [BP](https://code.claude.com/docs/en/best-practices)
- Degrees of freedom: match specificity to fragility — "Narrow bridge with cliffs on both sides" needs exact instructions (example: database migrations); "Open field with no hazards" needs general direction. — [SKP](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices)
- Template pattern: give a literal template for output when structure must be strict ("ALWAYS use this exact template structure") or a default template when adaptation is useful. — [SKP](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices)

**Third-party frameworks (labelled)**

- GitHub Spec Kit (third-party, GitHub): workflow `/speckit.specify` → `/speckit.plan` → `/speckit.tasks`; per-feature folder `specs/NNN-feature-name/` holding `spec.md`, `plan.md`, `research.md`, `data-model.md`, `contracts/`, `quickstart.md`, `tasks.md`; project principles in `memory/constitution.md`; each spec gets a numbered branch (e.g. `003-chat-system`). — [spec-driven.md](https://github.com/github/spec-kit/blob/main/spec-driven.md)
- Spec Kit's spec template rules: "Focus on WHAT users need and WHY"; "Avoid HOW to implement (no tech stack, APIs, code structure)"; mark ambiguity with "[NEEDS CLARIFICATION: specific question]"; review checklist includes "No [NEEDS CLARIFICATION] markers remain". — [spec-driven.md](https://github.com/github/spec-kit/blob/main/spec-driven.md)
- Spec Kit spec template sections: User Scenarios & Testing (stories ranked P1/P2/P3, each with "Why this priority", an "Independent Test", and numbered Given/When/Then acceptance scenarios), Edge Cases, Functional Requirements numbered FR-001… ("System MUST …"), Key Entities (no implementation detail), Success Criteria numbered SC-001… (measurable), Assumptions (including what is out of scope for the first version). — [spec-template.md](https://github.com/github/spec-kit/blob/main/templates/spec-template.md)
- Spec Kit constitution articles include mandatory TDD ("This is NON-NEGOTIABLE"), "Maximum 3 projects for initial implementation", and "Use framework features directly rather than wrapping them". — [spec-driven.md](https://github.com/github/spec-kit/blob/main/spec-driven.md)
- AWS Kiro (third-party): a spec is three files — `requirements.md` (user stories + acceptance criteria; `bugfix.md` for bugs), `design.md` (architecture, sequence diagrams, component design, data flow, error handling, testing strategy), `tasks.md` (discrete trackable tasks with status). Phases: Requirements → Design → Tasks. — [Kiro specs](https://kiro.dev/docs/specs/)
- Kiro recommends many small specs: "We recommend creating multiple specs for different features for your project" rather than one for the whole codebase; store them in the repo "alongside the code they describe" (`.kiro/specs/<feature>/`). — [Kiro best practices](https://kiro.dev/docs/specs/best-practices/)
- BMAD Method (third-party, "Breakthrough Method for Agile Ai Driven Development", v7 at time of fetch): role-named agents produce briefs, specifications, architecture and tickets; it sizes itself to the work ("Small changes go straight to build"), with a fast lane and a full-depth lane; supports Claude Code via plugin. — [BMAD-METHOD](https://github.com/bmad-code-org/BMAD-METHOD)
- README-driven development (third-party, Tom Preston-Werner, 23 Aug 2010): write the README first; "Huge systems specified in minute detail end up being the WRONG systems specified in minute detail"; the README is a deliberate middle ground between no spec and waterfall. — [RDD](https://tom.preston-werner.com/2010/08/23/readme-driven-development.html)

**Independent critique (third-party, Birgitta Böckeler, martinfowler.com, 15 Oct 2025)**

- Three levels of SDD: spec-first (spec written first, used for the task), spec-anchored (spec kept and evolved for the life of the feature), spec-as-source (humans edit only the spec). Spec maintenance strategy is often "left vague or totally open". — [Böckeler](https://martinfowler.com/articles/exploring-gen-ai/sdd-3-tools.html)
- Distinguishes "memory bank" (rules/steering/constitution — applies to all sessions) from "specs" (apply only to tasks changing a given feature). — [Böckeler](https://martinfowler.com/articles/exploring-gen-ai/sdd-3-tools.html)
- Critique: Kiro on a small bug was "like using a sledgehammer to crack a nut" (4 user stories, 16 acceptance criteria); a Spec Kit spec folder had eight files that were "repetitive" and "tedious to review"; "I'd rather review code than all these markdown files"; the agent still ignored notes and duplicated existing classes, i.e. a false sense of control; she favours small iterative steps over "lots of up-front spec design". — [Böckeler](https://martinfowler.com/articles/exploring-gen-ai/sdd-3-tools.html)

**Conflicts to flag**

- Spec Kit generates up to seven-plus files per feature and an "immutable" constitution; Anthropic's guidance points the other way: smallest set of high-signal tokens [CE], product spec high-level [H2], instruction files are guidance not enforcement [MEM], simplest harness that works [H2]. — [spec-driven.md](https://github.com/github/spec-kit/blob/main/spec-driven.md); [H2](https://www.anthropic.com/engineering/harness-design-long-running-apps)
- Anthropic's Nov 2025 "one feature per session" [H1] is partly superseded by Mar 2026 "sprint construct removed with Opus 4.6" [H2] and the current docs' statement that the context window is no longer the main constraint [BP]. Decomposition is now justified by verifiability and reviewability, not by context limits. — [H1](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents); [H2](https://www.anthropic.com/engineering/harness-design-long-running-apps); [BP](https://code.claude.com/docs/en/best-practices)

### Inferences

- **Document set for this project (inference; trace in brackets).** Before the first build session: product brief; module map (18 modules); feature catalogue (~200 features, structured); constraints register; open-questions register; glossary; roadmap; quality-attribute/architecture-driver note (stack-neutral); CLAUDE.md; spec template; status file. Created during the build: ADRs (starting with the stack decisions), architecture overview, data model, sync design, per-slice feature specs written just-in-time, conventions/rules, runbooks-as-skills, progress log. [BP "what Claude can't see"; H2 "deliverables, not implementation"; H1 feature list + progress file; Nygard/MADR for decisions; Böckeler memory-bank vs spec split]
- **Do not write detailed architecture before the stack is chosen.** Anthropic's planner deliberately avoids granular technical detail because wrong details cascade [H2]; Spec Kit likewise bans tech stack from the spec [Spec Kit]. With the stack undecided, the pre-build architecture document should state drivers and constraints only (offline-first, sync, Arabic RTL, Android + Windows, money correctness, country constraints) and leave structure to ADRs.
- **Proposed docs tree (inference).**

```text
CLAUDE.md                         # <200 lines. Commands, invariants, session protocol, doc map (plain paths, no @imports)
README.md                         # human-facing intro, how to run
GLOSSARY.md                       # domain terms: English canonical term / Arabic UI term / code identifier / definition / avoid
docs/
  README.md                       # doc index: one line per file + "read this when ..."
  product/
    brief.md                      # who, problem, principles, non-goals (1-2 pages)
    modules.md                    # the 18 modules: one paragraph each, links to module files
    modules/<nn>-<module>.md      # durable business rules, entities, feature IDs for one module
    features.json                 # the ~200 features: id, module, phase, evidence grade, deps, slice, status
    constraints.md                # country-specific constraints as numbered decisions (C-01 ...)
    open-questions.md             # numbered open questions (Q-01 ...) with working assumption + validation plan
  architecture/
    drivers.md                    # quality attributes and hard constraints; stack-neutral; exists on day 0
    overview.md                   # C4 context + container view; written after stack ADRs
    data-model.md                 # entities, IDs, money and time types, sync metadata
    sync.md                       # offline/sync protocol and conflict rules
  decisions/
    README.md                     # index table: number, title, status, date
    NNNN-title-with-dashes.md     # one MADR-style ADR per decision
  roadmap/
    roadmap.md                    # phases -> milestones -> ordered slices; "next" pointer
  specs/
    _template.md
    S-NNN-<slice-name>.md         # one spec per vertical slice; lists the feature IDs it delivers
  progress/
    STATUS.md                     # current state in <60 lines: milestone, last verified slice, next slice, known breakage
    log.md                        # append-only session notes, newest first
.claude/
  rules/                          # path-scoped conventions once code exists (i18n/RTL, money, sync, tests)
  skills/                         # procedures: start-session, write-spec, close-slice, release
scripts/                          # init/verify scripts, next-slice selector, features.json validator
```

- **Unit of work = vertical slice, not single catalogue feature.** 200 catalogue features should map onto fewer slices (several small related features per slice), each slice shippable and independently testable (Spec Kit "Independent Test"; Kiro "multiple specs for different features"; H1 one feature per session; H2 a sprint with 27 criteria). A workable sizing rule (inference, no first-party number exists): one user-visible capability, roughly 5–25 verifiable acceptance checks, one branch/PR, reviewable against the spec in one reviewer pass.
- **Feature (slice) spec template (inference; each field traced).**

```markdown
# S-NNN <Slice name>
Status: draft | ready | in-progress | verified | superseded     Phase: 1|2|3     Milestone: M<n>
Delivers features: F-...-..., F-...-...        Depends on: S-..., ADR-..., C-...
Open questions touched: Q-.. (working assumption stated below)

## Goal            <!-- 2-3 sentences: who gets what, and why. [Spec Kit WHAT/WHY] -->
## In scope        <!-- bullet list of behaviours -->
## Out of scope    <!-- explicit non-goals. [BP interview: "what's out of scope"; Spec Kit Assumptions] -->
## User stories    <!-- As a <role> I can ..., each independently testable. [Spec Kit P1..; Kiro] -->
## Business rules  <!-- numbered BR-1..; "MUST" wording; money, tax, rounding, permissions. [Spec Kit FR-001] -->
## Data            <!-- entities/fields touched, in glossary terms; no schema code unless an ADR fixed it. [Spec Kit Key Entities] -->
## UI and states   <!-- screens, Arabic strings verbatim, RTL notes, empty/loading/error/offline states. [BP "empty and error states"] -->
## Edge cases      <!-- offline, conflict on sync, duplicates, partial payment, permission denied ... [Spec Kit Edge Cases] -->
## Acceptance checks  <!-- numbered AC-1..; Given/When/Then; each maps to a runnable test or a scripted manual step. [BP "pass or fail"; H1 steps; H2 sprint contract] -->
## Assumptions and clarifications  <!-- [NEEDS CLARIFICATION: ...] markers; none may remain when Status = ready. [Spec Kit] -->
## Definition of done  <!-- all AC pass with evidence (command + output / screenshot); catalogue + STATUS updated; docs touched; committed. [BP "ask Claude for evidence"; H1 clean state] -->
## As-built notes  <!-- filled at close: deviations from spec, follow-ups, promoted rules -->
```

- **Spec maintenance level (inference from Böckeler's taxonomy).** Treat slice specs as spec-first: they are frozen with an "As-built notes" section once verified. Treat module files, data model, glossary, constraints and ADRs as spec-anchored: durable rules discovered in a slice are promoted there. This prevents 100+ old slice specs from becoming a second, stale source of truth.
- **Use a reviewer that reads the spec, not the conversation** (BP reviewer subagent; H2 evaluator) as the standard closing step of each slice, since Anthropic states self-evaluation is the weak point.

### Gaps

- No Anthropic source gives a numeric size for a feature spec or for "what fits in one session"; the 5–25 acceptance-check range above is my inference from H2's 27-criteria sprint and Böckeler's 16-criteria example.
- I could not confirm from Kiro's own pages that its acceptance criteria use EARS notation by name; the pages fetched show only "WHEN [condition] THEN the system SHALL CONTINUE TO [existing behavior]" for bugfix specs, and Böckeler describes GIVEN/WHEN/THEN.
- BMAD's current README (v7) no longer lists the older PRD/epic/story-file artifact chain in the text I could retrieve; details of its document set are unverified.
- No first-party guidance found on a separate "test plan" document; Anthropic's material treats the runnable checks themselves as the test plan.
- No Anthropic guidance found in these sources on end-to-end verification tooling for native Android/Windows clients (the published examples use browser automation). How the agent will "test as a human user would" on the chosen stack is unresolved and should weigh on the stack decision.

---

## 2. Progressive disclosure: CLAUDE.md as an index, layering, file naming, size limits

### Takeaway
Anthropic's model is three layers: a small always-loaded file (under 200 lines) holding facts needed in every session plus pointers; on-demand layers (path-scoped rules, subdirectory CLAUDE.md, skills) that load when relevant; and ordinary files the agent reads just-in-time, discovered through descriptive names and one-level-deep links. `@` imports do not save context, so an index must reference deeper docs as plain paths.

### Cited Findings

- Context is finite and degrades with volume: "Context, therefore, must be treated as a finite resource with diminishing marginal returns"; the goal is "the smallest set of high-signal tokens that maximize the likelihood of your desired outcome." — [CE](https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents)
- Just-in-time retrieval: agents keep "lightweight identifiers (file paths, stored queries, web links, etc.)" and load data at runtime; progressive disclosure "allows agents to incrementally discover relevant context through exploration." — [CE](https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents)
- Names and structure are signals: "Folder hierarchies, naming conventions, and timestamps all provide important signals." — [CE](https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents)
- Claude Code's hybrid model: "CLAUDE.md files are naively dropped into context up front", while glob and grep let the agent "navigate its environment and retrieve files just-in-time." — [CE](https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents)
- Progressive disclosure is "the core design principle" of Skills: "Like a well-organized manual that starts with a table of contents, then specific chapters, and finally a detailed appendix"; level 1 metadata always loaded, level 2 SKILL.md when relevant, level 3+ linked files only when needed; bundled context is "effectively unbounded". — [SKB](https://www.anthropic.com/engineering/equipping-agents-for-the-real-world-with-agent-skills)
- CLAUDE.md size: "target under 200 lines per CLAUDE.md file. Longer files consume more context and reduce adherence." — [MEM](https://code.claude.com/docs/en/memory)
- CLAUDE.md as index: "Think of this file as giving Claude an overview of your codebase, or as an index"; "Keep CLAUDE.md under 200 lines, give it an owner, and review changes to it like code"; "Procedures belong in skills. CLAUDE.md is for facts Claude should hold all the time". — [STEER](https://claude.com/blog/steering-claude-code-skills-hooks-rules-subagents-and-more)
- "Rule of thumb: Keep CLAUDE.md under 200 lines. If it's growing, move reference content to skills or split into `.claude/rules/` files." — [FO](https://code.claude.com/docs/en/features-overview)
- Why short: CLAUDE.md is loaded into every session, "which means every line in it takes a little of Claude's attention on *every* task, whether it's relevant or not." — [BP](https://code.claude.com/docs/en/best-practices)
- What belongs in CLAUDE.md: how to confirm work (exact test/typecheck/lint commands, how to run one test file); places where the code is misleading; "Decisions that aren't in the repo"; "Anything you've had to correct twice already". — [BP](https://code.claude.com/docs/en/best-practices)
- Imports are not lazy: "Imports help you organize a long file but don't reduce its context cost, because imported files load together with the CLAUDE.md that imports them." Max import depth is four hops. — [MEM](https://code.claude.com/docs/en/memory)
- How to point without loading: "To mention a path in your CLAUDE.md without importing it, wrap it in backticks". On Windows import paths need forward slashes. — [MEM](https://code.claude.com/docs/en/memory)
- On-demand layers: path-scoped rules "only load into context when Claude works with matching files"; subdirectory CLAUDE.md files load "once Claude reads, writes, or edits another file in that subdirectory"; each rule file "should cover one topic, with a descriptive filename like `testing.md` or `api-design.md`". — [MEM](https://code.claude.com/docs/en/memory)
- Skills for sometimes-needed reference: "Put it in a skill if it's reference material Claude needs sometimes (API docs, style guides)"; descriptions load at session start, full content when used. Pattern: "CLAUDE.md says 'follow our API conventions,' a skill contains the full API style guide". — [FO](https://code.claude.com/docs/en/features-overview)
- SKILL.md body limit: "Keep the `SKILL.md` body under 500 lines for optimal performance. Split content into separate files when approaching this limit." — [SKP](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices)
- One level of indirection only: "Keep references one level deep from `SKILL.md`" because with nested references Claude "might use commands such as `head -100` to preview content rather than reading entire files, resulting in incomplete information." — [SKP](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices)
- Long reference files: "For reference files longer than 100 lines, include a table of contents at the top. This ensures Claude can see the full scope of available information even when previewing with partial reads." — [SKP](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices)
- Naming and organisation: "Name files descriptively: Use names that indicate content: `form_validation_rules.md`, not `doc2.md`"; "Organize for discovery: Structure directories by domain or feature" (good: `reference/finance.md`; bad: `docs/file1.md`); "Always use forward slashes in file paths, even on Windows". — [SKP](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices)
- Organise by domain so irrelevant context is not loaded: "When a user asks about sales metrics, Claude only needs to read sales-related schemas, not finance or marketing data." — [SKP](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices)
- Concision test for every paragraph: "Does Claude really need this explanation?" / "Does this paragraph justify its token cost?"; "Default assumption: Claude is already very smart". — [SKP](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices)
- Hard limits (December 2026 docs): Claude Code skips a CLAUDE.md over 4 MiB; `/status` warns from 40,000 characters per start-up file on a 200K window; on-demand files (subdirectory CLAUDE.md, path-scoped rules) are truncated at 40,000 characters (200K window) or 150,000 characters on later 1M-window models (200,000 on Opus 4.6 / Sonnet 4.6); auto memory loads only the first 200 lines or 25KB of `MEMORY.md`. — [MEM](https://code.claude.com/docs/en/memory)
- Compaction: "Project-root CLAUDE.md survives compaction: after `/compact`, Claude re-reads it from disk and re-injects it"; instructions given only in conversation do not persist. — [MEM](https://code.claude.com/docs/en/memory)
- Context window nuance for 2026: "Most current models have a 1M-token window and compaction happens on its own, so running out is rare", but "a focused context gets you better answers and costs less." — [BP](https://code.claude.com/docs/en/best-practices)
- HTML comments in CLAUDE.md are stripped before injection — usable for maintainer notes at no context cost. — [MEM](https://code.claude.com/docs/en/memory)
- Third-party parallel (Kiro steering): three always-included foundation files `product.md`, `tech.md`, `structure.md`; other steering files use inclusion modes `always`, `fileMatch`, `manual`, `auto`; best practices: one domain per file, clear names, explain the why, maintain "like code changes". — [Kiro steering](https://kiro.dev/docs/steering/)
- Third-party evidence on context files: an ETH Zurich study (Gloaguen et al., arXiv 2602.11988, v1 12 Feb 2026, v3 29 Sep 2026) found repository context files do not generally improve task success, raise inference cost by over 20%, that agents do follow the instructions in them, and that repository overviews are not helpful; it recommends using them for non-standard practices and evaluating before relying on them. — [arXiv 2602.11988](https://arxiv.org/abs/2602.11988)

**Conflicts to flag**

- Within Anthropic's own material: [BP] lists "Describe your architecture and file layout in CLAUDE.md" as advice to stop following, while [MEM] still lists "project architecture" as a CLAUDE.md use and [STEER] lists "directory layout, monorepo structure". The stricter [BP] position agrees with the ETH finding that overviews do not help. — [BP](https://code.claude.com/docs/en/best-practices); [MEM](https://code.claude.com/docs/en/memory); [STEER](https://claude.com/blog/steering-claude-code-skills-hooks-rules-subagents-and-more)
- agents.md recommends a "Project overview" section as standard content, which conflicts with the same [BP] guidance and the ETH result. — [agents.md](https://agents.md/)

### Inferences

- **Layer map for this project (inference).**

| Layer | Loads | Holds | Limit to respect |
| --- | --- | --- | --- |
| `CLAUDE.md` | every session, survives compaction | build/verify commands; 8–12 product invariants that code cannot reveal (offline-first, money type rule, Arabic UI/English code, never edit acceptance checks); session start/close protocol; a doc map of plain paths with "read when ..." | <200 lines [MEM] |
| `.claude/rules/*.md` with `paths:` | when matching files are read/edited | per-area conventions after code exists (i18n/RTL, money, sync, tests) | one topic per file [MEM] |
| `docs/specs/CLAUDE.md`, `docs/decisions/CLAUDE.md` | when Claude touches a file in that folder | how to write a spec / an ADR here (template pointer, status rules) | short |
| Skills | description always, body on use | procedures: start-session, write-spec, close-slice, doc-audit | body <500 lines [SKP] |
| `docs/**`, `GLOSSARY.md` | only when the agent opens them | everything else | TOC if >100 lines; one level of links from the index [SKP] |

- **CLAUDE.md "doc map" should be a pointer table, not `@` imports**, e.g. "`docs/product/constraints.md` — read before any slice touching pricing, tax, invoices, IDs". This follows directly from "imports ... don't reduce its context cost" [MEM] plus the "index" framing [STEER].
- **Keep links one hop from an index.** `CLAUDE.md` → `docs/README.md` (full index) is one hop too many for critical files; list the 8–10 most-used docs directly in CLAUDE.md and let `docs/README.md` cover the long tail (derived from "Keep references one level deep" [SKP]).
- **Split the product scope by module.** A single PRD covering 18 modules and 200 features would be loaded whole for every slice; per-module files mirror Anthropic's `reference/finance.md` vs `reference/sales.md` pattern, so a sales slice reads only `modules/..-sales.md` [SKP].
- **Suggested size targets for reference docs (inference; only the 200-line, 500-line and 100-line-TOC numbers are Anthropic's):** module file and slice spec ≤ ~300 lines; ADR ≤ 1–2 pages (Nygard); `STATUS.md` ≤ ~60 lines; anything longer gets a contents list at the top and is split by domain.
- **Because the 1M window makes "it won't fit" a weak argument, the real reasons to stay small are adherence, cost and review effort** [MEM; BP]. A giant PRD will fit, but it dilutes attention and is re-sent on every turn.

### Gaps

- Anthropic publishes no size guidance for ordinary project docs (specs, ADRs, PRDs) — only for CLAUDE.md, SKILL.md, MEMORY.md and on-demand instruction files.
- I did not verify the exact character budget for skill descriptions or how skills are re-injected after compaction ([STEER] mentions a shared budget without a figure); the Claude Code mechanics researcher should cover it.
- The ETH study measured issue-resolution tasks on existing repositories, not multi-session greenfield builds; its applicability to a greenfield project where the decisions exist nowhere else is untested.

---

## 3. State across sessions: initializer session, feature list, progress log, git checkpoints, anti-premature-completion rules

### Takeaway
Anthropic's tested recipe is: a distinct first session that builds the scaffolding (structured feature list with every item failing, a run/verify script, a progress file, an initial commit), then repeated sessions that each orient from files and git, verify the app still works, do a bounded piece of work, verify it end to end, update status, and commit in a mergeable state. Structured state goes in JSON, narrative notes in free text, history in git; the agent may flip a status flag but may not edit or delete the checks.

### Cited Findings

- Problem statement: each new session starts with no memory; compaction alone is insufficient; observed failures were one-shotting the whole app and running out of context mid-implementation, and later sessions seeing partial progress and declaring the job done. — [H1](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)
- Initializer vs coding sessions differ only in the first user prompt. The initializer writes the feature list, an `init.sh`, a progress file and an initial git commit; coding sessions make incremental progress and leave structured updates. — [H1](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)
- Feature list rules: all features start `"passes": false`; coding agents may only change the `passes` field; the prompt states "It is unacceptable to remove or edit tests because this could lead to missing or buggy functionality." — [H1](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents); same sentence in [PR](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices)
- JSON over Markdown for the feature list: the team chose JSON because the model is less likely to inappropriately change or overwrite JSON than Markdown. — [H1](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)
- Session start routine: (1) `pwd`; (2) read git log and progress file; (3) read the feature list and choose the highest-priority unfinished feature; (4) start the app via `init.sh` and run a basic end-to-end test to catch bugs left by the previous session before starting new work. — [H1](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)
- Session end: commit with descriptive messages and write a progress summary; "clean state" means code fit to merge to main — no major bugs, orderly, documented — so the next session need not clean up first. — [H1](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)
- Failure-mode table: declaring victory too early → structured feature list + one feature at a time; environment left broken/undocumented → git repo + progress notes, start by reading them and testing basics, end with commit + update; features marked done prematurely → self-verify and mark passing only after careful testing; time wasted working out how to run the app → `init.sh`. — [H1](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)
- Verification must be end-to-end: Claude ran unit tests or `curl` but missed end-to-end failures until explicitly told to test "as a human user would" with browser automation. — [H1](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)
- Current prompting docs restate the recipe: "Use a different prompt for the very first context window" (set up tests and setup scripts, then "iterate on a todo-list"); "Have the model write tests in a structured format ... (for example, `tests.json`)"; "Set up convenience tools ... (for example, `init.sh`)". — [PR](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices)
- Fresh window vs compaction: "consider starting with a brand new context window rather than using compaction. Claude's latest models are extremely effective at discovering state from the local filesystem"; be prescriptive: "Review progress.txt, tests.json, and the git logs." / "Manually run through a fundamental integration test before moving on to implementing new features." — [PR](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices)
- State formats: "Use structured formats for state data ... use JSON or other structured formats to make schema requirements explicit"; "Use unstructured text for progress notes"; "Use git for state tracking: Git provides a log of what's been done and checkpoints that can be restored"; "Emphasize incremental progress". — [PR](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices)
- Example state files in the docs: `tests.json` with `{ "id", "name", "status": "passing" | "failing" | "not_started" }` plus totals; `progress.txt` with per-session bullets, a "Next:" line and a reminder not to remove tests. — [PR](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices)
- Structured note-taking is a named context-engineering technique: the agent "regularly writes notes persisted to memory outside of the context window" (to-do list, `NOTES.md`). — [CE](https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents)
- Handoff artifacts: a context reset "provides a clean slate, at the cost of the handoff artifact having enough state"; agents in the harness communicated through files. — [H2](https://www.anthropic.com/engineering/harness-design-long-running-apps)
- C-compiler project (about 2,000 sessions): every session starts in a fresh container, so agents were told to "maintain extensive READMEs and progress files"; they "maintain a running doc of failed approaches and remaining tasks"; tasks were claimed by writing a file to `current_tasks/`; the verifier must be nearly perfect because Claude will solve whatever the checker rewards; harness output should be a few lines with details in log files and greppable `ERROR` lines; new work "often broke existing functionality". — [CC](https://www.anthropic.com/engineering/building-c-compiler)
- Evidence over assertion: "ask Claude for *evidence*: the command it ran and its output, or the screenshot. 'All tests pass' on its own tells you very little". — [BP](https://code.claude.com/docs/en/best-practices)
- Hard rules need enforcement, not prose: "`CLAUDE.md` is for guidelines, and Claude is allowed to decide a guideline doesn't apply"; a `PreToolUse` hook that exits 2 blocks edits to protected paths; a `Stop` hook can refuse to end the turn until a check passes; "a hook is for a rule with *zero* exceptions". — [BP](https://code.claude.com/docs/en/best-practices)
- Guard against gaming checks: the prompting guide includes a sample instruction telling Claude not to hard-code values or write solutions that only work for the specific test cases. — [PR](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices)
- Auto memory is not a project state store: it lives outside the repo at `~/.claude/projects/<project>/memory/`, Claude decides what to save, and it skips "anything it can derive from the codebase". — [MEM](https://code.claude.com/docs/en/memory)
- Third-party contrast: Kiro and Spec Kit track progress in Markdown `tasks.md` checklists (Kiro updates task status in the file; Spec Kit marks parallelisable tasks `[P]`). — [Kiro specs](https://kiro.dev/docs/specs/); [spec-driven.md](https://github.com/github/spec-kit/blob/main/spec-driven.md)

### Inferences

- **This project already has what Anthropic's initializer had to invent** — an approved list of ~200 features. The equivalent of the initializer session is a "session 0" that converts the approved scope into `features.json`, writes the verify/run script once a stack exists, creates `STATUS.md` and `log.md`, and commits. It must not expand or reinterpret scope.
- **Progress-tracking format (inference; traced to H1/PR).** Three artefacts with different write rules:

```jsonc
// docs/product/features.json  -- structured state; one object per catalogue feature
{
  "id": "F-INV-014",
  "module": "inventory",
  "title": "Receive stock by scanning IMEI",
  "phase": 1,
  "evidence": "A",                    // evidence grade from the approved scope, never changed by the agent
  "depends_on": ["F-INV-001"],
  "blocked_by": [],                   // open-question IDs (Q-..) that must be answered first
  "slice": "S-021",                   // null until a slice spec claims it
  "status": "not_started",            // not_started | specified | in_progress | implemented | verified | deferred
  "verified": { "commit": null, "date": null, "evidence": null }
}
```

```markdown
<!-- docs/progress/STATUS.md -- overwritten each session; the first file a session reads -->
Milestone: M2 Sales core        Last verified slice: S-020 (commit abc1234)
Now: S-021 Receive stock by IMEI -- in progress (AC-1..4 pass, AC-5..7 open)
Next: S-022, S-023 (see docs/roadmap/roadmap.md)
Known breakage: none            Blocked on human: Q-07 (invoice numbering reset rule)
How to verify the build: `scripts/verify`   How to run: `scripts/dev`
```

```markdown
<!-- docs/progress/log.md -- append-only, newest first, 5-10 lines per session -->
## 2027-01-14 S-021 (session 2)
Done: ...   Verified by: `scripts/verify inventory` -> 42 passed (output in commit message)
Tried and rejected: ...   Decisions: ADR-0012   Next: AC-5 offline duplicate IMEI
```

- **Write rules (inference from H1 "only change `passes`" and BP enforcement guidance).** (1) In a coding session the agent may change only `status` and `verified` in `features.json`; `id`, `title`, `phase`, `evidence`, `depends_on` change only in a session the human started for that purpose. (2) `status: verified` requires every acceptance check of the slice to have been run in this session with evidence recorded. (3) Acceptance tests and the "Acceptance checks" section of a `ready` spec are read-only during implementation; if a check is wrong the agent stops and records it under "Assumptions and clarifications". (4) Rules 1 and 3 are candidates for a `PreToolUse` hook or deny rule rather than a CLAUDE.md sentence, because Anthropic says prose rules are followed "almost every time", not always. (5) A JSON-schema validation script run by the verify step catches malformed or out-of-policy edits.
- **Markdown vs JSON.** Anthropic's own evidence favours JSON for pass/fail state; Markdown checklists remain fine for the short-lived task list inside one slice. With 200 entries, add a small script (`scripts/next-slice`, `scripts/feature-stats`) so the agent queries the catalogue instead of reading it whole — consistent with "Prefer scripts for deterministic operations" [SKP] and "print only a few lines" [CC].
- **Whether steps live in the catalogue or the spec.** Anthropic's list carried verification `steps` per feature because it had no separate specs. Here, keep acceptance checks in the slice spec and in test code, and keep the catalogue lean, to avoid the same fact in two files [MEM: contradictory instructions are resolved arbitrarily].
- **Session protocol to put in CLAUDE.md or a `start-session` skill (inference from H1 routine):** read `STATUS.md` and `git log -15`; run the verify script before new work; open only the current slice spec plus the docs it links; implement; run acceptance checks and capture evidence; reviewer pass against the spec; update `features.json`, `STATUS.md`, `log.md` and any touched docs; commit on a branch; stop in a mergeable state.
- **A regression gate matters more as the app grows** — the C-compiler report that new features "often broke existing functionality" argues for running the whole acceptance suite, not only the current slice's checks, before marking anything verified.

### Gaps

- Anthropic's experiments were autonomous loops on web apps; no first-party account exists of this recipe for a human-supervised solo project across months, or for mobile/desktop clients.
- No first-party statement on where the progress file should live or how long it may grow; the "append-only log + short overwritten status file" split is my inference to keep the always-read file small.
- I found no Anthropic guidance on JSON vs YAML vs CSV specifically ("JSON or other structured formats" is the only wording).

---

## 4. Decision records, and open questions / assumptions awaiting validation

### Takeaway
Use small numbered ADRs (Nygard's five sections or MADR 4.0.0) in `docs/decisions/`, immutable once accepted and superseded rather than edited — this is exactly the "decision made in a meeting" that Anthropic says the agent cannot see. No first-party guidance exists for open-question registers; the closest established devices are Spec Kit's `[NEEDS CLARIFICATION]` markers and explicit Assumptions sections plus ADR status `proposed`.

### Cited Findings

- Why decisions must be written: information "that was never in the repo", e.g. "A decision your team made in a meeting", is what Claude cannot find; CLAUDE.md should hold "Decisions that aren't in the repo: which error helper the team settled on, how deploys work, what needs a migration review". — [BP](https://code.claude.com/docs/en/best-practices)
- Nygard ADR (third-party, Michael Nygard, 15 Nov 2011): sections Title, Context (forces at play, value-neutral), Decision ("We will …", active voice), Status (proposed / accepted / deprecated / superseded with reference), Consequences ("All consequences should be listed here, not just the 'positive' ones"); "The whole document should be one or two pages long"; stored in the repo as `doc/arch/adr-NNN.md`; numbered sequentially, "Numbers will not be reused"; "If a decision is reversed, we will keep the old one around, but mark it as superseded." — [Nygard](https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions)
- The problem ADRs solve: a newcomer facing an unexplained decision can only "Blindly accept the decision" or "Blindly change it". — [Nygard](https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions)
- Scope of "architecturally significant": decisions that affect "the structure, non-functional characteristics, dependencies, interfaces, or construction techniques." — [Nygard](https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions)
- On document size: "Large documents are never kept up to date. Small, modular documents have at least a chance at being updated." — [Nygard](https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions)
- MADR 4.0.0 (third-party, released 2024-09-17): required sections Context and Problem Statement, Considered Options, Decision Outcome ("Chosen option: ..., because ..."); optional Decision Drivers, Consequences (Good/Bad), Confirmation (how compliance will be verified), Pros and Cons of the Options, More Information (incl. revisit criteria); optional front matter status/date/decision-makers/consulted/informed; statuses proposed, rejected, accepted, deprecated, superseded by ADR-NNNN; directory `docs/decisions`; filename `NNNN-title-with-dashes.md`; optional category subfolders with per-category numbering; "minimal" and "bare" template variants exist. — [MADR](https://adr.github.io/madr/)
- Agent-oriented ADR threshold (third-party, aihero.dev `/domain-modeling` skill, page updated 2026-08-24): records in `docs/adr/`, one decision per record in one to three sentences of context, choice and reason; write one only when the decision is hard to reverse, surprising without context, and the result of a real trade-off. — [aihero](https://www.aihero.dev/skills-domain-modeling)
- Clarification markers (third-party, Spec Kit): unresolved points are written inline as "[NEEDS CLARIFICATION: specific question]", and a spec is not ready while any remain; the template has an explicit Assumptions section. — [spec-driven.md](https://github.com/github/spec-kit/blob/main/spec-driven.md); [spec-template.md](https://github.com/github/spec-kit/blob/main/templates/spec-template.md)
- Anthropic's equivalent for eliciting unknowns is the interview: Claude asks multiple-choice questions "about the parts you haven't pinned down" until the answers add up to a spec. — [BP](https://code.claude.com/docs/en/best-practices)
- Risk of unrecorded assumptions in unattended work: "you find out the next morning that it spent the whole night building on the wrong assumption." — [BP](https://code.claude.com/docs/en/best-practices)
- Avoid presenting undecided options to the agent as equals: "Don't present multiple approaches unless necessary" — provide a default with an escape hatch. — [SKP](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices)
- Contradictions are resolved arbitrarily: "if two instructions contradict each other, Claude may pick one arbitrarily." — [MEM](https://code.claude.com/docs/en/memory)
- Limitation noted by the aihero skill author: the agent cross-references only code, glossary and ADRs, so debates settled elsewhere (e.g. an issue tracker) can resurface. — [aihero](https://www.aihero.dev/skills-domain-modeling)

### Inferences

- **Three registers, three statuses (inference).**
  - `docs/decisions/NNNN-*.md` — technology and design decisions. MADR-minimal plus two fields that matter for agents: **Confirmation** (the check that proves the code complies — MADR optional section) and **Revisit when** (the condition under which reopening is legitimate — MADR "More Information"). Accepted ADRs are never edited; a change is a new ADR that supersedes.
  - `docs/product/constraints.md` — the country-specific constraints, each as a numbered, already-accepted decision (`C-07`: statement, reason, effect on design, features affected). They are product facts, not options, so they do not need the "considered options" apparatus of an ADR.
  - `docs/product/open-questions.md` — numbered `Q-NN` entries awaiting field validation.
- **Anti-relitigation rule for CLAUDE.md (inference from Nygard's "blind reversal" and MEM's guidance-not-enforcement):** "Accepted ADRs and constraints are binding. If one blocks the task or looks wrong, stop and propose a superseding ADR; do not work around it." Listing the ADR index path in CLAUDE.md makes the rule actionable.
- **Open-question entry format (inference; combines Spec Kit markers, MADR status, SKP "default with escape hatch").**

```markdown
### Q-07 Invoice numbering: does the sequence reset per fiscal year?
Status: open | answered (-> ADR-0019 / C-12) | dropped
Why it matters: affects F-SAL-003, F-REP-011; data model of `invoice.number`
Working assumption (build on this): single continuous sequence per shop
Design guard: numbering policy isolated behind one function; no report depends on reset
Validation: ask 3 shop owners during field visit; owner: human; needed before: Phase 1 release
Blocking: no        <!-- yes = slices listing this Q may not start -->
```

- **Rule for the agent: neither block nor decide.** A non-blocking question carries a human-approved working assumption and a design guard that keeps the choice cheap to reverse; the agent builds on the assumption, cites `Q-NN` in the spec and in a code comment at the isolation point, and never changes the question's status. A blocking question keeps its features out of the "next" queue via `blocked_by` in `features.json`. Only the human moves a question to `answered`, which produces an ADR or constraint. (No source prescribes this; it is a synthesis.)
- **Stack selection is the first ADR batch.** Because the stack is undecided, the first build sessions should be decision spikes whose only deliverables are ADRs (client framework for Android + Windows, local store, sync approach, server, money and ID types, i18n/RTL approach, test and verification tooling), each with Considered Options and a Confirmation check. Agent-verifiability of the UI on each platform should be an explicit decision driver given H1's finding on end-to-end testing.
- **Keep the evidence grade as data, not prose.** The per-feature evidence grade belongs in `features.json`; a low grade is a reason to prefer thin, reversible implementations and to link a `Q-NN`.

### Gaps

- No Anthropic source addresses ADR format, open-question registers or assumption tracking by name; everything first-party here is the general "write down decisions that aren't in the repo" principle.
- No empirical evidence found on whether ADRs actually stop coding agents from re-litigating decisions; the claim rests on practitioner reasoning.
- I did not read MADR's "minimal"/"bare" template bodies, only their existence.

---

## 5. Roadmap and phasing: picking the next unit of work, vertical slices vs horizontal layers, sequencing foundations

### Takeaway
Anthropic's harness work selects "the highest-priority unfinished feature" from a structured list and verifies each one end to end as a user would, which presupposes user-visible, independently testable units; third-party practitioners state the rule explicitly as vertical slices / tracer bullets, because agents default to generating whole horizontal layers that have never run together. Foundations should therefore arrive as the thinnest end-to-end slice that proves the architecture, then widen only as features demand.

### Cited Findings

- Selection rule: each session reads the feature list and picks the highest-priority unfinished feature; one feature at a time. — [H1](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)
- Features are phrased as user-observable behaviour with end-to-end steps (e.g. "New chat button creates a fresh conversation."), tested "as a human user would". — [H1](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)
- The planner's product spec was organised as features spread across sprints ("a 16-feature spec spread across ten sprints"), with user stories and a data model, and stayed at deliverable level. — [H2](https://www.anthropic.com/engineering/harness-design-long-running-apps)
- Incremental progress: Claude "maintains orientation across extended sessions by focusing on incremental progress, making steady advances on a few things at a time rather than attempting everything at once." — [PR](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices)
- Before new work, re-verify the baseline: "Manually run through a fundamental integration test before moving on to implementing new features." — [PR](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices)
- Time-sensitive statements do not belong in standing instructions: "Don't include information that will become outdated"; keep superseded material in a collapsed "Old patterns" section. — [SKP](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices)
- Over-engineering risk: Opus 4.5/4.6 "have a tendency to overengineer by creating extra files, adding unnecessary abstractions, or building in flexibility that wasn't requested." — [PR](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices)
- Prioritised, independently testable stories (third-party, Spec Kit): stories ranked P1/P2/P3, each with "Why this priority" and an "Independent Test" — "Can be fully tested by [specific action] and delivers [specific value]". — [spec-template.md](https://github.com/github/spec-kit/blob/main/templates/spec-template.md)
- Dependency-aware task execution (third-party, Kiro): Kiro builds a dependency graph of tasks and runs independent ones concurrently in waves; a parent task completes only when required sub-tasks are complete. — [Kiro specs](https://kiro.dev/docs/specs/)
- Vertical slices for agents (third-party, Dan Vega, 18 Mar 2026): agents produce "horizontal generation at machine speed", leaving "10,000 lines of code that have never actually run together"; a tracer bullet is "the thinnest possible slice of functionality that touches every layer of your architecture"; write stories "around vertical slices, not layers" (e.g. "as a user, I can create a todo and see it in my list"); organise the task list by story; run each slice, then commit it as a known-good baseline. — [Dan Vega](https://www.danvega.dev/blog/stop-letting-ai-build-horizontally)
- Vertical slices in greenfield planning (third-party, John Miller, CODE Magazine, 31 Mar 2026): "A vertical slice is a narrow, end-to-end feature that delivers user value"; the implementation plan is a "slice-oriented execution roadmap with dependencies and ordering guidance"; "Build bottom-up (no-dependency slices first) so each new slice can be integrated and tested immediately." — [CODE Magazine](https://codemag.com/Blog/AIPractitioner/AIAGSD6)
- Spec Kit's simplicity gates (third-party): "Maximum 3 projects for initial implementation"; "Use framework features directly rather than wrapping them." — [spec-driven.md](https://github.com/github/spec-kit/blob/main/spec-driven.md)
- Architecture view to accompany a roadmap (third-party, C4 model, Simon Brown): four diagram levels — system context, container, component, code; "you don't need to use all 4 levels of diagram; only those that add value"; "the system context and container diagrams are sufficient for most software development teams"; supporting diagrams: system landscape, dynamic, deployment; notation- and tooling-independent. — [C4 diagrams](https://c4model.com/diagrams); [c4model.com](https://c4model.com/)

### Inferences

- **Roadmap shape (inference).** `docs/roadmap/roadmap.md` = phases (the three approved release phases) → milestones → an ordered list of slices, each line carrying `S-NNN`, name, feature IDs, dependencies and status mirror. The machine-readable truth for "what is next" is `features.json` (`phase`, `depends_on`, `blocked_by`, `status`); the roadmap adds the human-decided order and rationale. The agent's selection rule: the first slice in roadmap order whose dependencies are verified and which has no blocking `Q-NN`.
- **Do not put the roadmap or current phase in CLAUDE.md** — it is time-sensitive [SKP]; CLAUDE.md points to `STATUS.md` and the roadmap instead.
- **Sequencing foundations for this product (inference; vertical-slice sources are third-party, the "thin first" bias also follows from H2 and PR's over-engineering warning).**
  1. M0a — decision spikes → stack ADRs (no product code kept unless an ADR says so).
  2. M0b — walking skeleton: one trivial entity created on the Android client in an Arabic RTL screen, saved locally while offline, synced to the server, visible on the Windows client, behind sign-in, with one money amount stored and displayed using the chosen money type, exercised by an automated end-to-end check. This single slice forces data-model identity rules, sync, auth, i18n/RTL and money handling to exist in their thinnest form and be proven together.
  3. M0c — the harness around it: `scripts/verify`, acceptance-test layout, CI, hooks protecting acceptance checks and `features.json`.
  4. M1+ — Phase 1 feature slices in dependency order; each foundation (sync conflict rules, permissions, receipt printing, etc.) is widened by the first slice that needs it, with its rules promoted into `architecture/*.md` or an ADR.
- **Cross-cutting invariants are the exception to "thin first".** Things that are expensive to retrofit and invisible in any single feature — ID generation for offline sync, money representation and rounding, timestamps/time zone policy, soft-delete and audit fields, string externalisation and RTL layout rules — should be decided by ADR and enforced by a path-scoped rule plus a test before feature slices multiply. This is the "narrow bridge" case in Anthropic's degrees-of-freedom guidance [SKP].
- **Architecture overview = C4 context + container only**, written after the stack ADRs, as text-based diagrams in `architecture/overview.md`. Component-level structure is left to the code, consistent with [BP]'s "Claude reads the repo itself".

### Gaps

- Anthropic has no explicit statement on "vertical slices vs horizontal layers" or on sequencing foundations in the sources read; the recommendation rests on third-party practitioners plus Anthropic's end-to-end-verification and incrementalism findings.
- I found no agent-specific guidance on sequencing offline sync, RTL/i18n or money handling; the foundation list above is engineering judgement, not cited practice.
- The CODE Magazine article is internally inconsistent on ordering direction ("bottom-up" text vs a "top-to-bottom" diagram description) and does not define slice size per agent session.
- C4's site pages fetched did not state positions on diagrams-as-code tooling; I did not verify that.

---

## 6. Domain language: glossary / ubiquitous language, Arabic UI terms vs English identifiers, language of agent-facing docs

### Takeaway
Anthropic's guidance is to choose one term per concept and use it consistently, and to supply non-English text in its native script; it publishes nothing on bilingual glossaries or on which language agent-facing docs should use. Third-party agent practice puts a repo-root glossary (one canonical term, a short definition, an explicit list of synonyms to avoid) next to the ADRs and updates it at the moment a term is settled.

### Cited Findings

- Consistent terminology: "Choose one term and use it throughout" — bad practice is mixing "API endpoint," "URL," "API route," "path"; "Consistency helps Claude parse and follow instructions." — [SKP](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices)
- Domain knowledge the model lacks is what to write down: "Only add context Claude doesn't already have." — [SKP](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices)
- Reference material of this kind fits on-demand loading: skills are for "reference material Claude needs sometimes (API docs, style guides)"; "A skill might include your team's database schema and query patterns". — [FO](https://code.claude.com/docs/en/features-overview)
- Arabic capability: on Global-MMLU, Arabic scores as a share of the same model's English score are 99.6% (Claude Fable 5.2), 99.2% (Opus 5.6), 98.7% (Sonnet 5.6), 96.6% (Haiku 5.5); differences under about one percentage point are within noise. — [ML](https://platform.claude.com/docs/en/build-with-claude/multilingual-support)
- Multilingual practice: "Provide clear language context ... explicitly stating the input and output languages you want improves reliability"; "Use native scripts: Submit text in its native script rather than transliteration for optimal results"; "Consider cultural context: Effective communication often requires cultural and regional awareness beyond pure translation." — [ML](https://platform.claude.com/docs/en/build-with-claude/multilingual-support)
- Glossary skill for agents (third-party, aihero.dev `/domain-modeling`, updated 2026-08-24): the file is `GLOSSARY.md` at the repo root (named `CONTEXT.md` / `CONTEXT-MAP.md` before v1.3.0); each entry states what the term is in one or two sentences with rejected synonyms under `_Avoid_`; pick one canonical term; "It is a glossary and nothing else" (no implementation details, specs or notes); larger repos may use a `GLOSSARY-MAP.md` pointing to per-context glossaries; synonym control matters most at naming boundaries such as module names, table names, status enums and CLI commands; terms are written inline at the moment they are settled, not summarised at session end. — [aihero](https://www.aihero.dev/skills-domain-modeling)
- Kiro's always-loaded `product.md` "Defines your product's purpose, target users, key features, and business objectives" — i.e. product/domain context is treated as standing context in that tool (third-party). — [Kiro steering](https://kiro.dev/docs/steering/)

### Inferences

- **A glossary is high-value here because it is pure "what Claude can't see":** shop-floor Arabic trade terms (and their dialect variants), their exact meaning in this product, and the English identifier chosen for each exist nowhere in code or training data in the project-specific sense [BP test; SKP "only add context Claude doesn't already have"].
- **Bilingual glossary format (inference; extends the aihero pattern with the two extra columns this project needs).**

```markdown
## Installment sale
- Arabic UI term: بيع بالتقسيط        <!-- exact string shown to users; native script, never transliterated -->
- Code identifier: `InstallmentSale` (entity), `installment_sales` (table), i18n key prefix `sale.installment.*`
- Definition: A sale where the customer pays part now and the remainder in scheduled installments.
- Not the same as: Deferred payment (آجل) — single later payment, no schedule.
- Avoid: "credit sale", "layaway", "taqseet" (transliteration)
- Rules live in: docs/product/modules/04-sales.md#installments
```

- **Alignment mechanics (inference).** (1) English canonical term is the join key across glossary, specs, code identifiers and i18n keys. (2) The Arabic string in the glossary is the source for UI copy; specs quote Arabic strings verbatim. (3) One concept, one identifier — a new entity, table, enum value or i18n key prefix requires a glossary entry in the same commit. (4) A checkable invariant can back this up later (e.g. a script that lists i18n key prefixes or model names with no glossary entry), turning a convention into a pass/fail check in the spirit of [BP].
- **Loading (inference).** At roughly 100–200 terms the glossary will exceed what should sit in CLAUDE.md; keep it as `GLOSSARY.md` with a contents list at the top [SKP >100 lines rule], referenced from CLAUDE.md with a "read before naming anything or writing UI text" pointer, and split per module only if it becomes unwieldy.
- **Language of agent-facing docs: English, with Arabic embedded where it is the content** (inference; no first-party rule). Reasons: identifiers, tooling and ecosystem documentation are English, so English docs avoid a translation step between spec and code; the measured Arabic gap is small on current top models (≈0.4–1.3 points) but larger on small models used for cheap subagents (Haiku 5.5: 96.6%); mixing RTL and LTR text in Markdown tables and code blocks is error-prone for human review. State the language policy once in CLAUDE.md ("docs, code, commits in English; all user-visible text in Arabic; quote Arabic strings exactly as given") — this is the "explicitly stating the input and output languages" practice [ML].
- **Cultural/regional context** [ML] maps to the constraints register: number formats, currency, calendar, name order, receipt conventions belong in `constraints.md` / an i18n-RTL rule file, not in the glossary.

### Gaps

- I found no source — Anthropic or third-party — on keeping non-English UI terms aligned with English code identifiers in agent-built projects; the bilingual format above is entirely my synthesis.
- No Anthropic statement on whether CLAUDE.md, specs or skills should be written in English for a non-English product, and no benchmark comparing agent coding performance with Arabic vs English instructions; Global-MMLU is a knowledge benchmark, not a coding-agent one.
- No guidance found on Arabic dialect handling in UI copy or on bidirectional-text pitfalls in Markdown docs read by agents.
- The glossary naming convention is unsettled in the community (`CONTEXT.md` vs `GLOSSARY.md`); neither is recognised specially by Claude Code as far as these sources show.

---

## 7. Keeping docs truthful: update practices and anti-patterns

### Takeaway
Anthropic's maintenance loop is trigger-based: add an instruction when the same correction is needed twice, prune regularly, audit for stale or contradictory instructions with built-in tooling, and move anything that must always hold out of prose into a hook or test. For project docs, the durable rule from both Anthropic's agent experiments and the ADR tradition is small single-purpose files updated in the same change as the code, with one home per fact.

### Cited Findings

- Update triggers: add to CLAUDE.md when "Claude makes the same mistake a second time", "A code review catches something Claude should have known about this codebase", "You type the same correction or clarification into chat that you typed last session". — [MEM](https://code.claude.com/docs/en/memory)
- "A repeated mistake or a recurring review comment is a CLAUDE.md edit, not a one-off correction in chat." — [FO](https://code.claude.com/docs/en/features-overview)
- Persistence: instructions given only in conversation are lost at compaction; "Add conversation-only instructions to CLAUDE.md to make them persist." — [MEM](https://code.claude.com/docs/en/memory)
- The agent can maintain its own guidance: tell Claude "add this to CLAUDE.md"; auto memory separately records `feedback` ("corrections you give Claude and approaches you confirm") and `project` notes; skills should be iterated by asking Claude to capture "successful approaches and common mistakes into reusable context". — [MEM](https://code.claude.com/docs/en/memory); [SKB](https://www.anthropic.com/engineering/equipping-agents-for-the-real-world-with-agent-skills)
- Pruning: starting from `/init`, "the work is mostly removing lines"; `/doctor` "suggests cuts for anything Claude can already work out from the code" and "cuts content Claude can derive from the codebase, such as directory layouts, dependency lists, and architecture overviews, and keeps pitfalls, rationale, and conventions that differ from tool defaults." — [BP](https://code.claude.com/docs/en/best-practices); [MEM](https://code.claude.com/docs/en/memory)
- Periodic audit: "Review your CLAUDE.md files, nested CLAUDE.md files in subdirectories, and `.claude/rules/` periodically to remove outdated or conflicting instructions"; `/doctor prompt-audit` looks for "instructions written for older models, references to files or commands that don't exist, and files that contradict each other" (Claude Code v2.1.283+). — [MEM](https://code.claude.com/docs/en/memory)
- Ownership: "Keep CLAUDE.md under 200 lines, give it an owner, and review changes to it like code"; failure pattern in shared repos: "every team appends its own instructions and nothing gets deleted." — [STEER](https://claude.com/blog/steering-claude-code-skills-hooks-rules-subagents-and-more)
- Emphasis is not a fix: "If Claude keeps ignoring a line that *is* in `CLAUDE.md`, adding IMPORTANT probably won't fix it. Either the file has grown long enough that the line gets lost, or the line is a rule that can't have exceptions, in which case it belongs in a hook". — [BP](https://code.claude.com/docs/en/best-practices)
- Keep enforcement small too: "If you ever find yourself at forty of them, most are probably preferences that Claude could have weighed on its own." — [BP](https://code.claude.com/docs/en/best-practices)
- Start minimal and grow from observed failures: begin with a minimal prompt and add instructions based on failure modes [CE]; "Create evaluations BEFORE writing extensive documentation. This ensures your Skill solves real problems rather than documenting imagined ones." [SKP] — [CE](https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents); [SKP](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices)
- Observe how the agent uses docs: watch for "Ignored content: If Claude never accesses a bundled file, it might be unnecessary or poorly signaled" and "Overreliance on certain sections". — [SKP](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices)
- Handling history: avoid time-sensitive statements; keep superseded guidance in an "Old patterns" block. — [SKP](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices)
- Agents can keep docs current when told to: in the C-compiler project agents were instructed to maintain READMEs and progress files and one agent was dedicated to documentation. — [CC](https://www.anthropic.com/engineering/building-c-compiler)
- Harness components go stale as models improve: "every component in a harness encodes an assumption about what the model can't do on its own"; test by removing one component at a time. Anthropic's docs now carry a "What you can stop doing" table for the same reason. — [H2](https://www.anthropic.com/engineering/harness-design-long-running-apps); [BP](https://code.claude.com/docs/en/best-practices)
- Third-party: "Large documents are never kept up to date. Small, modular documents have at least a chance at being updated." (Nygard) — [Nygard](https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions)
- Third-party: Kiro — "Maintain regularly: Review steering during planning and architecture changes, and treat updates like code changes"; when requirements change, sync tasks so new tasks map to new requirements. — [Kiro steering](https://kiro.dev/docs/steering/); [Kiro best practices](https://kiro.dev/docs/specs/best-practices/)
- Third-party: AGENTS.md should be treated as "living documentation". — [agents.md](https://agents.md/)
- Third-party caution on LLM-written context: the ETH study's v1 abstract (per search summary) reported LLM-generated context files tended to hurt and developer-written ones to help slightly; the v3 abstract reports no general improvement from either kind and >20% extra cost. — [arXiv 2602.11988](https://arxiv.org/abs/2602.11988)

**Anti-patterns with sources**

- Bloated always-loaded file: "Longer files consume more context and reduce adherence." — [MEM](https://code.claude.com/docs/en/memory)
- Same fact in several places / contradictions: "Claude may pick one arbitrarily." — [MEM](https://code.claude.com/docs/en/memory)
- Documenting what the code already shows (architecture, file layout, dependency lists). — [BP](https://code.claude.com/docs/en/best-practices)
- Using `@` imports to "shrink" CLAUDE.md (they load anyway). — [MEM](https://code.claude.com/docs/en/memory)
- Deeply nested doc references that get partially read. — [SKP](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices)
- Offering several options instead of a default. — [SKP](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices)
- Speculative technical detail in the product spec that cascades into implementation. — [H2](https://www.anthropic.com/engineering/harness-design-long-running-apps)
- Heavy up-front spec suites that are tedious to review and still not obeyed. — [Böckeler](https://martinfowler.com/articles/exploring-gen-ai/sdd-3-tools.html)
- "Huge systems specified in minute detail end up being the WRONG systems specified in minute detail." — [RDD](https://tom.preston-werner.com/2010/08/23/readme-driven-development.html)
- Fixing every reviewer finding: "you end up with extra abstraction layers and tests for cases that can't happen." — [BP](https://code.claude.com/docs/en/best-practices)
- Trusting the builder's own "done". — [H2](https://www.anthropic.com/engineering/harness-design-long-running-apps)

### Inferences

- **One home per fact (inference from the contradiction warning).** Assign each kind of fact a single file and make every other file link to it: a business rule lives in its module file; a term in the glossary; a technology choice in an ADR; a country constraint in `constraints.md`; current status in `features.json`/`STATUS.md`; a command in CLAUDE.md. Slice specs reference rule IDs rather than restating rules that already exist.
- **Docs change in the same commit as the code (inference from H1 clean-state, CC, Kiro "like code changes").** Make it part of the slice Definition of Done: `features.json`, `STATUS.md`, `log.md` always; module file / data model / glossary / ADR when the slice changed a durable truth. A reviewer pass that checks "docs touched match what changed" is cheap to add to the spec-review prompt.
- **Two cadences of audit (inference).** Per milestone: a doc-audit session — run `/doctor prompt-audit`, check dead paths in the CLAUDE.md doc map, compare `features.json` statuses against the acceptance suite, close or re-date open questions, mark superseded ADRs. Per correction: the "second time" rule — the first repeat of a correction becomes an edit to CLAUDE.md, a rule file, the glossary or a spec template, chosen by where it will be read.
- **Human owns CLAUDE.md and the registers; the agent proposes.** Given the ETH signal about LLM-generated context files and Anthropic's "give it an owner", let the agent draft instruction and doc changes but review them like code before merging; keep auto memory for personal working preferences rather than project truth, since it lives outside the repo [MEM].
- **Re-evaluate the process itself at milestones.** Following H2, periodically try dropping a document or step (e.g. per-slice task lists, a second review pass) and keep it only if results get worse. For a solo developer the scarcest resource is review attention, which is Böckeler's central complaint about heavy SDD.

### Gaps

- No first-party guidance on mechanically detecting drift between specs/docs and code (beyond `/doctor prompt-audit` for instruction files); "docs match code" checks are left to the project.
- No data on how often agent-maintained progress files or READMEs become inaccurate over hundreds of sessions; [CC] reports the practice, not its error rate.
- I saw the ETH paper's abstract and a search summary only, not the full paper; the v1 vs v3 difference in conclusions is noted but not analysed.

---

## 8. Existing conventions and tools: what each contributes and what is compatible with Claude Code

### Takeaway
AGENTS.md is the cross-tool instruction file and Claude Code now reads it natively when no CLAUDE.md exists (or via `@AGENTS.md` import); Spec Kit, Kiro and BMAD contribute reusable templates and vocabulary (constitution/steering vs specs, requirements–design–tasks, clarification markers), MADR/Nygard and C4 contribute compact formats for decisions and architecture, and llms.txt is a website convention that matters only as an analogy for a docs index. None requires its tooling to be adopted; all are plain Markdown that Claude Code's own layers (CLAUDE.md, rules, skills, subagents, hooks) can host.

### Cited Findings

- AGENTS.md: "A simple, open format for guiding coding agents" — a README for agents; plain Markdown, no required fields; typical sections: project overview, build and test commands, code style, testing instructions, security considerations; nearest file in the tree wins and user prompts override; listed adopters include OpenAI Codex, Cursor, Gemini CLI, GitHub Copilot coding agent, Aider, Zed, Windsurf, Devin and others; used by "over 60k open-source projects"; maintained by the Agentic AI Foundation under the Linux Foundation. The site does not mention Claude Code. — [agents.md](https://agents.md/)
- Claude Code and AGENTS.md (December 2026 docs): Claude Code reads `AGENTS.md` as project instructions when there is no `CLAUDE.md`/`CLAUDE.local.md` in the working directory or above (v2.1.277+); if both exist it reads CLAUDE.md only by default; a **Project instructions** setting can load both (`claude-md-and-agents-md`); to share one file, put `@AGENTS.md` at the top of CLAUDE.md and add Claude-specific lines below; on Windows prefer the import over a symlink; `AGENTS.local.md`, `AGENTS.override.md` and `.agents/` are not read. — [MEM](https://code.claude.com/docs/en/memory)
- GitHub Spec Kit: contributes the constitution-vs-spec split, WHAT/WHY-not-HOW specs, `[NEEDS CLARIFICATION]` markers, prioritised independently testable stories, numbered FR/SC items, per-feature numbered folders and branches, `[P]` parallel task markers; it installs slash commands for many assistants. — [spec-driven.md](https://github.com/github/spec-kit/blob/main/spec-driven.md); [spec-template.md](https://github.com/github/spec-kit/blob/main/templates/spec-template.md); [Böckeler](https://martinfowler.com/articles/exploring-gen-ai/sdd-3-tools.html)
- Kiro: contributes requirements → design → tasks per feature, bugfix specs (current / expected / unchanged behaviour), steering files (`product.md`, `tech.md`, `structure.md`) with inclusion modes that parallel Claude Code's always-loaded CLAUDE.md, path-scoped rules and description-triggered skills; Kiro also reads AGENTS.md. — [Kiro specs](https://kiro.dev/docs/specs/); [Kiro steering](https://kiro.dev/docs/steering/)
- BMAD Method v7: role-based agents from analysis to build, self-sizing "fast lane" vs "full depth", installable into Claude Code as a plugin. — [BMAD-METHOD](https://github.com/bmad-code-org/BMAD-METHOD)
- "PRD → plan → tasks" in Anthropic's own terms: interview → `SPEC.md` → fresh session to build → subagent review against the spec; in the harness: planner (product spec) → sprint contract (agreed done) → generator → evaluator. — [BP](https://code.claude.com/docs/en/best-practices); [H2](https://www.anthropic.com/engineering/harness-design-long-running-apps)
- README-driven development: one introductory file written first; a guard against both no documentation and waterfall-scale specification. — [RDD](https://tom.preston-werner.com/2010/08/23/readme-driven-development.html)
- ADRs: Nygard's five-section, one-to-two-page record in `doc/arch/adr-NNN.md`; MADR 4.0.0 in `docs/decisions/NNNN-title-with-dashes.md` with optional Confirmation and Pros/Cons sections. — [Nygard](https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions); [MADR](https://adr.github.io/madr/)
- C4 model: context and container diagrams "are sufficient for most software development teams"; use only the levels "that add value". — [C4 diagrams](https://c4model.com/diagrams)
- llms.txt: "A proposal to standardise on using an `/llms.txt` file to provide information to help agents use a website" (Jeremy Howard, proposed 3 Sep 2024; page now at v2.1); Markdown with an H1, a blockquote summary, and H2 sections of annotated links; meant for inference-time lookup; pages may offer `.md` variants. — [llmstxt.org](https://llmstxt.org/)
- Anthropic's own docs site uses the pattern: each code.claude.com page begins with "Fetch the complete documentation index at: https://code.claude.com/docs/llms.txt — Use this file to discover all available pages before exploring further." — [BP](https://code.claude.com/docs/en/best-practices)
- Claude Code's hosting layers for all of the above: CLAUDE.md (always-on facts), `.claude/rules/` (path-scoped), skills (reference material and procedures, on demand), subagents (e.g. a read-only reviewer that compares changes "against the spec they were built from"), hooks (deterministic enforcement). — [FO](https://code.claude.com/docs/en/features-overview); [BP](https://code.claude.com/docs/en/best-practices)
- Independent assessment: all three SDD tools examined are spec-first in practice; each imposes one opinionated workflow regardless of problem size; open questions remain about review burden and real-world usefulness over time. — [Böckeler](https://martinfowler.com/articles/exploring-gen-ai/sdd-3-tools.html)

### Inferences

- **Compatibility summary (inference).**

| Convention | Take | Leave | Where it lives in a Claude Code repo |
| --- | --- | --- | --- |
| AGENTS.md | Only if a second agent tool will be used; then make it the shared file | Duplicating content in both files | `AGENTS.md` + `CLAUDE.md` starting with `@AGENTS.md` (import, not symlink, on Windows) |
| Spec Kit | Spec template fields, `[NEEDS CLARIFICATION]`, numbered FR/AC, independent-test wording | Seven-file-per-feature output, mandatory branch-per-spec tooling, "immutable" constitution | `docs/specs/_template.md`; principles in CLAUDE.md / ADRs |
| Kiro | Requirements/design/tasks separation as sections of one slice spec; bugfix spec shape; steering inclusion-mode thinking | IDE-specific folders | One file per slice; `.claude/rules/` and skills for scoped guidance |
| BMAD | Fast-lane vs full-depth idea: small changes skip the spec | Multi-persona ceremony for a solo developer | A line in CLAUDE.md defining when a spec is required |
| MADR / Nygard | Whole format | Long pros/cons essays | `docs/decisions/` |
| C4 | Context + container views | Component/code diagrams | `docs/architecture/overview.md` |
| RDD | README as the human entry point, written first | — | `README.md` |
| llms.txt | The idea of a curated link index with one-line notes | The file itself (it is for websites) | `docs/README.md` and the CLAUDE.md doc map |

- **A solo developer using only Claude Code does not need AGENTS.md.** Use CLAUDE.md directly; if another tool is added later, move shared content to AGENTS.md and import it — the docs describe that path as supported.
- **"When is a spec required" rule (inference from BMAD lanes, Böckeler's sledgehammer critique, BP's "vague prompt is completely fine" for small exploratory work):** a slice spec is mandatory for anything that delivers catalogue features or changes business rules, data model or sync; bug fixes and small UI corrections go straight to a prompt with a failing test or screenshot as the check.
- **Adopting a framework's tooling wholesale would duplicate Claude Code's native layers** (constitution ≈ CLAUDE.md + rules; steering inclusion modes ≈ path-scoped rules and skills; slash commands ≈ skills). Borrowing templates keeps one mechanism per job, which also keeps the single-source-of-truth rule from section 7 intact.

### Gaps

- I did not verify current Spec Kit command names beyond `/speckit.specify`, `/speckit.plan`, `/speckit.tasks` and a passing mention of `/speckit.analyze`; other commands (`constitution`, `clarify`, `implement`) are reported by Böckeler's workflow description but were not confirmed on the page fetched.
- BMAD's detailed artifact chain and Kiro's EARS notation could not be confirmed from the pages retrieved (see section 1 gaps).
- High-quality 2026 practitioner write-ups specific to Claude Code multi-session greenfield builds were found only as search-result snippets (various dev.to / vendor guides); I did not open them and have not cited their claims. The strongest independent analysis read in full remains Böckeler (Oct 2025), which predates the 2026 model generation.
- No evidence found comparing outcomes of projects run with Spec Kit/Kiro/BMAD against a lighter "CLAUDE.md + specs + ADRs" setup.
- Tessl's best-practices page on agent-sized tasks returned HTTP 404 and was not read.
