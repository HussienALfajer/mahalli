---
paths:
  - "docs/product/**"
---

# Editing product documents

These files record what the owner approved and what the research found. Editing one changes what every later session believes, so each kind of content has its own rule.

- **Feature tables in `docs/product/modules/`** are the approved scope. Do not change, add, remove, renumber or re-phase a row, or change its note, unless the owner asked for that change in this conversation. After an approved change, run `node scripts/catalogue.mjs lock` (it asks for permission) and say in the commit message which rows changed and that the owner approved it. `lock` also gives a new feature its `not_started` entry in `docs/progress/feature-status.json` and drops the entry of a removed one. A failing scope check is never fixed by running `lock`.
- **Feature IDs are permanent.** When the owner removes a feature, delete its row and leave the gap in the numbering: `lock` records the ID as retired and the check refuses that number from then on. A new feature goes at the end of its table with the number after the highest its module ever had.
- **"Domain details" in a module file** is where durable business rules settled by a slice are written. Add to it freely when a slice settles a rule; say which slice settled it.
- **"What the evidence says"** is a record of the research. Add a dated correction when a fact is confirmed or refuted; do not rewrite it.
- **`docs/product/constraints.md`**: a constraint changes when the fact behind it changes. Record the new fact with its date and source in the change log at the bottom and tell the owner. The entry's design decision is rewritten only with the owner's approval, and the old text stays visible.
- **`docs/product/open-questions.md`**: only the owner changes a status, a working assumption or a blocking flag. When the owner answers a question, record the answer with its date and point to the constraint or decision record it became.
- **`docs/product/catalogue.lock.json`** is generated. It is never edited by hand; a deny rule blocks it.
- Keep source links exactly as they are. Do not add a fact about Syria, a competitor or a price that has no source; if you learn one, record it as an open question or a dated correction with its source.
- Arabic in these files is content: trade terms and interface phrases next to their English description. Keep it in Arabic script.

After any edit here, run `node scripts/verify.mjs`.
