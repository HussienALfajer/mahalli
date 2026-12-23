# 0016 A bar on the phone, a side menu on Windows, and a home that says what to do now

- Status: accepted
- Date: 2026-12-24
- Decides: D-16
- Accepted by: the owner, on 2026-12-24 (chose alternative A from drawn samples of three, and today's figures hidden until asked for)

## Context

From M1 on, every screen is reached from somewhere. The same application serves an owner on a phone, a seller at a Windows counter, a technician at a bench and an accountant (F-EMP-001). What each sees also depends on the shop's switches (0015) and on their permissions (F-EMP-002).

The most frequent jobs are a sale, a scan and receiving a repair. They happen with a customer waiting, on cheap phones and old monitors (Q-10), by people who are not computer experts. The today dashboard (F-RPT-001) is a feature of its own, and the home screen must not become a second one.

Two limits come from approved scope and earlier records: holding several invoices is release 2 (F-POS-013), and an unissued invoice stays with its person on that device (0011, point 8; 0009).

## Options considered

- **A. A bar at the bottom of the phone, a side menu on Windows, and a home.** The bar has home, three places and «المزيد». The home lists what waits today and has buttons for the frequent jobs. A sale or a repair is one tap away from any main screen, and the pattern is known from WhatsApp and Facebook. It costs height on a small phone, and the rarer places are behind «المزيد».
- **B. A board of tiles, no bar.** The easiest on the first day, and the work gets the whole screen. Every change of place goes through the board, two taps instead of one, and on a phone what waits shrinks to one line.
- **C. No home: each role starts in its own work.** The seller opens on an empty invoice, the technician on the tickets. The fastest for a seller. What waits for the shop is a place of its own with a number on it, which a seller may ignore, and the top bar on Windows fills up as places are added.

All three are drawings in this repository, need nothing from outside and can be checked here in images.

### Seen before choosing

The same shop, people and figures in all three, on a phone at 360 x 800 and on Windows at 1366 x 720, in the look of 0014. The main ones also at 360 x 640.

| Looked at | Seen |
|---|---|
| A, with the home of four roles, «المزيد», an unfinished invoice, and a shop without repair and top-up | `docs/design/samples/navigation-phone.png`, `docs/design/samples/navigation-windows.png` |
| B and C | `docs/design/samples/navigation-not-chosen.png` |
| A review by a separate session that had not made them, one round | Ten findings, nearly all corrected before the owner saw the drawings. The ones that shaped the rules: past invoices and returns had no place, buying a used device and the exchange rate were missing, nothing said what happens to an unfinished invoice, and a scan could mean two things |

No seller tried any of them. That A is quicker over a day than B follows from counting taps, not from a measurement.

## Decision

We will use **A**.

1. **The places, always in this order**: الرئيسية، البيع، الصيانة، المخزون، الشحن، الزبائن، المشتريات، الصناديق، التقارير، الإعدادات. Past invoices and returns are inside البيع, under «الفواتير». Debts of customers are inside الزبائن. الصيانة belongs to the switch `repair` and الشحن to `topup`; the other places are core.
2. **On Windows** the side menu shows all of them, with the person, signing out and the sync line below. **On a phone** the bar shows home, up to three places and «المزيد», which holds the other jobs, the remaining places, the person and signing out.
3. **Which three places** depends on the role, and is data: البيع، الصيانة، المخزون for the owner, the branch manager and the seller; الصيانة، المخزون for the technician; الزبائن، الصناديق، التقارير for the accountant. When one of them is switched off or not permitted, the next permitted place in the order of point 1 takes its position.
4. **The home says what to do now; the today dashboard says how the day went.** From top to bottom: search and scan, «ينتظرك اليوم», the buttons of the frequent jobs. A line under «ينتظرك اليوم» opens the list it counts, and is absent when it counts nothing. When nothing waits, one sentence says so.
5. **Each role has a home**, and one black button for its most frequent job:

   | Role | The list | Black button | Other jobs on a phone |
   |---|---|---|---|
   | Owner, branch manager | What waits in the whole shop | بيع جديد | أرقام اليوم، استلام صيانة، سعر الصرف |
   | Seller | Repairs late or ready, promises to pay | بيع جديد | استلام صيانة، شحن رصيد، قبض دفعة |
   | Technician | «تذاكري» | استلام صيانة | |
   | Accountant | Cash boxes, suppliers, promises to pay | الإقفال اليومي | قبض دفعة، مصروف، أرقام اليوم |

   Windows has room for more of these buttons in the same row. Jobs without a button are under «المزيد» on a phone.
6. **Today's figures are hidden until asked for**, on the home of whoever may see them, and hidden again when the screen is left: a customer often sees the shop's screen.
7. **What is not permitted is absent**, like what is switched off (0015): no grey entry. When a person reaches such a thing in another way, by a scan for example, the screen says what is not allowed and who can allow it.
8. **A scan inside an invoice adds the item. Anywhere else it opens the record** of the device, item or ticket, and that has a «بيع» button when it can be sold.
9. **An unfinished invoice is never lost.** It is saved with every change, for its person, on that work device. While there is one, «بيع جديد» reads «متابعة الفاتورة» with the number of its items. In release 1 a person has one at a time on each work device: serving another customer means issuing it or deleting it, and deleting asks first.
10. **Back on Android** goes one step back, then to the first screen, then out of the application. It never discards what was typed without asking.
11. **Keys on Windows**: `F2` search or scan, `F3` begin something new on this screen, `F6` sale from anywhere, `F9` finish the invoice, `Esc` back. The key is written on the button it presses. Everything can also be reached with `Tab` and `Enter`.
12. **The sync line is on every main screen** (F-OFF-002).

## Consequences

- The bar takes about 64 of 640 units on the smallest phones, and an invoice shows one line less.
- An owner who sells all day passes a home that does not start with an empty invoice, one tap more than in C. `F6` removes it on Windows only.
- Two customers at the counter with one employee do not fit release 1, except on two work devices. Shops will notice. Bringing F-POS-013 forward is a change of scope, for the owner of Mahalli to make.
- The three places in the bar differ between roles, so a person whose role changes finds the bar changed.
- An entry that is absent cannot be asked about: an employee does not learn that a section exists. The owner has to know where permissions are set.
- Hidden figures are one press more for the owner, every time.
- `F6` and `F9` need the Fn key on some laptops.
- A new main place is a change to this record. A new job or a new line under «ينتظرك اليوم» is not; it comes with its feature.

## Confirmation

There is no menu in the code yet, so nothing can be checked today. The first slice of M1 that builds it brings:

- one list in the code with the places, their switch and their permission, and a test of the menu and the bar for every ready-made role in the combinations of 0015, point 11: nothing switched off or not permitted appears, the order holds, and the bar is never empty;
- approved images of the home of each role in both densities, and with nothing waiting;
- a test that leaves an invoice by every way out (another place, back, signing out, closing the application) and finds it again. It comes with the first invoice, in M3;
- a test of each key, and of back on Android from a screen two steps deep.

## Revisit when

- The first pilot shop, after M3, shows that sellers skip the home or look for a place that is behind «المزيد».
- Shops ask for two open invoices before release 2.
- More than ten main places are needed.
