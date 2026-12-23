# 0015 Five feature switches in release 1, and a core that is never switched off

- Status: accepted
- Date: 2026-12-24
- Decides: D-15, the first part: the list of switches, the core, what depends on what, and what happens to work in progress. The control panel stays open and is due before M7
- Accepted by: the owner, on 2026-12-24 (chose device stock as a switch, and the rest of the list with the rules of switching off as proposed)

## Context

Decision 0005 gives every optional feature a switch that belongs to the shop, and says that switches are for groups of features, because each one multiplies the combinations to test. F-LIC-010 delivers the switching. From M1 on every optional screen has to ask its switch, so the list is needed before the first of them is built.

Three things hide a part of the application, and they are easy to mix up. A **switch** says what the shop has: the owner of Mahalli sets it, by activation code or from the control panel. A **setting** says how the shop works: its own owner sets it, for example the USD view (C-03) or device registration (C-06). A **permission** says what a person may do (F-EMP-002).

What shops really want to leave out is not known: no owner was interviewed (Q-05). The list below comes from the modules and from what 0005 asks for.

## Options considered

- **A. One switch for each module.** 18 switches, easy to explain. Most modules cannot be absent: a shop without cash boxes, debts or an audit log is not this product. Many combinations would be nonsense, and all would need testing.
- **B. A switch for each line of business a shop may not have**, everything else core. Five in release 1. Each is something a shop owner would name: "we do not repair", "we do not sell balance".
- **C. Ready-made editions** ("sales", "workshop", "complete"). The fewest combinations and the simplest price list. A shop that sells and repairs but has no balance fits none, and 0005 promised control per shop. Editions can still be sold later as named sets of B.

Inside B, whether device stock is a switch or core is a choice of its own. As core it saves one combination. As a switch the product also suits a workshop that only repairs and a shop that only sells accessories.

All options are data in this repository: Syria does not separate them, and all can be tested on this machine.

## Decision

We will use B, with device stock as a switch.

1. **The switches of release 1**, with their permanent keys:

   | Key | Shown as | Hides when off | Needs |
   |---|---|---|---|
   | `devices` | الأجهزة | Device units by IMEI: stock, buying, selling, warranty, life history, device reports | |
   | `used` | المستعمل والتبديل | Buying from a person, inspection, grading, trade-in | `devices` |
   | `repair` | الصيانة وقطع الغيار | Tickets, external workshops, spare parts, repair warranty, repair reports | |
   | `software` | خدمات السوفت وير | Services without stock | |
   | `topup` | الشحن والخدمات الرقمية | Balance wallets, top-up entry, their reconciliation | |

2. **Named now, added when their features are built** (release 2): `installments`, `branches`, `payroll` (salaries, commissions, attendance) and `cloud_backup`. `branches` and `cloud_backup` need connected mode. A release 3 feature gets its place when it is scheduled.
3. **Everything else is core and has no switch**: sales, accessories, purchases and suppliers, customers and debts, cash boxes and currencies, staff, permissions, the audit log, reversals, the today dashboard and money reports, sync, backup, restore, export, updating and licensing.
4. **`docs/product/feature-switches.json` places every one of the 179 features** in the core, in one switch, or under "later". A core screen that shows something of an optional group, such as a line of the today dashboard, asks that group's switch for that part.
5. **A group that needs another is off while the other is off.** Refurbishing a used device through an internal ticket (F-USED-004, F-PRT-004) also needs `repair`; without it, the cost of refurbishing is typed as a fee.
6. **Off means absent, not grey**, once the open work of point 8 is done: no menu entry, button, notice, permission row, setting or message template. The same holds for every person, the shop's owner included.
7. **What was recorded stays true.** An issued invoice, a customer's history, a device's life history and a cash box show what happened, whatever is switched off now. Export contains everything. The old lists are read, not changed, from the settings, under «أقسام مطفأة».
8. **Open work is finished first.** Switching off stops new work of the group at once: its entry stays, without the button that begins something new, until the last open thing is closed. That is the last ticket delivered, the last device unit out of stock, and every balance wallet at zero. Then the entry disappears.
9. **What the shop still owes a customer stays possible**, also after that: the return of a device sold before, and a warranty ticket for a repaired device while its warranty runs. They are reached from the old invoice or ticket.
10. **Until M7 every built group is on**, and no screen changes that. A group that arrives with an update is off for shops that already exist until it is given to them.
11. **Tested combinations**: all on, all off, and each switch off alone. Any other combination a shop has is added when it is sold.

## Consequences

- A repair-only workshop and an accessories shop can use the product, which widens the market beyond the brief's phone shop. Nobody confirmed that they want it.
- Sale, purchase, stock, search, the home screen and the reports each have to work without devices. That is the price of `devices` as a switch, paid on every one of those screens.
- An owner who stops repairing cannot hide the section alone: they ask the owner of Mahalli, and in local mode get a new code. If that is asked often, it is a new feature row, not a change to this record.
- Point 8 means that a switched-off section can stay visible for weeks because of one forgotten ticket or one device nobody buys.
- Point 9 means that a small part of returns and of warranty tickets has to work while its group is off. It is easy to forget, so it has a test of its own.
- Software services without `repair` are sold on the invoice only; their external cost then lowers the profit of the line instead of the ticket.
- "Each off alone" does not find a fault that needs two switches off, apart from the "all off" run.
- The keys go into activation codes (D-11) and can never be renamed.

## Confirmation

- `node scripts/verify.mjs` fails when a feature is in no place or in two, when a key is unknown, when a group needs a key that does not exist, or when a phase 1 feature waits under "later".
- With the first switch built in M1: one list of keys in `packages/rules`, a test that it equals the file above, and a test that switches each group off and on again and finds every record unchanged (0005).
- From the first optional screen on: the tests of the menu, the home screen and the search run in the combinations of point 11. When returns (M3) and repair warranty (M4) are built, a test does each with its group off.

## Revisit when

- The first three shops ask for a part to be hidden that has no switch, or never use a switch.
- A sixth line of business is added to the scope.
