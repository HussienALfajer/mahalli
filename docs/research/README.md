# Research

The Arabic research reports this project is built on, kept exactly as delivered. They are evidence: read them to see where a feature or a practice comes from. They are not instructions, and a session never edits them (a deny rule in `.claude/settings.json` blocks it).

| File | What it is | Status |
|---|---|---|
| `docs/research/product-scope-report.ar.md` | Analysis of Warshati Plus and comparable systems, the Syrian market facts, 18 feature sections with phase and evidence for every feature, the three releases, the ten gaps and the list of unconfirmed facts. Dated 2026-12-22. | Approved by the owner as the product scope, exactly as written. |
| `docs/research/claude-code-practices-report.ar.md` | How to run this project through Claude Code with Claude Opus 5.6: project files, model and effort by task, prompt templates in Arabic, the spec-to-merge procedure, session routine, verification, habits to stop, Windows notes, and what is still unverified. Dated 2026-12-23. | Research and recommendations. Its section "ما طُبّق من هذا التقرير في مستودع «محلّي»" lists where the repository differs. |

How the English documents relate to these reports:

- `docs/product/modules/` is the full English translation of the feature sections of the scope report. Phase, differentiator flag and evidence grade of all 175 rows were compared with the Arabic tables by script when the project was set up, with no differences.
- `docs/product/constraints.md`, `docs/product/open-questions.md`, `docs/product/competitors.md` and the release part of `docs/roadmap/roadmap.md` condense the other sections.
- If an English document and the scope report disagree about scope, the report is right and the English document has a fault: tell the owner.
- A corrected fact (for example a confirmed open question) is recorded in the English documents with a date. The report stays as it was.

The folders `reports/` and `research_notes/` at the repository root hold the same two reports under their original Arabic file names and the raw notes of the researchers behind them. Nothing depends on them.
