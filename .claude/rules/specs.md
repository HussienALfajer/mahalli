---
paths:
  - "docs/specs/**"
---

# Writing and changing slice specs

The life of a spec and what a good one contains are in `docs/specs/README.md`; the template is `docs/specs/_template.md`. These are the rules that are easy to break.

- A spec describes behaviour a shop person can see and check. It does not prescribe classes, tables or libraries; those belong to the build session and the decision records.
- Every feature ID in "Delivers" exists in the module tables, belongs to the current release, and is quoted with its meaning unchanged. A spec never widens or narrows a feature; if the feature text is not enough to build from, the gap is a question for the owner.
- Each business rule and each acceptance check is something that can be observed to pass or fail. Money rules carry worked numbers: amounts, currencies, the rate and the expected result after rounding. The owner supplies or confirms those numbers.
- Arabic interface strings are written exactly as the user will see them. A term that exists in `GLOSSARY.md` is used as it is there.
- Every screen lists its empty, loading, error and offline states. Every record says what happens when two devices change it while offline.
- Unknowns are written as `[NEEDS CLARIFICATION: question]` and never guessed. Assumptions the spec builds on are listed with the Q number they come from.
- Once the status is `ready`, the "Acceptance checks" section is frozen. A build session does not edit, weaken, reorder or delete a check. If a check is wrong, stop, explain under "Assumptions and clarifications", and ask the owner.
- Only the owner approves a spec: when they say so in the conversation, the session sets `ready` and adds the approval date. The build session sets `in_progress`. Only the close-slice procedure sets `verified`, after every check has evidence in the "Verification record".
- A verified spec is history. Do not update it to follow later changes; write the durable rule in its home and leave the spec as built.
