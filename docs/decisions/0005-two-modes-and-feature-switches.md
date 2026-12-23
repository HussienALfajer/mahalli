# 0005 One application with two modes, and features switched per shop

- Status: accepted
- Date: 2026-12-23
- Decides: new
- Accepted by: the owner, on 2026-12-23

## Context

The owner wants to sell the product in two forms: one that runs entirely on the customer's own device, and one that the customer opens on several devices. The owner also wants full control per shop: switch any feature on or off for one shop, build a feature for one shop, and offer it to others later.

The approved scope already has the local database (F-OFF-001), continuous sync (F-OFF-002), activation codes verified offline (F-LIC-003) and reading and export after a subscription ends (F-BAK-005). It has no row for the two forms, for switching features per shop, or for a control panel: see Q-15 in `docs/product/open-questions.md`.

## Options considered

- **A. Two separate programs**, one local and one online. Each is simpler alone. Every feature and fix is made twice, and a shop that grows must be moved between two products.
- **B. A separate copy of the code for each shop with special needs.** Fast for the first shop. Every later fix is repeated once per shop, which one owner cannot sustain.
- **C. One application; the mode and the features are data about the shop.** One build for everyone. Costs a switch check wherever an optional feature appears, and more combinations to test.
- **D. A local shop goes online for an update or a new feature, then returns to local** (raised by the owner). It works, but it uploads the shop's whole data to solve a problem that is not about data: an update replaces the program, and a switch is a small signed code. It adds two risky moves of the only copy, and needs a server for a shop that chose not to have one.

All four are equally available from Syria. C is the easiest for Claude Code to verify, because there is one build to test.

## Decision

We will use option C.

1. **One application, two modes.** In *local mode* the shop's data is on one device only and no server is involved. In *connected mode* the shop uses several devices; each still holds a full local database and keeps selling without internet, and they sync through the server. The customer installs the application in both modes.
2. **Moving from local to connected keeps everything.** Data moves once, with nothing typed again.
3. **Every optional feature has a switch**, identified by a permanent key. What a shop may use is data about that shop, not a different build.
4. **A feature built for one shop goes into the same application**, switched off for everyone else.
5. **Switching off hides; it never deletes.** The data stays, and stays readable and exportable (F-BAK-005).

## Consequences

- Everything a connected shop needs from its records (identifiers made on the device, a branch identifier, the list of operations) exists in local mode too, from the first version. D-02, D-03 and D-06 must respect this.
- Control over a local shop that never connects is limited: the owner cannot switch anything off remotely. A new code, or a code with an expiry date, is the only means.
- A determined person can tamper with an application that runs fully offline. The codes stop ordinary copying, not an expert.
- In local mode a lost or broken device means lost data unless a backup was taken elsewhere. Backup (F-BAK-001) matters more in this mode, not less.
- In connected mode the owner of Mahalli holds other people's business data: hosting, backup, security and availability become a running duty and a running cost.
- Each switch multiplies the combinations to test. Switches are for groups of features, not for each of the 175.
- Special features are built in a general form, which takes longer than a quick change for one shop.

## Confirmation

- A test runs the same journey in local and in connected mode, and another moves a filled local shop to connected mode and compares every balance and count before and after.
- A test switches each group off and on again and proves that no record changed.
- A check fails when code asks for a switch key that is not in the single list of keys, or when a build differs by customer.

## Revisit when

- A shop needs a feature that contradicts how the others work, not merely adds to it.
- A customer needs to open the shop where installing the application is not possible.
