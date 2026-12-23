---
paths:
  - "docs/decisions/**"
---

# Writing decision records

- One decision per file, from `docs/decisions/_template.md`, named `NNNN-title-in-kebab-case.md` with the next free number. Add it to the index in `docs/decisions/README.md` in the same change, and when the record is accepted write its number in the "Record" column of the matching row of "Decisions to make". The row and its D number stay, because other documents cite them.
- A record is `proposed` until the owner accepts it in the conversation. Do not write product code that depends on a proposed record, apart from throwaway code used to compare options, which is deleted or left unmerged.
- An accepted record is not edited. To change a decision, write a new record and set the old one's status to `superseded by NNNN`; that status line is the only edit allowed.
- Present real options. For each, state how it scores on the two standing criteria: available from Syria without a service that refuses the country, and verifiable by Claude Code on this Windows machine. When a claim about a tool matters to the decision, check it against the tool's current documentation or by running it, and say which.
- Name the unwelcome consequences. A record that lists only benefits has not been thought through.
- Fill in "Confirmation" with a check that can be run. When the decision constrains code, add that check to `scripts/verify.mjs` or to the test suite in the same change.
- A decision that refines an engineering rule in `docs/architecture/drivers.md` updates that file in the same change, so the rule and the decision do not drift apart.
