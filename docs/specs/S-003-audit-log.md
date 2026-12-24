# S-003 The audit log

- Status: draft
- Approved:
- Milestone: M1
- Delivers: the log of F-EMP-004: its page, its rules and every action that exists today. The feature is completed by the last of its eight actions, in M4 (see "What becomes of F-EMP-004")
- Depends on: S-001, S-002; decision records 0006, 0008, 0009, 0011, 0012, 0014, 0016
- Open questions touched: Q-13 (b), answered by the owner on 2026-12-24: «تغيير السعر» means both the price of an item and the exchange rate
- Branch: feat/s-003-audit-log

## Goal

The owner opens one page and reads who did what in the shop, when, on which work device, and what the value was before and after. Nobody can change or delete a line of it, the owner included. An owner who is away most of the day has a control that does not rest on trust alone.

## In scope

- The page «سجل العمليات», for the owner, on both clients and without a connection.
- Everything S-001 and S-002 already write, in words a shop person understands. Entries that were written before this slice are shown too.
- One row for one save, with a page of details for each.
- Narrowing the list by person, by kind and by time.
- The letter and the kind of each work device, so that a row can say where something was done.
- The rule that binds every later slice to write its sensitive actions here (BR-14 to BR-17).

## Out of scope

| Not here | Where it comes from |
|---|---|
| Entries for price overrides, discounts, deletions, refunds, stock adjustments, item price changes, drawer openings and passcode reveals | The slice that builds each action (BR-14) |
| An alert when something sensitive happens, and «استثناءات اليوم» | F-EMP-006, phase 2 |
| Reports for each employee | F-EMP-007, phase 2 |
| Printing, sharing or exporting the log | Not in the feature row |
| Names for work devices, and the page that lists and removes them | A later slice of M1 |
| A mark on what a removed work device sent late (0011, point 12) | The same later slice |
| Entries for signing in and out, for reading the log, and for attempts that were refused for lack of a permission | Not in the feature row |
| Entries for a work device that joins, and for connecting the shop to the server | Not in the feature row; an idea for the owner |
| The trial entries | They write nothing here, and leave in M3 |

### What becomes of F-EMP-004

Its row names eight actions, and none of them exists yet, apart from the change of the exchange rate, which the owner counts with «تغيير السعر» (Q-13 (b)) and which S-002 already writes. The owner decided on 2026-12-24: this slice builds the log, the feature is then `implemented`, and it becomes `verified` in M4, with the passcode reveal, the last of the eight. The roadmap lists it under M4 for that reason. The row itself is unchanged.

## User stories

1. As the owner, I can see everything that was done today while I was away, and who did it.
2. As the owner, I can choose one employee and read only what that person did.
3. As the owner, I can see what a value was before somebody changed it.
4. As the owner, I can trust that what was recorded yesterday is still there today, with the same values, time and person.

## Business rules

### Who reads it

- BR-1 Only the owner reads the log. No permission opens it for anybody else, a branch manager with all twelve included. This holds when the log is read, not only by hiding the row (S-001, BR-9).

### What a row is

- BR-2 **One save is one row**, however many values it changed. The row says what was done, and its details name every value.
- BR-3 A row says: what was done, about whom or what, the value before and after, who did it, the date and time, and the work device.
- BR-4 The words of each action, and the group it belongs to. `{…}` is filled in. A save that holds several of them takes the title and the line of the one that stands highest in this table, and its line ends with «، وتغييرات أخرى: {count}», where {count} is the number of its other changes.

  | | Action | Title | Line | Group |
  |---|---|---|---|---|
  | 1 | Shop created | إنشاء المحل | {shop} | shop |
  | 2 | Employee added | إضافة موظف | {name}، {role} | staff |
  | 3 | Employee brought back | إعادة موظف | {name} | staff |
  | 4 | Employee suspended | إيقاف موظف | {name} | staff |
  | 5 | Role changed | تغيير الدور | {name}: من {before} إلى {after} | staff |
  | 6 | Name changed | تغيير اسم موظف | من {before} إلى {after} | staff |
  | 7 | Permission changed | تغيير صلاحية | {name}، {permission}: من {before} إلى {after} | staff |
  | 8 | Temporary PIN given | إعطاء رمز دخول مؤقت | {name} | pin |
  | 9 | Own PIN chosen after a temporary one | اختيار رمز دخول خاص | {name} | pin |
  | 10 | Own PIN replaced by another | تغيير رمز الدخول | {name} | pin |
  | 11 | A PIN set by somebody else, only in entries of the walking skeleton | تحديد رمز الدخول | {name} | pin |
  | 12 | A PIN stopped | توقف رمز الدخول | {name}، عدد المحاولات الخاطئة: {count} | pin |
  | 13 | A PIN has to wait | محاولات دخول خاطئة | {name}، عدد المحاولات الخاطئة: {count} | pin |
  | 14 | Rate recorded | تسجيل سعر الصرف | {type}: من {before} إلى {after} | currency |
  | 15 | Rate in use | تغيير السعر المعتمد | من {before} إلى {after} | currency |
  | 16 | Cash rounding | تغيير تقريب النقد | من «{before}» إلى «{after}» | currency |
  | 17 | What the customer sees | تغيير ما يراه الزبون | من «{before}» إلى «{after}» | currency |
  | 18 | Old pounds | تغيير إظهار الليرة القديمة | من {before} إلى {after} | currency |
  | 19 | Time of automatic sign-out | تغيير مدة الخروج الآلي | من {before} إلى {after} | shop |
  | 20 | Clock set right | ضبط الوقت | من {before} إلى {after} | shop |

- BR-5 Special lines:
  - Every wrong attempt from the fifth on is a row of its own, because each brings a wait: 5, 6, 7, 8 and 9, and then the stop with 10. The owner's PIN never stops, so its rows go on.
  - The role and the permissions that an employee is added with count as the adding itself. Permissions that differ from the usual ones of the role are «تغييرات أخرى». An adding from the walking skeleton names no role, and its line is «{name}».
  - Bringing back and the temporary PIN it gives are one row; the PIN counts as one other change.
  - A time of automatic sign-out or a clock whose value before and after reads the same: «{after}، لم يتغيّر». From this slice on, choosing the time of automatic sign-out that is already set writes nothing; earlier entries of that kind stay and are shown.
  - Several permissions and nothing else: title «تغيير صلاحيات», line «{name}، عدد الصلاحيات: {count}», without «تغييرات أخرى».
  - The first rate of a type: «{type}: {after}، أول سعر». A rate equal to the one before it: «{type}: {after}، لم يتغيّر». When every rate of the save is equal to the one before it, the title is «تأكيد سعر الصرف». Both types in one save stand in one line, the market rate first, separated by « · », without «تغييرات أخرى».
- BR-6 Values are written in the words of the screen that sets them: a permission and the switch for old pounds as «نعم» or «لا», roles, rate types, rounding and what the customer sees by their names, a rate with two decimals, minutes as on «الخروج الآلي» («دقيقتين» after «من» and «إلى»), a time as `{date}، {time}`. Never a key, a code or a number from the database.
- BR-7 A person is shown with the name they have now, in every row; only the row of a changed name shows the old one, and the details of an adding show the name that was typed then. A suspended person keeps their name. For wrong attempts and a stop, at the sign-in or under «حسابي», the person is «غير معروف»: nobody can tell who typed.
- BR-8 An action that this version does not know, because another work device has a newer one, is shown as «عملية من نسخة أحدث», with the line «حدّث التطبيق لترى ما هي.», its person, time and work device. An entry that has arrived is never left out. (When the newer version also changed the format, nothing more arrives until the update, and the band that exists for it says so: 0009, point 14.) When a save holds such an action beside known ones, it is one of the other changes, and its line in the details is «تغيير من نسخة أحدث».

### Order and time

- BR-9 Two things are kept apart:
  - **The order** is the one in which things count as made (0009, point 10), the newest first. A clock that was wrong does not change it.
  - **The time of a row** is the one its work device showed, but not later than the server received it, in the shop's time zone, as for rates (S-002, BR-6). The page, the details and «المدة» all use this time. When the device showed more than five minutes later than that, the details name both.
  - So after a clock was wrong, times can stand out of order in the list. The row «ضبط الوقت» between them says why.
  - A clock that was behind cannot be told from an entry that arrived late. It is seen by its «ضبط الوقت» only.
- BR-10 What another work device did without a connection appears after it syncs, at the place of its own moment and not at the top.

### Work devices

- BR-11 Each work device tells the shop its letter (0008) and whether it is a phone or a computer, once, by itself. A row then says «هاتف {letter}» or «حاسوب {letter}», and «هذا الهاتف» or «هذا الحاسوب» for the one in hand. A work device that has not told it yet is «جهاز عمل آخر», and its older rows get the letter when it does. It tells it when it creates the shop, after its first complete exchange when it joins one, and at the first start after the update. This is no action of a person and has no row.

### Nothing is lost or changed

- BR-12 An entry is never changed or deleted: not by a person, not by the application, and not after any time. The database refuses it.
- BR-13 An action and its entry are saved together, or neither is. The one exception is a wrong attempt, which has to be counted before the PIN is looked at (0011, point 5): when the application is closed between the two, the entry is written at the next start or the next attempt, whichever comes first, so closing the application hides no attempt from the fifth on.

### What binds later slices

- BR-14 The slice that builds one of these actions writes its entry, gives it a title, a line and a group, and carries an acceptance check for it:

  | Action in F-EMP-004 | First built with | Milestone |
  |---|---|---|
  | Stock adjustment (تعديل الكمية) | the stock of M2 | M2 |
  | Change of the exchange rate, the second meaning of «تغيير السعر» | S-002 | done |
  | Change of an item's price, bulk repricing included | F-NEW-007 and the item card | M2 |
  | Price override (تجاوزات السعر) | F-POS-005 | M3 |
  | Discount | F-POS-005 | M3 |
  | Deletion of an invoice, which is a reversal | F-POS-008 | M3 |
  | Refund | F-POS-007 | M3 |
  | Drawer opening | F-CSH-005 to F-CSH-007 | M3 |
  | Passcode reveal | F-REP-003 | M4 |

- BR-15 Every such entry holds who, when, on which work device, about what, and the value before and after where there is one.
- BR-16 Where the action only shows something, as a passcode reveal does, the entry is saved first. If it cannot be saved, nothing is shown.
- BR-17 No entry holds a PIN, its check value, a customer's passcode or a photo (0009, point 13).
- BR-18 The repository check fails when the application writes an action that has no title, line and group.

## Data

| Record | Kind | When two devices change it offline |
|---|---|---|
| Audit entry | Insert-only, as today | Both stay |
| Work device: its letter, and phone or computer | Insert-only, written once by the device itself | Cannot happen: each writes only its own. One that wrote it twice counts once |

- Both carry the branch (F-BRN-001).
- Nothing about the entries of S-001 and S-002 changes. They are read as they were written.
- A device with the previous version that receives the new record says that it needs an update and keeps working (0009, point 14).

## Screens and states

Digits follow 0012. Strings that exist in `app_ar.arb` are used as they are. The component pages of `docs/design/components/` hold.

### 1. The way in

A row «سجل العمليات» under الإعدادات, after «العملة», for the owner only, second line «من فعل ماذا ومتى». Nothing is added to the home.

### 2. سجل العمليات

- Title «سجل العمليات». Below it: «لا يُعدَّل ولا يُحذف منه شيء، ولا يفتحه غير المالك.» In a shop that is connected, also: «ما جرى على جهاز عمل آخر يظهر هنا بعد مزامنته.»
- Three buttons with an edge, each with its present choice: «من قام بها: {choice}», «النوع: {choice}», «المدة: {choice}». At first «الكل», «الكل» and «كل المدة». When one of them is not at its first value, a fourth, «إظهار الكل», sets all three back.
- **Windows:** a table with the columns التاريخ، الوقت، العملية، من قام بها، جهاز العمل. The title of the action stands above its line, in the same cell.
- **Phone:** each row has the title, below it the line, and below that, muted, `{date}  {time} · {person} · {device}`.
- A row opens screen 4. There is no black button: nothing is done here.
- A long name or line breaks onto a second line; it is not cut in the middle of a value.
- A new entry appears by itself. Whoever has scrolled down keeps their place.
- Nothing fits the choice: «لا عمليات بهذا الاختيار», with «إظهار الكل». Without a choice the list is never empty, because creating the shop is its first row.
- Loading: grey bars. Offline: the sync line only.
- Not read: «تعذّر عرض سجل العمليات»، «السجل محفوظ ولم يُحذف. أغلق التطبيق وافتحه من جديد.»
- Anybody but the owner who reaches the page: section 10 of S-001, with the second sentence «لا يفتحها غير المالك.»

### 3. The three choices

Each button opens a page of its own with the choices below each other and a mark on the present one. Choosing one goes back to the list.

- **من قام بها:** «الكل»; then every employee, the owner first, then by name, each with their role below; the suspended last, with «موقوف». A person's list holds the rows they did, and the wrong attempts on their own PIN.
- **النوع:** «الكل», «الموظفون والصلاحيات» (staff), «رموز الدخول» (pin), «سعر الصرف والعملة» (currency), «المحل وأجهزة العمل» (shop). A row belongs to the group of every change it holds, so bringing somebody back stands under the first two. «عملية من نسخة أحدث» stands under «الكل» only.
- **المدة:** «اليوم», «آخر 7 أيام», «آخر 30 يومًا», «كل المدة». They count business days of the shop's time zone and include today. A row whose time is still to come, because a clock ran ahead, belongs to all of them.
- The three hold together. They are kept while the details of a row are open, and are back at their first values when the page is opened again.

### 4. تفاصيل العملية

- Title «تفاصيل العملية». The title of the action as the heading, and below it whom it was about, where there is somebody.
- «من قام بها»، «الوقت»، «جهاز العمل», each with its value. For «غير معروف»: «لا يُعرف من كتب رمز الدخول.»
- When BR-9 asks for it: «كان وقت جهاز العمل حينها {date}، {time}.»
- «ما تغيّر»: one line for each change, in the order of BR-4, permissions in the order of S-001: «{what}: من {before} إلى {after}», and «{what}: {after}» when there was nothing before. {what} is «الدور», «الاسم», the name of the permission, «رمز الدخول», the type of the rate, «السعر المعتمد», «تقريب النقد», «ما يراه الزبون», «أظهر المعادل بالليرة القديمة», «مدة الخروج الآلي» or «الوقت».
  - Added: «الاسم: {name}», «الدور: {role}», and for each permission that is not the usual one «{permission}: {after}، والمعتاد {before}».
  - Suspended and brought back: «الإيقاف: من لا إلى نعم», and «الإيقاف: من نعم إلى لا», as on the page of an employee.
  - A temporary PIN given: «رمز الدخول: مؤقت». An own one: «رمز الدخول: خاص». No digit of a PIN appears.
  - Wrong attempts: «عدد المحاولات الخاطئة: {count}».
  - Shop created: «اسم المحل: {shop}».
  - Anything unchanged: «{what}: {after}، لم يتغيّر».
  - A PIN set in the walking skeleton: «رمز الدخول», without a value.
- An action of a newer version: the heading, «حدّث التطبيق لترى ما هي.», the person, the time and the work device, without «ما تغيّر».
- Nothing on this page can be pressed except going back.
- Loading, not read, offline and no permission: as on screen 2.

## Edge cases

| Case | What happens |
|---|---|
| Power cut while something is saved | Either the action and its entry are there, or neither; the entry of a wrong attempt is made up later (BR-13) |
| Two people act on two devices without a connection | After sync both rows stand on both devices, in the same order |
| An entry from yesterday arrives today | It stands under yesterday, not at the top (BR-10). Whoever read yesterday's part before it came has to look again; an alert is F-EMP-006 |
| An entry arrives while the list is narrowed | It appears only if it fits the choice |
| A work device whose clock ran ahead, in a connected shop | The row has the time the server received it; the details name the time the device showed |
| The same in a shop on one device only | Nothing can tell it at the time. The row keeps the time the device showed, and «ضبط الوقت» stands above it |
| Sync has stopped until the application is updated | The band that exists for it stands above the log, which shows what has arrived |
| Two employees with one name | Both stand in the choice of persons with their roles, and choosing one shows only that one |
| An employee is renamed | Every row shows the new name; the row of the change shows both |
| The feature switch `repair` is off | Rows about «رؤية رموز القفل» stay: the log tells what was, not what is |
| Midnight in the shop with «اليوم» chosen | The list follows the new day |
| Automatic sign-out with the page open | As everywhere; after signing in the page is opened anew |
| A shop created before this slice | All of its earlier entries are there, and what this device did says «هذا الهاتف» or «هذا الحاسوب» |
| The application was installed again, or a backup restored | The device has a new letter (0008), and its older rows keep the old one |

## Acceptance checks

What the rows say

- AC-1 Given a shop in which every action of BR-4 was done, when the owner opens the log, then each save has exactly one row, with exactly the title and line of BR-4 and BR-5, the name of whoever did it, the date, the time and the work device, and the newest stands first.
- AC-2 Given a seller سامر, with the usual permissions, when the owner makes them an accountant, then one row says «تغيير الدور» and «سامر: من بائع إلى محاسب، وتغييرات أخرى: 3»; its details name the role, and «رؤية الكلفة والربح», «فتح الصندوق وتسجيل مصروف» and «رؤية مبيعات الآخرين», each «من لا إلى نعم».
- AC-3 Given the first save of 157.50 for the market and 134.50 for the official rate, then one row says «تسجيل سعر الصرف» and «سعر السوق: 157.50، أول سعر · السعر الرسمي: 134.50، أول سعر»; after 160.00 for the market a new row says «سعر السوق: من 157.50 إلى 160.00»; and after «السعر لم يتغيّر» the next day the row says «تأكيد سعر الصرف» and «سعر السوق: 160.00، لم يتغيّر».
- AC-4 Given a branch manager who adds a technician, then the row says «إضافة موظف» and ends with «وتغييرات أخرى: 1», and the details say «رؤية رموز القفل: لا، والمعتاد نعم»; and given an employee who is suspended and brought back, then there are two rows, and the second holds the temporary PIN as its other change.
- AC-5 Given ten wrong attempts in a row on سامر's PIN, some at the sign-in and some under «حسابي», then five rows say «محاولات دخول خاطئة» with the counts 5 to 9 and one says «توقف رمز الدخول» with 10, all with the person «غير معروف» and the sentence of screen 4 in the details, and there is none for the first four. Given the time of automatic sign-out is chosen again as it is, then no row is added; and given a stored entry with 5 before and after, then its row says «5 دقائق، لم يتغيّر». Given «الوقت الظاهر صحيح» is pressed, then its row says «لم يتغيّر».
- AC-6 Given سامر is renamed «سامر الحلبي» and suspended, then every earlier row shows «سامر الحلبي», the row of the change says «من سامر إلى سامر الحلبي», and the details of their adding say «الاسم: سامر».
- AC-7 Given an entry with an action this version does not know, then a row with the words of BR-8 stands at its place, its details open, and no key from the database is on the screen.
- AC-8 Given the code of the application, then an action that is written without a title, a line and a group makes the repository check fail; this is seen failing once on purpose.
- AC-9 Given everything above was done, when every row and every page of details is read, then none of the PINs that were used, temporary or own, no check value and no key from the database is found in them. The PINs of this test are chosen so that they equal no date, time, rate or count in it.

Who reads it, and that it stays

- AC-10 Given each of the four other roles, once with the usual and once with all twelve permissions, then no row «سجل العمليات» is under الإعدادات on either client, the page opened directly shows section 10 of S-001, and reading the log below the interface is refused.
- AC-11 Given a stored entry, when changing it, deleting it or replacing it by another with the same identifier is tried in the database, then each is refused and the entry is as before.
- AC-12 Given a program killed at random moments while it changes a permission, when it starts again, then the change and its entry are both there or both absent, every time; and given it is killed during the fifth wrong attempt, after the attempt was counted, then after the next start the row with 5 is there once.

Finding something

- AC-13 Given acts of three people and wrong attempts on the PIN of one of them, when this person is chosen, then exactly the rows they did and those attempts are shown; a second employee with the same name is not mixed in; and a suspended person can be chosen.
- AC-14 Given each of the four groups, when it is chosen, then exactly the rows with a change of that group are shown, and bringing somebody back stands under «الموظفون والصلاحيات» and under «رموز الدخول».
- AC-15 Given it is the evening of 24 December in the shop's time zone, with a row at 00:00 and one at 23:59 of 24 November, 25 November, 17 December, 18 December and 23 December, and one at 00:00 of 24 December, then «اليوم» shows only the last; «آخر 7 أيام» shows those from 18 December on and none of 17 December; «آخر 30 يومًا» shows those from 25 November on and none of 24 November; when midnight passes with «اليوم» open, its rows go; and a row with a time of 25 December, from a clock that ran ahead, is shown by all three.
- AC-16 Given all three are chosen, then only rows that fit all of them are shown; opening a row and going back keeps them; «إظهار الكل» sets them back; with nothing that fits, the message of screen 2 stands there; and when the page is opened again it shows everything.
- AC-17 Given 20,000 rows, when the page opens, then at most 200 of them are read before anybody scrolls; scrolling reaches the first row of the shop with none missing and none doubled; and a new entry that arrives meanwhile does not move what is being read.

Screens

- AC-18 Given every screen of this slice in each of its states (sections 1 to 4), then its approved image exists on a phone and on Windows, and it holds on a small phone with large text and in the smallest window. Letters of work devices, rates and times stand in the right order in both digit sets.
- AC-19 Given Windows and no mouse, when only `Tab`, `Enter` and `Esc` are used, then the owner can open the log, choose a person, open a row and come back to it.

Several devices

- AC-20 Given Android without a connection, when the owner changes a permission there and both devices then sync, then the log on Windows shows it with the person, the moment it was made and «هاتف» with its letter, while Android says «هذا الهاتف»; and the other way round with «حاسوب». This runs in the journey, `node scripts/e2e.mjs`.
- AC-21 Given three devices that act without a connection and sync in any order, then all three show the same rows in the same order; and a row made with a clock a day ahead has the time at which the server received it, with both times in its details. Given a shop on one device whose clock runs a day ahead, when a permission is changed, the clock is set right and another permission is changed, then the three rows stand in the order in which they were done, the newest first, the first change with the time the device showed and the last with the right one.
- AC-22 Given a database and a log written by the walking skeleton, by S-001 and by S-002, when this version opens each, then every earlier entry has its row and none says «عملية من نسخة أحدث»; this device tells its letter once, without a row in the log, also after several starts; its own rows say «هذا الهاتف» or «هذا الحاسوب»; entries of a device that has not been updated say «جهاز عمل آخر», and its letter once it has been; and a device with the previous version that receives the new record says that it needs an update and keeps working.

## Assumptions and clarifications

Decided by the owner on 2026-12-24, in the session that wrote this spec:

1. Only the owner reads the log (BR-1).
2. F-EMP-004 is `implemented` with this slice and `verified` with the passcode reveal in M4.
3. Q-13 (b): both a change of an item's price and a change of the exchange rate are in the log.
4. A work device is named by its letter and its kind (BR-11).

Chosen by the session, and waiting for the owner's approval together with this spec:

5. One row for one save, with a page of details (BR-2).
6. The titles, lines and groups of BR-4 and BR-5.
7. The way in is under الإعدادات, and nothing is added to the home.
8. Narrowing by person, kind and time, and no search by words.
9. A person's list also holds the wrong attempts on their PIN, although nobody knows who made them.
10. A person is shown with their present name (BR-7).
11. The work device's own time is named in the details when it was more than five minutes off (BR-9). The limit is the one of 0008.
12. A passcode is shown only after its entry is saved (BR-16). It binds M4.
13. Entries are kept for ever (BR-12). The operation log keeps them in any case (0009).
14. The list keeps the true order even when times stand out of order after a wrong clock (BR-9).
15. Two small corrections of what S-001 writes: an unchanged time of automatic sign-out is no longer written, and the entry of a wrong attempt cannot be avoided by closing the application (BR-5, BR-13).

Terms that the build adds to `GLOSSARY.md`: entry of the audit log (عملية), letter of a work device (حرف جهاز العمل). "Audit log" exists.

Not checked by this slice: a real cheap phone (0017), and whether owners look for something else than person, kind and time; nobody was asked.

## Definition of done

- Every acceptance check passes, with evidence in the "Verification record" below: the command and its output, or a screenshot.
- `node scripts/verify.mjs` passes.
- The screens were looked at as rendered, on both clients, and reviewed once by the `critic` subagent before the owner saw them.
- The `spec-reviewer` subagent reviewed the change against this file, and each finding was fixed or answered.
- `docs/progress/feature-status.json`, `docs/progress/STATUS.md` and `docs/progress/log.md` are updated. F-EMP-004 is `implemented` and not `verified`.
- Durable rules settled here are written to their home: BR-1, BR-2 and BR-12 to BR-18 in `docs/product/modules/12-staff-permissions.md`, with the table of BR-14 as what M2 to M4 still owe; the paragraph there about the two meanings of «تغيير السعر» is settled; the terms in `GLOSSARY.md`; changed components on their pages in `docs/design/components/`.
- The work is committed on the slice's branch and a pull request is open.

## Verification record

Filled in at close.

## As-built notes

Filled in at close.
