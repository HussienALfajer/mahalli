---
paths:
  - "apps/client/**"
---

# The client

Read `docs/design/README.md` before building or changing a screen, and the page of each component it uses in `docs/design/components/`, and `GLOSSARY.md` before writing a word of interface text.

- A screen in `lib/src/screens/` puts components of `lib/src/design/` together. It writes no colour, size, text style or number format of its own; what is missing is added to the design folder, to the component sheet (`test/component_sheet_test.dart`) and to its page in `docs/design/components/` in the same change.
- Black acts, grey places, colour tells: one black button on a screen, colour for a status only, and no meaning by a difference between two greys. A button that cannot be pressed says why (`whyNot`).
- Every string is in `lib/src/l10n/app_ar.arb`, keyed in English. Messages say what happened and what to do now.
- A screen reads the local database and nothing else. It never waits for the network, and says so when something was not saved.
- Every screen has a test for each state it can be in, in `test/support/screens.dart`: it then runs on a phone, on a desktop, on a small phone with large text and in the smallest window.
- Approved images are looked at, not only regenerated: run `flutter test --update-goldens` for the changed test file, open every changed image and judge it. Never use it to make a failing test pass. A difference nobody intended is a fault.
- The images are made on Windows. On another system the client's tests are not run.
- Material components come from `package:material_ui`, never from `package:flutter/material.dart`.
- Build a release without `--no-pub`.
