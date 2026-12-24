# Session log

Append-only, newest first. One entry per working session, five to ten points: what was done, how it was verified (the command and its result), what was tried and rejected, decisions taken, and what comes next. Corrections are new entries; old entries are not edited.

## 2026-12-24 Spec S-003 written: the audit log

- Done: `docs/specs/S-003-audit-log.md`, status `draft`, 22 acceptance checks, no open marker. Branch `feat/s-003-audit-log`. F-EMP-004 is `specified`. No product code.
- Decisions by the owner: only the owner reads the log; F-EMP-004 is `implemented` with S-003 and `verified` in M4 with the passcode reveal, the last of its eight actions, so the roadmap lists it under M4; Q-13 (b) means both, the price of an item and the exchange rate; a work device is named by its letter and its kind.
- Found while writing: an entry holds the identifier of its work device, but no device knows the letter of another. S-003 adds a small synced record for it.
- Chosen by the session and waiting for the owner's approval: points 5 to 15 under "Assumptions and clarifications" of the spec.
- Reviewed by a fresh reader before approval: twelve defects, all corrected in the spec. The gravest: the order of the rows and the time they show were one thing in the draft and are two in the code, which goes wrong after a clock ran ahead; an action of the walking skeleton had no words; and closing the application in the middle of a wrong attempt leaves no audit entry today, which S-003 corrects.
- Left out, because the feature row does not name it: entries for a work device that joins and for connecting the shop. The owner is asked in STATUS.
- Verified by: `node scripts/verify.mjs`: OK, 457 tests and 3 builds.
- Next: see `docs/progress/STATUS.md`.

## 2026-12-24 S-002 built and verified: the exchange rate and the currency engine

- Done: the rules in `packages/rules` (reading a rate, the question before a doubtful one, USD to pounds, cash rounding, old pounds, what a customer reads); the rates and the settings of the currency in the shop's database, with its second migration and format 3 of the log; in the client the page of the rate, its form, the line on the home, the settings of the currency and the option for old pounds in an amount field.
- Reviewed by a `critic` (eleven findings) and a `spec-reviewer` (ten), one round each. What was corrected and what was not, with reasons, is in the "Verification record" of the spec. The gravest: «لم يُحفظ السعر» stayed on the screen after the rate had been saved another way; and midnight in the first seconds after opening brought no line, which the test had hidden by setting the clock back.
- Found by looking at the images: the black button stood on saving a rate that was probably typed in old pounds.
- Tried: the program of S-001 itself, given a rate recorded by this version. It asks for an update and keeps working.
- The journey failed once: its Windows window was minimised. The first error was hidden by a second one in the cleaning up, which is corrected.
- The Stop hook was seen firing for the first time: it stopped the end of a turn because a table had been written into a module file, where the catalogue reads every table.
- Differs from the spec: the steps of rounding that are offered are a list in the code, not data (BR-14).
- Verified by: `node scripts/verify.mjs`: OK, 457 tests and 3 builds. `node scripts/e2e.mjs`: OK in 223 seconds, both directions, with AC-23. Both release builds were used by hand, on Windows and on an emulator.
- Not verified: a real cheap phone, daylight, a screen reader, a person from a shop, the text of the circular (Q-02). The private page that shows the design system was not updated; it stands at the state before S-001.
- Next: see `docs/progress/STATUS.md`.

## 2026-12-24 Spec S-002 approved

- Decision by the owner: the spec S-002 is approved as written, with points 9 to 15 that the session had chosen. Its status is `ready` and its acceptance checks are frozen.
- Verified by: `node scripts/verify.mjs --quick`: OK. Only documents changed since the full check passed on the commit before.
- Next: see `docs/progress/STATUS.md`.

## 2026-12-24 Spec S-002 written: the exchange rate and the currency engine

- Done: `docs/specs/S-002-exchange-rate.md`, status `draft`, 25 acceptance checks, no open marker. Branch `feat/s-002-exchange-rate`. F-CSH-001 to F-CSH-004 are `specified`. No product code.
- Decisions by the owner: the calculation of F-CSH-001 is built now and the feature is completed with the first invoice, so the roadmap lists it under M3; the market rate prices goods at first and the owner can change it; a daily line on the home until the rate is recorded, with one press for "unchanged"; the only other choice for customers is pounds with the USD equivalent, after a warning; the migration tool is an option in an amount field; the equivalent in old pounds is one setting for the shop, off at first; only the owner changes the settings of the currency; the worked numbers in the spec.
- Chosen by the session and waiting for the owner's approval: points 9 to 15 under "Assumptions and clarifications" of the spec.
- Reviewed by a fresh reader before approval: twelve defects, all corrected in the spec. The gravest: a check demanded that a rate made with a clock running ahead loses, while 0009 lets it count from the moment the server received it.
- Rejected: proving the frozen rate with a trial entry, because its columns would stay in the format of the log for ever while the entry itself leaves in M3.
- Left for later specs: hiding USD completely inside the shop (C-03), with the first screen that shows a cost in M2; what a rate change does to an unfinished invoice, with the sale in M3.
- Verified by: `node scripts/verify.mjs`: OK. The worked numbers and the rounding table were calculated again by a script.
- Next: see `docs/progress/STATUS.md`.

## 2026-12-24 S-001 built and verified: staff, sign-in, permissions and the frame

- Decision by the owner: measure on the connected Galaxy A56, which is no low-end phone, and build. The gate of 0003 is postponed to before M2, not passed (0017, with all figures). Found by the measurement and corrected: a hidden progress mark redrew every form about 120 times a second.
- Done: the rules in `packages/rules`, the database with its first migration in `packages/data`, and in the client the side menu, the bar, going back, the keys, the home, the settings and the screens of the staff. Four new component pages; the menu behind «المزيد» of the walking skeleton is gone, and its component with it.
- Reviewed by a `critic` and a `spec-reviewer`, one round each, twelve findings each. What was corrected and what was not, with reasons, is in the "Verification record" of the spec. The gravest: a branch manager could make the owner's notice about two different changes disappear by switching the value back.
- Found by the journey: the arrow back stayed on a place that was drawn again under an open page, and pressing it did nothing. Found by looking at the images: a message that something was not saved stood out of sight when the form was scrolled down.
- Tried and rejected: letting the journey use an emulator that is already running. One was, and it belonged to other work; the journey now starts its own.
- Verified by: `node scripts/verify.mjs`: OK, 323 tests and 3 builds. `node scripts/e2e.mjs`: OK in 373 seconds, both directions, with AC-22; it stood still for a while because its Windows window was minimised. Both release builds were used by hand, on Windows and on an emulator.
- Not verified: a real cheap phone, daylight, a screen reader, a person from a shop. The underline of a text button crosses the letters below the line; that is the look of 0014 and was left.
- Next: see `docs/progress/STATUS.md`.

## 2026-12-24 First slice of M1 specified (S-001)

- Done: `docs/specs/S-001-staff-sign-in.md`, approved by the owner the same day and now `ready`, for F-EMP-001 to F-EMP-003 with the menu, the bar, the home and the switches of 0015 and 0016. 25 acceptance checks. The three features are `specified`.
- Decisions by the owner, eight questions: a place that is not built is absent; the owner and, within limits, a branch manager manage the staff; permissions for each employee, starting from the role; the cautious usual values; a manager who adds a technician leaves «رؤية رموز القفل» off until the owner grants it; one owner for now; the application makes the temporary PIN; work places follow the role and money places a permission.
- Found while writing: two answers contradicted each other (a technician sees passcodes by default, a manager may not grant what they do not hold), so the owner was asked again. A manager can still give a technician a temporary PIN and sign in with it; the spec names it, and only the audit log shows it.
- Left out on purpose, with their place in the spec: the way back in for an owner who forgot the PIN (the recovery password of 0011 needs D-12), a list of work devices, longer PINs on request.
- Not verified: nobody from a shop was asked about the roles and their usual values. No product code was written.
- Verified by: `node scripts/verify.mjs`: OK, 173 tests and 3 builds.
- Next: see `docs/progress/STATUS.md`.

## 2026-12-24 Feature switches and navigation decided (D-15 first part, D-16)

- Decisions by the owner: device stock is a switch like the other four of release 1; the rest of the list and the rules of switching off as proposed; alternative A for navigation (bar on the phone, side menu on Windows, a home for each role); today's figures hidden until asked for. Records 0015 and 0016. The owner answered four questions; the rules around them (scan, unfinished invoice, back, keys, what is not permitted) stood on the page they chose from and were not asked one by one.
- Done: `docs/product/feature-switches.json` places all 179 features (68 of release 1 in the core, 44 in five switches), and `scripts/feature-switches.mjs` checks it inside `node scripts/verify.mjs`, the quick part included.
- Drawn: 25 screens in throwaway HTML outside the repository, three alternatives with the same shop and people. Three sheets of them are kept in `docs/design/samples/`. The owner chose from a private page.
- Reviewed by a separate critic session, one round, ten findings, nearly all corrected before the owner saw the drawings. The four that changed the rules are named in 0016.
- Tried and rejected: one switch for each module, ready-made editions, a board of tiles, starting without a home. The reasons are in the records.
- Verified by: the placement check was seen failing on six faults made on purpose; `node scripts/verify.mjs`: OK, 173 tests and 3 builds.
- No product code was written. The checks that 0015 and 0016 ask of the application come with the first slice of M1.
- Not verified: no shop owner confirmed the list of switches, and no seller tried the navigation. States drawn by nobody: nothing waiting, offline, and a scan of something not permitted.
- Next: see `docs/progress/STATUS.md`.

## 2026-12-24 A busy file is no longer taken for a lost key

- Asked for by the owner after the design session, which had found it. A bug fix, so no spec.
- The fault: `openEncryptedDatabase` called every error of its first read a wrong key, and set its waiting time only after that read. Measured in a throwaway test: a wrong key always gives SQLite's code 26 (also with a write-ahead log left behind), a busy file 5, a file cut in half 11. All three led to «بيانات المحل هنا مقفلة».
- It was worse than recorded before: the new test showed that «البدء من جديد» on a busy file did delete the key, with the shop's file still in place.
- Done: the function waits up to five seconds from its first read on, and only code 26 is a wrong key. Everything else reaches the screen «تعذّر فتح بيانات المحل», which offers to try again and nothing that deletes. The key is tried on an isolate of its own, so that the wait does not freeze the screen. A build of SQLite that does not encrypt was a third way to the same wrong answer; it is an error of its own now (changed after the journeys, and not tried, because there is no such build here). When starting afresh fails, the application shows what is the matter now; before, the button did nothing.
- Verified by: tests that failed before and pass now (a file held by another copy, a file cut in half, starting afresh on a busy file, starting afresh that fails on the screen). `node scripts/e2e.mjs`: OK twice, in 132 and 127 seconds, both directions; before, two of three runs failed at this place. `node scripts/verify.mjs`: OK, 173 tests and 3 builds.
- Seen on the way: a second journey started right after the first finds the emulator of the first one while it is closing, and fails with "No supported devices found". Wait until it is gone.
- Found, not corrected: a file damaged at its beginning cannot be told from a wrong key, and starting afresh deletes a key that may still be needed for a repair. In "Known problems".
- Not verified: a file held by another program, such as a virus scanner on Windows, and a cheap phone.
- Next: D-15 (first part) and D-16, with the owner.

## 2026-12-24 Black and white: the look decided, written down and applied (D-13, second session)

- Decision by the owner: black, white and grey instead of ink blue, with colour for a status only; and the design system documented by the method of a reference the owner brought (one page for each component, values that say their job), not by its identity. Record 0014 supersedes 0013 and repeats what stays of it.
- Done: values with a job and a "never for" in `docs/design/tokens.json`; the guide in 16 chapters and 15 component pages; new components (`ChoiceTile`, `ListHead`, `ListRow`, `StatusChip`, `QuestionDialog`, `ShownValue`, `Amount.total`, `whyNot` on a button); every screen of the skeleton in the new look; a component sheet with one image for each component and size.
- New in `node scripts/verify.mjs`: a component without a page, a property its page does not explain, a page without a picture, a picture without a page and a value without a job fail it. Each was seen failing once on purpose.
- Found by looking at the images: the date picker marked "today" by the very clock that is in doubt, so its approved images would also have failed from the next day on. It now uses the shop's best-known time. Material's own confirm in the pickers was only underlined words; it is the black button now.
- Reviewed by a separate critic session, one round, twelve findings, all confirmed in the code. Corrected: a refused entry says «لم تُحفظ الحركة» and offers the clock as its main button; the server's time is one press; sign-in problems have an icon, and waiting is amber; an expired joining code is a notice; a failed first fetch has the frame of every other message; the table stresses the item, not the number; glossary words in the examples; three pages that described something else than the code. Kept against the review: «الوقت الظاهر صحيح» stays an outlined button, because a time nobody looked at would go into every record after it; the disabled button now names it instead.
- Found by the journey, not caused by this work and not corrected here: `openEncryptedDatabase` in `packages/sync` answers "the key does not fit" to every SQLite error of its first read, a file that is busy for a moment included, and sets its waiting time only after that read. On Android a restart then showed «بيانات المحل هنا مقفلة». Reproduced in a throwaway test: right key, file locked by another connection, the same answer. Opening again works; but «البدء من جديد» on that screen deletes the key when the file is still busy, and then the data is gone. Left for a branch of its own, because it is about the file that holds everything and not about the look.
- Tried and rejected: running the journey while its Windows window is minimised. The application then draws nothing and the journey stands still, which looked like a fault of the new screens until the window was watched.
- Verified by: `node scripts/verify.mjs`: OK, 169 tests and all builds; every changed image opened and judged. `node scripts/e2e.mjs`: failed three times on this branch, twice by the bug above and once with its window most likely minimised; with a trial correction of that bug, then removed, OK in 130 seconds, both directions. So the new screens were seen working from end to end, but the journey does not pass on this commit.
- Not verified: a cheap phone, an old monitor, sunlight, a colour-blind reader, a seller at work. The status chip, `Amount.total` and a row that can be pressed are built and used by no screen yet; search with a barcode is only drawn.
- Next: see `docs/progress/STATUS.md`.

## 2026-12-23 Harness built (M0, step 3)

- Decision by the owner: step 3 first, then a second session on the design before M1, because the screens of the skeleton did not please or need changes. Which changes was not said yet. Recorded in `docs/decisions/README.md` and STATUS.
- Done: `scripts/product-check.mjs` (format, analysis, tests, builds, called by `verify.mjs`), `scripts/test-count.mjs` with its numbers, checks of the pinned Flutter and the oldest systems, `.github/workflows/check.yml` for Windows and Linux, the component sheet as approved images, three path rules in `.claude/rules/`, and in `/close-slice` the condition that the journey and an image of both platforms are part of the record.
- Verified by: each protection was seen failing once on purpose (a wrong test, a skipped one, 19 of 20 tests, another Flutter version, Windows 7 in the manifest, a second `minSdk`). `node scripts/verify.mjs`: OK in 59 seconds on this machine, 157 tests and 3 builds. On GitHub, Linux passed at the first run: 87 tests, the server, the Android release for all processors. Windows passed every test there, the approved images included, and stopped at the test count, which was two behind; corrected.
- Found: a flake in the kill tests, under load only. Programs started with `dart run` at the same time share a temporary folder of libraries and delete it for each other. They are now built first and run in three files side by side: 23 seconds for the package instead of 98.
- The approved images are compared on Windows only, as 0004 says. Whether they are equal on Linux was not tried.
- Tried and rejected: the Android debug build for a phone's processor in the local check. It needs an engine of 180 MB that nothing else on this machine uses; the check builds for the emulator, and GitHub builds the release for all processors.
- Two builds of Android seemed to crash; both were ended by a time limit of the session itself while the engine was downloading. The engine fetched through a temporary mirror in the session before had to be fetched again, because Gradle ties a file to the address it came from.
- Not verified: hosting the server on Linux, HTTPS, and everything STATUS names.
- Next: see `docs/progress/STATUS.md`.

## 2026-12-23 Walking skeleton built (M0, step 2)

- Done: the five packages of the workspace (`rules`, `sync`, `data`, `server`, `client`), `scripts/setup.mjs`, `tokens.mjs`, `source-rules.mjs` and `e2e.mjs`, and Flutter 3.50.4 pinned in `.fvmrc`. No catalogue feature, so no slice ID and no spec.
- Verified by: 155 tests pass; `node scripts/e2e.mjs`: OK in 140 seconds, both directions; a fresh clone sets itself up with `setup.mjs` and passes the client's tests; `node scripts/verify.mjs`: OK. By hand with both release builds: an entry saved on the phone with its network off appeared on Windows after the network returned. Start of the release build on the emulator: 0.8 to 1.3 seconds, which says nothing about a cheap phone.
- Found by using the release build, not by the tests that existed: the form saved the amount the screen was last drawn with, so Enter right after the last digits stored a shorter amount; messages about saved entries queued up and named an old one; the first exchange after a start waited 25 seconds for news before it said anything. Each has a test that fails without its correction.
- Found earlier, corrected the same way: the server's time was carried on by the device's clock instead of its uptime; a clock corrected by hand stayed corrected after the phone had found the time itself, and is now asked about again; the message about a saved entry covered the save button of the next form.
- Reviewed by a separate critic session, two rounds; nine findings in the second, all corrected. What stays open from them: nobody to name for support.
- Added outside a decision session: `material_ui`, because Flutter 3.47 deprecated the Material library that 0013 builds on. The owner is asked to confirm it.
- `flutter_secure_storage` erases every key on Android when one cannot be read. That would lose the shop, so it is switched off (`resetOnError: false`) and the application says that the key is missing.
- Journeys run on emulators only: `flutter test` uninstalls the application afterwards, and on a real phone a shop's data with it. Clicks sent to a window by a script are cancelled by Windows when the mouse is elsewhere; the clicks that seemed lost were that, not the application.
- Not verified: a real phone, cheap or not; Android 7; a real Arabic keyboard; the server on Linux; HTTPS; access from Syria; a real power cut.
- Next: see `docs/progress/STATUS.md`.

## 2026-12-23 Correction: UI SDK exists, and it is for the web

- Corrects the entry below, which says that no product named "UI SDK" was found. The owner pointed out that there is one. It is at https://ui-sdk.dev, its code is in `vercel-labs/ui`, and its packages are published by shadcn. The earlier session relied on a search summary and did not look at npm.
- What it is: a TypeScript library of interface behaviours (keyboard, focus, selection, popups, drag and drop, accessibility) and more than 50 unstyled components, with adapters for React, Vue, Svelte, Solid, Web Components and Angular. Beta (0.1.0-beta.26), Apache-2.0.
- With Flutter: no. There is no Dart or Flutter adapter, and its core works on browser elements and browser events, which Flutter does not have. A proposal for React Native (issue 1530) is open without an answer.
- Result: 0003 and 0013 stand; nothing adopted. Flutter's Material components already bring the behaviours this library adds to the web.
- Where it could fit later: pages that open in a browser, if they are built as web pages. These are the control panel (F-LIC-011), the repair tracking page (F-REP-017) and the customer portal (F-DEB-009). How they are built is not decided.
- Seen on the way, not evaluated: `shadcn_ui` and `forui`, third-party Flutter packages with the shadcn look. Using one would need a record that supersedes part of 0013.
- Verified by: its documentation, repository and package data, read and not run; `node scripts/verify.mjs`: OK.
- Next: see `docs/progress/STATUS.md`.

## 2026-12-23 Navigation added to the plan; Vercel's interface kits checked

- Decision by the owner: navigation and the home screen get their own decision session before M1. The design guide had not said that they were missing.
- Done: D-16 in `docs/decisions/README.md`, placed after the first part of D-15; M1 in the roadmap now waits for both; the gap is named in `docs/design/README.md`.
- Asked by the owner: can Vercel's "UI SDK" be used with Flutter? No product of that name was found; the question was read as the AI SDK and its part "AI SDK UI". Its documentation lists React, Vue, Svelte, Angular and SolidJS, not Flutter, and it builds chat with a language model, not general screens. json-render has no Flutter renderer either. AI Elements is React only, and is being replaced by a version inside shadcn/ui.
- Its stream format is documented, so a Flutter client can read it. The Dart packages found that do so are by third parties and little used (28 to 148 downloads in 30 days, on pub.dev, for the five looked at). The Flutter team's `genui` is discontinued in favour of `a2ui_flutter` (0.8.0).
- Result: nothing adopted, no dependency added. AI helpers are ideas for release 3 without a feature row; look again if the owner approves one.
- Verified by: `node scripts/verify.mjs`: OK. The packages were read about, not run.
- Next: see `docs/progress/STATUS.md`.

## 2026-12-23 Decisions 0011, 0012 and 0013 accepted

- Decisions by the owner: the three records; 4 digits for a staff PIN and 6 for the owner's; Western digits by default (Q-14 is answered); dark blue ("ink") as the main colour; a lost device hands over its unsent sales when it reconnects and then erases its data.
- Done: records 0011 (D-07, sign-in part), 0012 (D-08) and 0013 (D-13, first part); the design system in `docs/design/` with four samples; a contrast check in `scripts/verify.mjs`; the engineering rules they add in `docs/architecture/drivers.md`; two glossary terms; requirements passed on to D-11 and D-12.
- Tried in throwaway code outside the repository, results in the records: the time of the PIN check, mixed Arabic and Latin values, digits and fonts, plural forms, 800,000 typed amounts, the same screens in three colours, and Material's own components with our theme.
- Found: Flutter's Arabic writes amounts in Western digits and dates in Arabic-Indic digits on the same screen, with Egyptian month names; an international phone number without isolation shows its groups in reverse; Tajawal has no equally wide digits; in a phone shop «جهاز» means merchandise, so a device that runs the application needs another name («جهاز عمل»).
- Reviewed by a separate critic session: twelve findings on the samples. Eleven fixed; of the twelfth two small parts stay: the large total does not line up with the column above it, because its digits are bigger, and the table lines in the desktop sample end three pixels short. One review round, not two: the corrected samples were looked at by this session only.
- Tried and rejected: PBKDF2 (45 times slower than Argon2id in plain Dart), Tajawal, petrol as the main colour (too close to the green of "ready").
- Not verified: joining, removing and erasing a device; a cheap phone; a real Arabic keyboard; sunlight and old monitors; how WhatsApp draws isolated numbers; Flutter 3.50; anything from inside Syria.
- Verified by: `node scripts/verify.mjs`: OK; with a colour made too pale on purpose it failed with five errors.
- Next: see `docs/progress/STATUS.md`.

## 2026-12-23 Pull requests are merged without asking

- Decision by the owner: a session merges its own pull request at once, without asking. This answers the first item under "Waiting on the owner" in STATUS, which is removed.
- Done: the rule in `CLAUDE.md` ("Git"), in `/close-slice`, and in two messages of the git guard. What the guard blocks did not change.
- This session's reading, not the owner's words: a merge still needs a passing `node scripts/verify.mjs` and no failing or running check on the pull request.
- Verified by: `node scripts/verify.mjs`: OK; `node .claude/hooks/guard-git.mjs --self-test`: all cases pass.
- Next: see `docs/progress/STATUS.md`.

## 2026-12-23 Decisions 0009 and 0010 accepted

- Decisions by the owner: both records; the shops' data on the server is encrypted with keys held by the owner of Mahalli; photos travel on any connection and are fetched when opened; release 1 shows a notice and a simple list when one device was sold twice, and the full queue stays in phase 2.
- Done: records 0009 (D-03) and 0010 (the first part of D-04); the engineering rules they add in `docs/architecture/drivers.md`; requirements passed on to D-07, D-12 and the rest of D-04; one new row under "Tensions inside the approved scope".
- Tried in throwaway code outside the repository, results in the records: 600 random runs of four devices with a failing network and wrong clocks, half of them with a hub in the shop; the same test with a rule removed, which failed as it should; a real server killed 91 times; a year of sales; photos in a second encrypted database; PostgreSQL on a separate instance, stopped afterwards.
- Found: one position kept for two peers breaks sync with a hub; "up to date" must mean that the other side's log was read to its end; a PostgreSQL reader that remembers the last number can miss a saved row; the Linux server cannot be built from Windows.
- Tried and rejected: PostgreSQL with row security (the table's owner sees every shop, and it is a service to look after). Rejected on their documentation, not tried: PowerSync, Serverpod.
- Not verified: a real mobile connection, a cheap phone, the server on Linux, a request that waits for news, stopping on an operation that does not fit, erasing a passcode, anything from inside Syria.
- Verified by: `node scripts/verify.mjs`: OK.
- Next: see `docs/progress/STATUS.md`.

## 2026-12-23 Decisions 0006, 0007 and 0008 accepted

- Decisions by the owner: whole-file encryption with a recovery password; cash rounded to the nearest 10 SYP by default; document numbers in the form A-000457. For the rest the owner asked the session to adopt what fits mobile phone shops best, and the three recommendations were recorded as accepted on that basis.
- Done: records 0006 (D-02), 0007 (D-05) and 0008 (D-06); the engineering rules they refine in `docs/architecture/drivers.md`; requirements passed on to D-03 and D-12.
- Tried in throwaway code outside the repository, results in the records: the encrypted database inside the Windows application and the Android emulator, 12 kills during saves, a migration of a filled insert-only table, money rules on random amounts, and the order of invoice numbers inside Arabic text.
- Found: `INSERT OR REPLACE` rewrites an insert-only table without an error unless recursive triggers are on; a number such as `1-000457` appears reversed after an Arabic word; the build downloads the database library from a GitHub address reported as unreachable from Syria, and a stored copy works instead.
- Tried and rejected: unit costs in cents (a lot of 1,000 cheap pieces doubled in value), and version 4 identifiers (four times slower to store).
- Not verified: a real power cut (only killing the program), a cheap phone, anything from inside Syria, building Android from the stored copy (tried on Windows only), and any Syrian rule on numbering.
- Verified by: `node scripts/verify.mjs`: OK.
- Next: see `docs/progress/STATUS.md`.

## 2026-12-23 New scope approved, build order improved

- Decisions by the owner: approved the four feature rows of Q-15 (now F-LIC-009 to F-LIC-012, all phase 1), and the timing of the remaining decisions; allowed the session to change any decision it judged unfit.
- Changed on that permission: backup, restore, export and updating moved from M7 to M3, with a first pilot shop after M3. Reason: 112 features before the first real shop is the largest risk of the plan, and the only thing that blocked an earlier pilot was backup standing in the last milestone.
- Reviewed and kept as they are: 0003, 0004, 0005.
- The new rows are graded `field`: they come from the owner's request and no source confirms that shops want them.
- Verified by: `node scripts/catalogue.mjs lock`, then `node scripts/verify.mjs`: OK, 179 features.
- Next: see `docs/progress/STATUS.md`.

## 2026-12-23 Decisions 0003, 0004 and 0005 accepted

- Decisions by the owner: 0003 (Flutter), 0004 (four test layers) and 0005 (one application, local and connected mode, features switched per shop).
- Done: finished the Compose trial that the entry below calls unfinished and measured both applications the same way. Compose is lighter on Android, Flutter on Windows; the table is in 0003. The recommendation stood, with a new gate: a real low-end phone before M1.
- The owner asked whether a browser would be better: added to 0003 as option E and rejected as the main client, because of where the data would live and how printers are reached.
- Tried and rejected: turning a local shop into a connected one just to update it or add a feature (0005, option D).
- Added: D-14 (updates), D-15 (feature switches in detail), a proposed timing for every decision, and Q-15 with four new feature rows for the owner to approve. No feature row was changed.
- Not verified: anything from inside Syria, a real phone, a real printer or scanner, Flutter 3.50, typing with a real Arabic keyboard, the Compose test on Android, Android tests on GitHub's runners.
- Verified by: `node scripts/verify.mjs`: OK.
- Next: see `docs/progress/STATUS.md`.

## 2026-12-23 Decision session D-01 and D-10

- Done: wrote records 0003 (one Flutter codebase, D-01) and 0004 (four test layers, D-10), both `proposed`; the owner has not accepted them. Branch `chore/d-01-d-10-client-and-testing`.
- Tried in throwaway code outside the repository: one Arabic screen in Flutter 3.41.2. Image tests: 2 of 2 passed. The same end-to-end test passed on the Windows application and on an Android emulator. Release builds measured; figures in 0003.
- Not finished: the same trial in Compose Multiplatform 1.13.0. One failure from a version mismatch in the trial, then slow downloads. Record 0003 says so.
- Not verified: anything from inside Syria, a real phone, a real printer or scanner, Flutter 3.50, and Android tests on GitHub's runners.
- Found on the way: Google extends Android developer verification worldwide from 2027, and Syria is not a listed country for developer registration. It affects F-LIC-002 and D-11; it is under "Waiting on the owner" in STATUS.
- Verified by: `node scripts/verify.mjs`: OK.
- Next: see `docs/progress/STATUS.md`.

## 2026-12-23 Model and effort rule

- Decision by the owner: every report that names a next step ends with the model and the effort level to run it at.
- Done: new section "Model and effort" in `CLAUDE.md` with one table (Opus 5.6 is the default; Fable 5.2 only where Opus 5.6 at `xhigh` fell short); the reports of `/start-session`, `/write-spec` and `/close-slice` now end with that line; STATUS names the model and effort of the next step.
- Basis: the model table of `docs/research/claude-code-practices-report.ar.md`. The rows for writing a spec and closing a slice (`high`) are this session's reading, not a published recommendation.
- Verified by: `node scripts/verify.mjs`: OK.
- Not verified: whether the rows are right for this project; no product code has been built on either model yet.

## 2026-12-23 GitHub repository

- Done: added decision D-13 (design system and visual identity) to the decisions to make, because the plan named no point at which the design system and the logo are chosen; M0 now ends when D-01 to D-13 are accepted. Created the public repository https://github.com/HussienALfajer/mahalli under the owner's account and pushed `main`, then this branch, at the owner's request.
- Checked before publishing: no tracked file contains a key, a token or a personal detail (pattern search over all 67 files). The commits carry the owner's name and e-mail address; the owner was asked and chose to keep them public.
- Decisions by the owner: the repository is public; the commit e-mail stays as it is; this first pull request is merged by the session.
- Verified by: `node scripts/verify.mjs`: OK.
- Next: see `docs/progress/STATUS.md`.

## 2026-12-23 Git repository

- Done: `git init -b main`, first commit on `main` with all 67 files, then the work branch `chore/technology-decisions`, which carries this entry and the STATUS update.
- Verified by: `node scripts/verify.mjs`: OK, before the first commit and again on the branch. A pattern search for keys, tokens and private keys over all files before staging: no match. The live probe of the git guard was blocked, so the hook is loaded.
- Not done: no remote exists, so nothing was pushed and no pull request was opened.
- Next: see `docs/progress/STATUS.md`.

## 2026-12-23 Project setup

- Done: adopted the name «محلّي» (Mahalli). Converted the approved Arabic scope report into 18 English module files with 175 features, each with a stable ID, phase, differentiator flag and evidence grade. Wrote the constraints register (C-01 to C-09), open questions (Q-01 to Q-14), competitor summary, product brief, roadmap with a proposed build order for release 1, architecture drivers and invariants, the list of technology decisions to make (D-01 to D-12), the spec template, the glossary, and the Claude Code configuration (instruction file, rules, skills, reviewer subagent, settings with deny rules, an ask rule and two hooks).
- Verified by: a script compared all 175 rows with the Arabic tables (phase, differentiator, evidence): 0 differences. `node scripts/verify.mjs`: OK. `node .claude/hooks/guard-git.mjs --self-test`: 61 of 61 cases. Nineteen scope scenarios run on a throwaway copy (unapproved row, changed note, new feature, retired ID, reused ID, false `verified`, wrong counts, Stop hook failure and timeout): all pass.
- Seen live in the app: the git guard blocked a command containing its probe word, from the Bash tool and from the PowerShell tool; edits to `docs/research/` and to the scope lock were denied; `catalogue.mjs lock` waited for the owner's permission before it ran.
- Reviewed by five independent passes. Translation, 175 rows against the Arabic: no number, condition or list item changed; four wording slips corrected to match the report (F-CSH-011, F-EMP-004, F-RPT-001, F-BAK-007) and the lock regenerated; six wordings that allow two readings recorded as Q-13. Derived documents against the report: every figure, date, price and link matched; 16 small findings fixed, most in the glossary. Configuration against the Claude Code documentation: syntax correct. A fresh-session read of the whole setup: the git guard was rewritten to read commands as a shell does, the catalogue script now retires IDs and fingerprints notes, and the procedures gained status ownership, a home for evidence, a rule for unmerged branches and an exit test for M0.
- Not verified: the Stop hook at the end of a live turn (only its script was run); the read-deny rules for secret files (none exist yet); behaviour in a worktree or a cloud session; the English wording had one independent review pass, not a second translator.
- Tried and rejected: an ask rule on `git push` (the owner wants pushes without a prompt, so the hook guards the default branch instead); blocking `git merge` on `main` (a local merge is how the owner merges while no remote exists).
- Decisions: 0001 (documentation and delivery method), 0002 (repository tooling on Node.js). The product stack was deliberately left undecided.
- Next: see `docs/progress/STATUS.md`.
