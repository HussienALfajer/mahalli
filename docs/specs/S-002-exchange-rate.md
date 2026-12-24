# S-002 The exchange rate and the currency engine

- Status: verified
- Approved: 2026-12-24
- Milestone: M1
- Delivers: F-CSH-002, F-CSH-003, F-CSH-004; and the calculation of F-CSH-001, which is completed by the first invoice in M3 (see "What becomes of F-CSH-001")
- Depends on: S-001; decision records 0006, 0007, 0008, 0009, 0012, 0014, 0015, 0016; constraints C-01, C-02, C-03
- Open questions touched: Q-02 (text of the SYP circular) and Q-13 (b) (the audit log also records exchange-rate changes), each with its working assumption
- Branch: feat/s-002-exchange-rate

## Goal

The owner, or whoever they allow, records the exchange rate in a few seconds, and the shop has one answer to "what is the dollar today", with a history nobody can change. The owner also decides how the shop handles its two currencies: which rate turns a USD price into pounds, how cash is rounded, and what a customer may see. Every later price, purchase and debt stands on this.

## In scope

- Recording a market rate and an official rate, by whoever holds «تغيير سعر الصرف», with a full history (F-CSH-002).
- «السعر لم يتغيّر», one press that confirms the rate for today, and a daily line on the home until somebody has recorded it.
- The rate in use: market or official, chosen by the owner, market at first.
- The calculation of F-CSH-001: a USD base price turned into a SYP price with the rate in use, returned together with the rate and its type, so that a line can keep them for good.
- What the customer sees, for each branch: «ليرة فقط», or pounds with the USD equivalent beside them (F-CSH-003).
- Cash rounding as a setting: step and direction (F-CSH-004).
- «المبلغ بالليرة القديمة» in an amount field: the migration tool of F-CSH-004, first used in the form of a trial entry.
- «أظهر المعادل بالليرة القديمة» for the whole shop (F-CSH-004).

## Out of scope

| Not here | Where it comes from |
|---|---|
| Invoice lines that store the frozen rate, the rounding line on an invoice, receipts and labels that obey «ما يراه الزبون» | M3, and M2 for labels. The spec of each cites BR-9 to BR-20 |
| What happens to a line of an unfinished invoice when the rate changes | The spec of the sale, M3. BR-11 only says that a made line never changes by itself |
| Hiding USD completely inside the shop (the second point of C-03) | The first screen that shows a cost, M2. Nothing shows one yet |
| Opening balances and import that use «المبلغ بالليرة القديمة» | M3 and M7 |
| Repricing goods by a new rate; rounding shelf prices to a neat figure | F-NEW-007, M2 |
| A rate for a third currency, such as the Turkish lira | F-CSH-005, M3, if shops ask. The table can hold it |
| Exchange-rate gain or loss | F-CSH-009, M3 |
| Fetching a rate from the internet | Never (C-02) |

### What becomes of F-CSH-001

Its row asks for a rate frozen on each invoice line, and no invoice exists before M3. The owner decided on 2026-12-24: the calculation is built and proven here, the feature is then `implemented`, and it becomes `verified` with the first invoice line in M3. The roadmap lists it under M3 for that reason. The row itself is unchanged.

## User stories

1. As the owner, I can record today's market rate in one field, so that prices follow what I pay.
2. As a branch manager, I can say with one press that the rate has not changed, so that nobody wonders whether it was forgotten.
3. As the owner, I can see who recorded which rate and when.
4. As an accountant, I can read the rates without being able to change them.
5. As the owner, I can choose which rate the shop prices with, how cash is rounded and what customers see.
6. As somebody with a paper ledger in old pounds, I can type the old figure and see what will be saved.

## Business rules

### The rates

- BR-1 A rate says how many new pounds equal 1 USD. It has a type, market or official, and is recorded by a person at a moment. It is greater than 0, at most 1,000,000, and typed with at most two decimals.
- BR-2 A rate counts from the moment it is saved. It cannot be dated back or ahead, and is never changed or deleted. A mistake is corrected by recording the right rate; both stay in the history.
- BR-3 The latest rate of a type is the one that counts for that type. The two types do not influence each other.
- BR-4 One save may record one type or both. Both are saved or neither.
- BR-5 «السعر لم يتغيّر» records the rate in use once more with the same value. It is offered only when a rate in use exists and none was recorded today.
- BR-6 **"Today"** is the business day of the shop's time zone (0008). The moment of a rate, in "recorded today", in the history and after «منذ», is the one at which it counts as made (0009, point 10), so a clock that ran ahead does not put a rate into tomorrow.
- BR-7 The application asks before saving when a rate is the first of its type, or differs from the latest of its type by **more than 10%** of the latest. From 157.50: 173.25 is saved at once, 173.26 asks. When the new rate divided by 100 is within 10% of the latest, the question also says what it would be in new pounds.
- BR-8 Who may do what:

  | | Owner | Others |
  |---|---|---|
  | Record a rate, «السعر لم يتغيّر» | yes | with «تغيير سعر الصرف» |
  | See the rates and their history | yes | with «تغيير سعر الصرف» or «رؤية الكلفة والربح» |
  | The settings of BR-12, BR-14, BR-17 and BR-20 | yes | no |

  These hold when the change is saved, not only by hiding a button (S-001, BR-9 and BR-10).

### From USD to pounds

- BR-9 A price in pounds is the USD base price of one piece × the rate in use, rounded once to the piastre, half away from zero, and only then multiplied by the quantity (0007).
- BR-10 The result carries the original USD price, the rate and the type of the rate. Without a rate in use there is no result: the price is «لم يُسعَّر», never 0 and never an older guess.
- BR-11 A result never changes afterwards, whatever rate or setting is saved later. A reversal copies its amounts with the opposite sign.
- BR-12 The rate in use is market or official. It belongs to the shop, is market at first, and a type without any rate cannot be chosen.

Worked numbers, confirmed by the owner on 2026-12-24. Market rate 157.50, cash to the nearest 10:

| | Calculation | Result |
|---|---|---|
| A device, base price 130 $ | 130 × 157.50 | 20,475 ل.س |
| A screen protector, base price 1.25 $ | 196.875, rounded | 196.88 ل.س |
| Three of them | 3 × 196.88, not 3.75 $ × 157.50 = 590.63 | 590.64 ل.س |
| Total | | 21,065.64 ل.س |
| Paid in cash | nearest 10 | 21,070 ل.س, difference +4.36 |
| The market rate becomes 160.00 | the line made before | still 20,475 ل.س at 157.50 |
| | a new line for the same device | 20,800 ل.س at 160.00 |

### Cash rounding

- BR-13 Rounding applies only to what is settled in cash, and returns the rounded amount and the difference as two values. Amount + difference = rounded amount, always (0007, point 7).
- BR-14 The setting for pounds has a direction, to the nearest, up, down or off, and a step of 10, 25, 50 or 100. At first: to the nearest 10, with exactly half going up. The steps are data. USD is not rounded.
- BR-15 A negative amount is rounded like the positive one of the same size, so an amount and its reversal cancel.

  | 21,065.64 ل.س | Nearest | Up | Down |
  |---|---|---|---|
  | 10 | 21,070 (+4.36) | 21,070 (+4.36) | 21,060 (−5.64) |
  | 25 | 21,075 (+9.36) | 21,075 (+9.36) | 21,050 (−15.64) |
  | 50 | 21,050 (−15.64) | 21,100 (+34.36) | 21,050 (−15.64) |
  | 100 | 21,100 (+34.36) | 21,100 (+34.36) | 21,000 (−65.64) |

  Off: 21,065.64 with no difference. Nearest 10 for 1,575 gives 1,580; for 4.99 it gives 0, which the sale screen has to point out (0007).

### What the customer sees

- BR-16 It is a setting of the branch with two values: «ليرة فقط», the default for every branch, and «ليرة ومعها المعادل بالدولار». Price and sale are in pounds in both.
- BR-17 Only the owner changes it. The second value asks first, with the warning of screen 6. The application never proposes it.
- BR-18 The equivalent is the amount in pounds that the customer sees, converted with the rate and type kept with it, rounded to the cent, in brackets after the pounds: `15,750 ل.س (100 $)`. 196.88 ل.س at 157.50 gives 1.25 $. An amount without exactly one kept rate is written in pounds only: a fixed local price has none, and a total of lines made at 157.50 and 160.00 has two.
- BR-19 One function writes a price for a customer, and it obeys the setting. Every later receipt, label, list and message uses it.

### Old pounds

- BR-20 «أظهر المعادل بالليرة القديمة» belongs to the shop and is off at first. While it is on, an amount in pounds that stands alone on a screen has its value × 100 below it. It never appears in columns and lists, in USD amounts, or on anything printed or sent.
- BR-21 With «المبلغ بالليرة القديمة» on, what is typed is divided by 100 and saved in new pounds, exactly. Old pounds are whole numbers; decimals are refused. 2,550,050 old is 25,500.50 new.
- BR-22 Only fields for old balances have this option, never one of a sale. In this slice that is the amount of a trial entry, which stands in for them. It is off each time a form is opened, except in a draft that was left with it on. The saved record does not differ from one typed in new pounds.

### Audit log

- BR-23 Written with who, when, on which device, and the value before and after: each rate recorded, by type, «السعر لم يتغيّر» included; the rate in use; the cash rounding; what the customer sees; the switch for old pounds.

## Data

| Record | Kind | When two devices change it offline |
|---|---|---|
| Rate: type, currency, value, who, when | Insert-only | All stay. The one made last counts for its type on every device (0009, point 10, for a clock that runs ahead). The history shows both with their names; there is no further notice |
| Rate in use, cash rounding (direction and step together), the switch for old pounds: of the shop | Changes, with its history | The later change counts. Only the owner changes them, so there are never two people to tell |
| What the customer sees: of the branch | Changes, with its history | The same |
| Audit entry | Insert-only | Both stay |

- A device goes on with the rate it knows until a newer one arrives. What was priced meanwhile stays as it was priced (BR-11).
- Every synced record carries the branch (F-BRN-001).
- A shop that existed before this slice has no rate and the first values of BR-12, BR-14, BR-16 and BR-20.
- A device with the previous version that receives the new records says that it needs an update and keeps working (0009, point 14).

## Screens and states

`{…}` is filled in by the application. Rates always show two decimals. Digits follow 0012. Strings that exist in `app_ar.arb` are used as they are.

### 1. The way in

- **Home, Windows:** the button «سعر الصرف» in the row of jobs, for whoever may see the rates (BR-8).
- **Home, phone:** the same button for the owner and a branch manager who may see the rates. For everybody else who may, it stands under «المزيد», in «أعمال أخرى» (0016, point 5).
- It has an edge and is not black: the black button is kept for the main job of 0016, which does not exist yet.
- **A line under «ينتظرك اليوم»**, for whoever may record a rate, while no rate in use was recorded today. It has no count and opens the page of the rate:
  - «سعر الصرف لم يُحدَّث اليوم», below it «آخر سعر: {rate} ل.س، {date}», with its own button «السعر لم يتغيّر». Pressing it answers with the short message «سُجّل أن السعر لم يتغيّر», and the line goes.
  - With no rate at all: «لم يُسجَّل سعر الصرف بعد», below it «به تُحسب الأسعار التي أساسها بالدولار.», without the button.
  - With a rate of the other type only: «{type} لم يُسجَّل بعد», for example «سعر السوق لم يُسجَّل بعد», the same second line, without the button.
- The line comes when the day changes also while the application is open.

### 2. سعر الصرف

- Title «سعر الصرف». The rate in use as the largest number, `157.50 ل.س`, above it «سعر السوق» or «السعر الرسمي» with «المعتمد للتسعير», below it «لكل 1 $»، «منذ {date} {time}، سجّله {name}».
- Below: «ما أساسه 100 $ يُسعَّر بـ {amount} ل.س».
- The other type in one line: «السعر الرسمي: {rate} ل.س، منذ {date}», or «السعر الرسمي: لم يُسجَّل بعد». When the market rate is the other one, «سعر السوق» stands there.
- While «أظهر المعادل بالليرة القديمة» is on: below the large number «{amount} بالليرة القديمة».
- Black button «سعر جديد» (`F3` on Windows) and, when BR-5 allows it, «السعر لم يتغيّر». Neither is there for somebody who may only look.
- «السجل», the newest first: التاريخ، الوقت، النوع، السعر (ل.س)، سجّله. A table on Windows, rows on a phone. Above it: «السعر المسجَّل لا يُعدَّل ولا يُحذف. إن أخطأت فسجّل السعر الصحيح.»
- Empty: «لم يُسجَّل سعر الصرف بعد»، «سجّل كم ليرة جديدة يساوي الدولار الواحد.» For somebody who may only look: «يسجّله المالك أو من يسمح له.»
- The type in use has no rate but the other has one: the large number is absent, and in its place «سعر السوق لم يُسجَّل بعد، وهو المعتمد للتسعير.»
- Loading: grey bars. Offline: the sync line only.
- Not read: «تعذّر عرض سعر الصرف»، «الأسعار محفوظة ولم تُحذف. أغلق التطبيق وافتحه من جديد.»
- Permission taken away while this page or screen 3 is open: section 10 of S-001, with the second sentence «يحتاج فتحها إلى صلاحية. اطلبها من المالك إن كنت تحتاجها.», because this page follows a permission and not a role.

### 3. سعر جديد

- Two fields, the type in use first: «سعر السوق (ل.س لكل 1 $)» and «السعر الرسمي (ل.س لكل 1 $)». Both start empty. Help: «السعر الآن: {rate}. اتركه فارغًا إن لم يتغيّر.», or «لم يُسجَّل بعد.»
- Below a field that holds a readable rate, whatever the switch of BR-20 says: «{amount} بالليرة القديمة». Somebody who typed old pounds sees it at once.
- Button «حفظ السعر». Both empty: «اكتب سعرًا واحدًا على الأقل.»
- Refused below the field: 0 «اكتب سعرًا أكبر من صفر.»; more than BR-1 allows «هذا السعر أكبر مما يمكن حفظه. راجع عدد الأصفار.»; more than two decimals «للسعر خانتان عشريتان على الأكثر، مثل: 157.50»; letters or a number with two readings: the existing messages for amounts, with 157.50 as the example. A point followed by exactly three digits has two readings (0012), so 157.555 gets that message.
- The question of BR-7, title «تأكد من السعر», one sentence for each rate that asks:
  - first of its type: «{type}: {new} ليرة جديدة لكل دولار، أي {old} بالليرة القديمة.»
  - far from the latest: «{type}: كان {latest}، والجديد {new}، أعلى بنسبة {percent}%.» or «أقل بنسبة». The percentage is a whole number.
  - near 100 times the latest, in addition: «إن كتبته بالليرة القديمة فهو بالجديدة {value}.»
  - buttons «حفظ السعر» and «تعديل».
- Saved: back to the page of the rate, short message «حُفظ السعر». Not saved: «لم يُحفظ السعر», with the existing text about free space.
- Wrong clock: refused as for a trial entry, with the band and «ضبط الوقت»; what was typed stays.
- Leaving with something typed asks, as in S-001.

### 4. العملة, under الإعدادات

A row «العملة» after «الموظفون», for the owner only, second line «{type}، والنقد {rounding}» with the strings of the table: «سعر السوق، والنقد لأقرب 10», «سعر السوق، والنقد بلا تقريب». Its page has four rows:

| Row | Second line | Opens |
|---|---|---|
| السعر المعتمد | «سعر السوق» or «السعر الرسمي» | screen 5 |
| تقريب النقد | «لأقرب {step}»، «للأعلى بخطوة {step}»، «للأدنى بخطوة {step}» or «بلا تقريب» | screen 7 |
| ما يراه الزبون | «ليرة فقط» or «ليرة ومعها المعادل بالدولار» | screen 6 |
| أظهر المعادل بالليرة القديمة | «على الشاشة فقط، تحت المبلغ الكبير. لا يُطبع.» | nothing: a switch, saved at once with «حُفظ» |

Every choice on screens 5 to 7 is saved when it is chosen, with the short message «حُفظ», as for «الخروج الآلي». Not saved: «لم تُحفظ التغييرات», with the existing text about free space, and the old choice stays marked. On screens 4 to 7: loading is grey bars, offline is the sync line only, and nothing is ever empty, because each setting has a first value. Not read, on each of them: «تعذّر عرض إعدادات العملة»، «الإعدادات محفوظة ولم تُحذف. أغلق التطبيق وافتحه من جديد.»

### 5. السعر المعتمد

- «به يُحسب سعر البيع بالليرة لكل ما أساسه بالدولار.» Two choices, each with its latest rate: «سعر السوق»، «السعر الرسمي».
- A type without a rate cannot be chosen and says «سجّل هذا السعر أولًا.»
- Choosing the other one asks: «اعتماد {type}؟»، «ما أساسه 100 $ يصبح {new} ل.س بدل {old} ل.س. الفواتير السابقة لا تتغيّر.»، buttons «اعتماد» and «رجوع». When the present type has no rate, the first sentence is «ما أساسه 100 $ يُسعَّر بـ {new} ل.س.»

### 6. ما يراه الزبون

- «يسري على الفواتير والإيصالات والملصقات والرسائل. البيع بالليرة في الحالتين.»
- Two choices, each with a sample line: «ليرة فقط» `15,750 ل.س`; «ليرة ومعها المعادل بالدولار» `15,750 ل.س (100 $)`. The sample uses the rate in use, and 157.50 when there is none.
- The second asks: «إظهار الدولار للزبون؟»، «تعميم 16 كانون الأول 2026 يُلزم المحلات بعرض الأسعار بالليرة ويمنع التسعير والإعلان والبيع بعملة أخرى. استشر محاميًا أو محاسبًا قانونيًا قبل ذلك. القرار ومسؤوليته على المحل.»، buttons «إظهار الدولار» and «رجوع». Going back to «ليرة فقط» does not ask.

### 7. تقريب النقد

- «يُقرَّب ما يُدفع نقدًا فقط، ويظهر الفرق سطرًا مستقلًا في الفاتورة.»
- The direction: «للأقرب»، «للأعلى»، «للأدنى»، «بلا تقريب». The step: «10»، «25»، «50»، «100», absent while «بلا تقريب» is chosen and unchanged when rounding comes back.
- An example that follows the choice: «مثال: {amount} ل.س تُدفع {rounded} ل.س، والفرق {difference} ل.س», with 21,065.64; with «بلا تقريب»: «مثال: {amount} ل.س تُدفع كما هي».

### 8. The form of a trial entry

- Below the amount a switch «المبلغ بالليرة القديمة». While it is on, the label of the field is «المبلغ (ليرة قديمة)», its example a whole number, and below a readable amount stands «يُحفظ {amount} ل.س».
- What was typed stays when the switch is pressed, and is read the new way.
- Decimals while it is on: «اكتب الليرة القديمة دون كسور، مثل: {example}»

## Edge cases

| Case | What happens |
|---|---|
| Power cut while a rate is saved | Saved whole, both types included, or not at all |
| The owner records 158 on one device and a manager 156 on another, both offline | After sync both stand in the history on both devices, and the one made last counts on both. If the clock of one ran ahead, its rate counts as made when the server received it, and may win although it was made first; the next rate recorded corrects it |
| A rate arrives while «سعر جديد» is open | «السعر الآن» shows the new one, what was typed stays, and BR-7 compares with the new one |
| «السعر لم يتغيّر» with a wrong clock, or when saving fails | As in the form: the band with «ضبط الوقت», or «لم يُحفظ السعر» with the text about free space. The line and the button stay |
| A rate for today arrives while the line of the home is shown | The line goes. A press on «السعر لم يتغيّر» that comes too late records nothing |
| «السعر لم يتغيّر» pressed twice quickly | One record |
| Rate typed in old pounds, 15,750 | The line below shows 1,575,000 old, and the question of BR-7 names 157.50 |
| Midnight in the shop with the application open | The line comes back |
| The clock of the device is wrong | No rate is saved until it is right (0008) |
| Somebody loses «تغيير سعر الصرف» while the form is open | Section 10 of S-001; nothing is saved |
| The rate in use is changed to a type whose rate is weeks old | Allowed. The line on the home says that it was not updated today |
| An amount so large that the result does not fit | The calculation refuses it; it never wraps around |

## Acceptance checks

The rates

- AC-1 Given a shop without a rate, when the owner records 157.50 for the market and 134.50 for the official rate in one save and confirms, then both stand in the history with date, time, type and name; the large number is 157.50 under «سعر السوق»; and «ما أساسه 100 $ يُسعَّر بـ 15,750 ل.س» stands below it.
- AC-2 Given a market rate of 157.50, when 160.00 is recorded, then 160.00 counts, 157.50 is still in the history, the official rate is unchanged, and an attempt to change or delete a stored rate in the database is refused.
- AC-3 Given a shop whose latest market rate is 157.50, a fresh one for each value, when 173.25, 141.75, 173.26, 141.74 or 15,750 is entered, then the first two are saved without a question and the other three ask; the question for 15,750 says «أعلى بنسبة 9,900%» and names 157.50 in new pounds; and «تعديل» leaves the form as it was and saves nothing. Given 157.50 typed in the open form, when 120.00 arrives from another device, then the help names 120.00, what was typed stays, and saving asks.
- AC-4 Given the form, when nothing, 0, 1,000,000.01, 157.5555, 157.555, `1.500`, `1,5` or letters are entered, then nothing is saved and the message of screen 3 stands there; and `١٥٧٫٥٠` is read as 157.50.
- AC-5 Given each of the five roles with the usual permissions, and a seller to whom «تغيير سعر الصرف» was given, when recording a rate and each setting of BR-8 is tried below the interface, then exactly what BR-8 allows is saved and every other attempt is refused and leaves no record; and on both clients exactly those who may see the rates find the way in, where screen 1 says. The accountant finds the page without buttons. When the permission is taken away with the form open, the form is replaced as screen 2 says and nothing is saved.
- AC-6 Given a rate in use recorded yesterday at 23:59 in the shop's time zone, when the clock passes midnight with the home open, then the line appears for whoever may record a rate and for nobody else; one press on «السعر لم يتغيّر» records the same value once, also when pressed twice, and the line goes. An official rate recorded today does not remove the line while the market rate is in use; with only an official rate the line is «سعر السوق لم يُسجَّل بعد», without the button. A press that comes after a rate for today has arrived records nothing.
- AC-7 Given a program killed at random moments while it saves both types, when it starts again, then either both are there or neither.
- AC-8 Given a device with a wrong clock, when a rate is saved, then it is refused with «ضبط الوقت» and nothing typed is lost; «السعر لم يتغيّر» is refused the same way on the home and on the page of the rate, and the line stays. Given a full disk, all three say «لم يُحفظ السعر».

From USD to pounds

- AC-9 Given the market rate 157.50, then the prices of 130 $ and 1.25 $ and of three pieces at 1.25 $ are 20,475, 196.88 and 590.64 ل.س, each with the original price, the rate 157.50 and the type market; and a price that does not fit in the money type is refused, never wrapped around.
- AC-10 Given the price of 130 $ made at 157.50, when 160.00 is recorded, the official rate is put in use, or any other setting is changed, then that result is still 20,475 at 157.50, market; a new one at the market rate 160.00 is 20,800; and the reversal of the first is −20,475 at 157.50.
- AC-11 Given no rate of the type in use, then asking for a price gives "no price" and neither 0 nor the other type; and «السعر الرسمي» without a rate cannot be put in use, neither on the screen nor below it.
- AC-12 Given rates 157.50 and 134.50, when the owner chooses «السعر الرسمي», then the question names 13,450 and 15,750; after «اعتماد» the page of the rate shows 134.50 as the large number, and after «رجوع» nothing has changed.

Settings of the currency

- AC-13 Given 21,065.64 ل.س, then every cell of the table in BR-15 and "off" give exactly those amounts and differences; 1,575 gives 1,580 and 4.99 gives 0 at the first setting; and for 100,000 random amounts and every setting, amount + difference = rounded amount, the rounded amount is a multiple of the step unless rounding is off, and the negative amount gives the exact opposite.
- AC-14 Given screen 7, when each direction and each step is chosen, then the example shows the values of BR-15, the choice is there after a restart, and the step is unchanged after «بلا تقريب» and back.
- AC-15 Given a new shop, and a shop from before this slice, then each branch has «ليرة فقط»; and the function of BR-19 writes 15,750 ل.س without any USD. When the owner chooses the other value, the warning of screen 6 comes first; «رجوع» leaves «ليرة فقط»; after «إظهار الدولار» the function writes `15,750 ل.س (100 $)`, and 196.88 at 157.50 as `196.88 ل.س (1.25 $)`; a fixed amount without a rate, and a total of lines at 157.50 and 160.00, are written in pounds only; and going back does not ask.
- AC-16 Given «أظهر المعادل بالليرة القديمة» is off, then no old amount appears outside the form of a new rate and the field of BR-21. When it is on, 157.50 on the page of the rate has 15,750 below it, and no list, column, USD amount or text for a customer has one; and the setting arrives on the other work device.
- AC-17 Given the form of a trial entry with «المبلغ بالليرة القديمة» on, when 2,550,050 is typed, then «يُحفظ 25,500.50 ل.س» stands below it, the saved entry is 25,500.50 on both devices after a sync, and with 255.5 the message of screen 8 stands there. With the switch off, 2,550,050 is saved as 2,550,050. A draft that was left keeps the switch; any other new form opens with it off.
- AC-18 Given 100,000 random whole amounts in old pounds, then new × 100 is the amount that was typed, without exception.
- AC-19 Given everything above was done, then the audit log holds one entry for each event of BR-23 with who, on which device, before and after, and none for an attempt that was refused.

Screens

- AC-20 Given every screen of this slice in each of its states (sections 1 to 8), with the questions, then its approved image exists on a phone and on Windows, and it holds on a small phone with large text and in the smallest window. Rates, `$`, `%` and brackets stand in the right order in both digit sets.
- AC-21 Given Windows and no mouse, when only `Tab`, `Enter`, `F3` and `Esc` are used, then a rate can be recorded from the home on; and leaving the form with something typed asks first, on both clients.
- AC-22 Given a history of 2,000 rates, then the page opens and scrolls to the oldest one with nothing missing or doubled.

Several devices

- AC-23 Given Windows without a connection, when a rate is recorded there and both devices then sync, then the Android device shows it as the rate in use with its name and time, and its line on the home is gone; and the other way round. This runs in the journey, `node scripts/e2e.mjs`.
- AC-24 Given two devices without a connection, when 158 is recorded on one and 156 later on the other, and both sync in either order, then both show the same rate in use, 156, and both rates in the history; and when the clock of the first ran a day ahead, both show the same rate, 158, because it counts as made when the server received it, and a rate recorded after the sync wins on both. When the owner changed the rounding on both, both devices end with the later direction and step together.
- AC-25 Given a database and a log written by S-001, when this version opens them, then everything is there and the settings have their first values; and a device with the previous version that receives a new record says that it needs an update and keeps working.

## Assumptions and clarifications

Decided by the owner on 2026-12-24, in the session that wrote this spec:

1. F-CSH-001: the calculation now, the feature completed and verified with the first invoice in M3.
2. The market rate prices goods at first; the owner can change it (BR-12). Which rate the circular demands is not known (Q-02).
3. A line on the home every day until the rate is recorded, with «السعر لم يتغيّر» in one press. It stops no work.
4. The only other choice for customers is pounds with the USD equivalent, after a warning (BR-16, BR-17). There is no "USD only".
5. The migration tool is an option in an amount field, tried in the form of a trial entry (BR-21, BR-22).
6. The equivalent in old pounds is one setting for the shop, off at first, on screens only and never in columns (BR-20).
7. Only the owner changes the settings of the currency (BR-8).
8. The worked numbers above.

Chosen by the session, and approved by the owner together with this spec on 2026-12-24:

9. A rate counts at once, is never dated back or changed, and only a new one corrects it (BR-2).
10. The question at the first rate and above 10% (BR-7).
11. Whoever sees cost may read the rates (BR-8), so an accountant can.
12. The steps 10, 25, 50 and 100, the notes that circulate (BR-14; 0007 names the notes).
13. The final string «أظهر المعادل بالليرة القديمة», the longer of the two that the report uses.
14. A customer sees no USD equivalent beside an amount without exactly one rate (BR-18).
15. Two people who record different rates offline get no notice; the history shows both (0009 keeps every rate and asks for no notice).

Q-13 (b) is followed: rate changes are in the audit log. F-EMP-004 itself stays with its own slice.

Terms that the build adds to `GLOSSARY.md`: market rate (سعر السوق), official rate (السعر الرسمي), rate in use (السعر المعتمد), base price (سعر الأساس), cash rounding (تقريب النقد), rounding difference (فرق التقريب), what the customer sees (ما يراه الزبون).

Not checked by this slice: the text of the circular (Q-02), whether shops round as BR-14 does, and a real cheap phone (0017).

## Definition of done

- Every acceptance check passes, with evidence in the "Verification record" below: the command and its output, or a screenshot.
- `node scripts/verify.mjs` passes.
- The screens were looked at as rendered, on both clients, and reviewed once by the `critic` subagent before the owner saw them.
- The `spec-reviewer` subagent reviewed the change against this file, and each finding was fixed or answered.
- `docs/progress/feature-status.json`, `docs/progress/STATUS.md` and `docs/progress/log.md` are updated. F-CSH-001 is `implemented` and not `verified`.
- Durable rules settled here are written to their home: BR-1 to BR-22 in short form in `docs/product/modules/11-cash-currency.md`, with what M2 and M3 still owe to F-CSH-001 and C-03; the terms in `GLOSSARY.md`; changed components on their pages in `docs/design/components/`.
- The work is committed on the slice's branch and a pull request is open.

## Verification record

Run on 2026-12-24 on the branch `feat/s-002-exchange-rate`. Tests are named after the check they prove; the whole suite ran with `node scripts/verify.mjs`.

| Command | Result |
|---|---|
| `node scripts/verify.mjs` | OK: 457 tests (rules 85, sync 14, data 102, server 15, client 241), format, analysis, and the builds of the server, Windows and Android. Before the slice there were 323, and none was taken away |
| `node scripts/e2e.mjs --avd Medium_Phone_API_36.1` | "OK: the journey passed on Windows and on Android, each as the first and as the second work device", 223 seconds. An earlier run failed because its Windows window was minimised; in this one it was kept drawn |
| The program of S-001, taken from `main`, given a rate recorded by this version | It stopped with `needsUpdate`, went on issuing entries, and its entries reached the other device. Run once by hand, not part of the suite |
| Release builds in use | On Windows and on an emulator, joined through a trial server on this machine: `docs/specs/evidence/S-002/`: `windows-first-rates.png`, `windows-old-pounds-question.png`, `android-rate-saved-offline.png` (a rate saved with the network off, old pounds switched on from Windows), `windows-shows-the-phones-rate.png` (the same rate after the network came back), opened and judged |

| Check | Evidence | Result |
|---|---|---|
| AC-1, AC-2 | `packages/data/test/currency_book_test.dart`, and through the screens in `apps/client/test/exchange_rate_test.dart` | passed |
| AC-3, AC-4 | `packages/rules/test/currency_test.dart`, the same data test, `exchange_rate_test.dart` | passed |
| AC-5 | `packages/rules/test/currency_test.dart`; `currency_book_test.dart` tries each of the five roles and the seller with the permission below the interface; `exchange_rate_test.dart` | passed |
| AC-6, AC-8 | `currency_book_test.dart`, `exchange_rate_test.dart` | passed |
| AC-7 | `packages/data/test/kill_rates_test.dart`: a program killed at random moments | passed |
| AC-9, AC-13, AC-18 | `packages/rules/test/currency_test.dart`, with 100,000 random amounts each for AC-13 and AC-18 | passed |
| AC-10, AC-11 | `packages/rules/test/currency_test.dart`, `currency_book_test.dart`; the screen of AC-11 in `apps/client/test/currency_settings_test.dart` | passed |
| AC-12, AC-14, AC-15 | `currency_book_test.dart`, `currency_settings_test.dart`; the function of BR-19 in `packages/rules/test/currency_test.dart` | passed |
| AC-16, AC-17 | `currency_settings_test.dart`; the other device in `currency_book_test.dart` | passed |
| AC-19 | `currency_book_test.dart` | passed |
| AC-20 | `apps/client/test/currency_screens_{phone,desktop,small,window}_test.dart`; images under `apps/client/test/approved/`, each opened | passed |
| AC-21, AC-22 | `exchange_rate_test.dart` | passed |
| AC-23 | the journey: "no rate on the other", "rate", "rate is there", in both directions | passed |
| AC-24 | `currency_book_test.dart`, in both orders, with the right clock and with one a day ahead | passed |
| AC-25 | `packages/data/test/earlier_version_test.dart`, on a database and a log written by S-001; the format of the new records in `currency_book_test.dart`, a device that meets a newer format in `sync_test.dart`, and the run with the old program above | passed |

Reviews, one round each. The `critic` had eleven findings on the rendered screens. Corrected: the black button stood on saving a rate that is probably in old pounds, now on «تعديل»; the value in use was greyed when it had no rate; «سعر جديد» was offered while the rates could not be read; numbers and dates broke across lines; the band of a failed save stood in the wrong place; one example for old pounds instead of two; the weight of the label of a switch; two images were taken in the wrong position. Not taken over, because they change approved strings or screens, and left to the owner:

- The page of the rate does not say in words that its rate is not of today; only the line of the home does.
- «منذ» after «السعر لم يتغيّر» names the time of the confirmation, which can be read as the time of a change, and the history does not mark a confirmed rate.
- The button «السعر لم يتغيّر» on the home does not carry the value; the line above it does.
- A first rate that is far too large gets the ordinary question of BR-7 only, and «سجّل هذا السعر أولًا.» does not lead to the form.

The `spec-reviewer` had ten findings, none of them a wrong amount, a lost record or a broken permission. Corrected, each with a test: «لم يُحفظ السعر» stayed after a rate had been recorded another way; midnight in the first seconds after opening did not bring the line, and the test for it had gone back in time and hidden that; rates that cannot be read hid every other line of the home; the question before another rate in use could name a price that had changed meanwhile; the data layer took a rate with more than two decimals. Added: the tests for AC-17 on two devices, for the format in AC-25 and for a rate in use that is weeks old, and the missing images of AC-20. The tenth is the first point under "As-built notes".

Not checked: a real cheap phone (0017), daylight, a screen reader, a person from a shop, the text of the circular (Q-02), whether shops round as BR-14 does.

## As-built notes

- **BR-14 says that the steps are data.** The direction and the step that a shop chose are data, and a device applies any step that another one sends. The list of the four that are offered is in the code, `CashRounding.steps`: if a new note appears, offering its step needs an update of the application.
- Two headings were added on the screen of rounding, «الاتجاه» and «الخطوة (ل.س)», because the two groups of choices could not be told apart without them.
- «السعر لم يتغيّر» stands inside the panel of the rate on its page, so that the page has one black button.
- When a rate looks like old pounds, «تعديل» is the black answer and «حفظ السعر» the outlined one.
- While the rates cannot be read, the page of the rate offers no «سعر جديد»; the home then says so to whoever may record a rate, and shows its other lines.
- The rules are in `docs/product/modules/11-cash-currency.md`, with what M2, M3 and M7 still owe; the terms in `GLOSSARY.md`; the components on their pages in `docs/design/components/`.
