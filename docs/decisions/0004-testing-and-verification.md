# 0004 Four test layers, run by one command and seen by the agent

- Status: proposed
- Date: 2026-12-23
- Decides: D-10
- Accepted by:

## Context

One owner builds the product through Claude Code, so nobody reads every line. What protects money, stock and debts is a check that fails when they are wrong. `docs/architecture/drivers.md` asks for a failing test per invariant and for rendered-output tests of receipts, because right-to-left faults do not show in logic tests. `docs/specs/README.md` accepts a feature only with evidence per acceptance check, on both clients.

The practices report (`docs/research/claude-code-practices-report.ar.md`) found no published case of a large phone or Windows desktop application built this way, and names "how will Claude test each platform as a user would" as the criterion that decides the technology. This record therefore depends on 0003 (client technology) and uses the tools that come with it. If 0003 is rejected, this record is rewritten with the tools of the technology that replaces it; the four layers stay.

## Options considered

- **A. Logic tests only; the owner looks at screens.** Cheapest to build. The owner becomes the eyes for every screen on two platforms, which contradicts how the project is delivered.
- **B. Four layers on this machine only.** Everything runs locally through `node scripts/verify.mjs`. No outside service. Nothing stops a pull request whose session skipped the check or ran it on a dirty working copy.
- **C. Four layers on this machine, and the fast ones again on every pull request.** Adds an independent clean run. Uses GitHub Actions, whose standard runners are [free for public repositories](https://docs.github.com/en/billing/managing-billing-for-github-actions/about-billing-for-github-actions); the repository is public. It is a second gate only, so losing the service (C-09) stops nothing.
- **D. An external interface driver (Appium, Maestro, Patrol) as the main layer.** Drives the installed application from outside, including system dialogs. No single one of them covers both of our platforms well: [Patrol's package page](https://pub.dev/packages/patrol/versions/4.2.0/score) lists no Windows support, no documentation was found of Maestro driving Windows applications, and Appium needs a server and a driver per platform. Worth adding for one purpose later: Android permission dialogs.

## Decision

We will use option C, with these layers:

| Layer | What it proves | Where it runs | When |
|---|---|---|---|
| 1. Rules | Money, rates, ledger, stock, IMEI states, permissions, sync merge. Runs against the real local database engine, never a mock of it; includes property tests for money and sync | Headless | Every check, and every pull request |
| 2. Screens and paper | Each screen in each of its states (empty, loading, error, offline, filled), and each receipt, invoice and label, compared with an approved image in Arabic, right-to-left, at a phone size and a desktop size | Headless, on Windows | Every check, and every pull request |
| 3. Whole journeys | The same test file driving the real application on Windows and on an Android emulator, with the real database; for sync, two clients and a real server | This machine | Closing every slice |
| 4. The agent's eyes | The release build is started, used and photographed on both platforms; the image is opened and judged, then saved under `docs/specs/evidence/` | This machine | Closing every slice |

Beyond the layers, a short list that no agent can check here goes to the owner at the end of each milestone: a real low-end phone, a real thermal printer, a real barcode scanner.

Option C wins over B because the cost is one workflow file and the gain is a run that no session can skip.

## Consequences

- Approved images are a frozen reference. A changed image is a change to review, shown to the owner when it was not asked for; it is never regenerated just to make a failing check pass.
- Images depend on the font and on the operating system that drew them. The product font is bundled and loaded in tests, and images are produced and compared on Windows only.
- An emulator on a fast computer says nothing about speed on a cheap phone. Performance limits (Q-10) stay unproven until a real device is used.
- Layers 3 and 4 take minutes and open windows on the owner's screen, so they are not part of the check that runs after every reply.
- Whether Android journeys can also run on GitHub's free runners was not checked. They stay on this machine until someone tries.

## Confirmation

- `node scripts/verify.mjs` runs layers 1 and 2 and fails when a test is skipped or the number of tests falls without an explanation in the change. This is built in step 3 of M0 (Harness).
- `/close-slice` refuses a slice that has no layer 3 result and no layer 4 image for both platforms.
- The walking skeleton of M0 must exercise all four layers once.

## Revisit when

- Layer 2 fails repeatedly without a real change on the screen.
- Layers 1 and 2 together take more than five minutes on this machine.
- A fault reaches the owner that none of the four layers could have caught.
