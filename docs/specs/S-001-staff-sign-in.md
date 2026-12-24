# S-001 Staff, sign-in, permissions, and the frame of the application

- Status: verified
- Approved: 2026-12-24
- Milestone: M1
- Delivers: F-EMP-001, F-EMP-002, F-EMP-003
- Depends on: decision records 0004, 0005, 0009, 0011, 0012, 0014, 0015, 0016; constraints C-02, C-08; the walking skeleton
- Open questions touched: Q-10 (cheap phones and old computers), with its working assumption
- Branch: feat/s-001-staff-sign-in

## Goal

The owner adds the people of the shop, gives each a ready-made role, and adjusts what each may do. Everyone signs in with a PIN that nobody else knows, on any work device and without a connection, so that every later record carries the right name. Around this stands the frame that every later screen uses: the menu, the bar, the home and the feature switches.

## In scope

- Five roles, and twelve permissions for each employee that start from the role (F-EMP-001, F-EMP-002).
- Adding, changing, suspending and bringing back an employee, by the owner, and by a branch manager within limits.
- A temporary PIN made by the application; choosing one's own PIN at the first sign-in; changing it later (F-EMP-003).
- Automatic sign-out after a time that is set for each work device (F-EMP-003).
- The side menu on Windows, the bar and «المزيد» on a phone, a home for each role, back on Android, `Esc` and `F3` on Windows (0016).
- The five feature switches of release 1 as data about the shop, asked by the menu, the bar, the home and the list of permissions (0015).
- The first two lines of «ينتظرك اليوم»: a PIN that stopped, and permissions that two people changed at the same time.

## Out of scope

| Not here | Where it comes from |
|---|---|
| The places البيع، الصيانة، المخزون، الشحن، الزبائن، المشتريات، الصناديق، التقارير | Each enters the menu with its first real screen, M2 to M7 (BR-24) |
| Search and scan on the home, and `F2`, `F6`, `F9` | The first slice with something to find, sell or finish |
| The buttons of the frequent jobs, and the black button of the home | Each with its feature |
| Today's figures | F-RPT-001, M7 |
| What a permission does inside a sale, a cash box or a ticket | The slice that builds the action (BR-10) |
| The amount of the discount limit | F-POS-005, M3 |
| Reading the audit log, and its entries about sales, stock and money | F-EMP-004, a later slice of M1. This slice writes its own entries (BR-21) |
| Approval by the owner's code | F-EMP-005, phase 2; the one case of phase 1 is F-POS-005 |
| Switching the user in the middle of an invoice | F-POS-013, phase 2 |
| The way back in for an owner who forgot the PIN | 0011 gives it to the recovery password, which D-12 settles before M3. No shop uses real data before that |
| A second owner, and handing the shop to another owner | Not in the approved scope. A partner is a branch manager with every permission |
| Longer PINs on request (0011, point 2) | Not yet placed in a slice |
| A screen to list and remove work devices | A later slice of M1 |
| Switching a group on or off for a shop, «أقسام مطفأة», and finishing open work (0015, points 7 to 9) | Switching: F-LIC-010, M7. The rest: with the first group that records something |

## User stories

1. As the owner, I can add a seller and tell them a temporary PIN, so that they work under their own name today.
2. As the owner, I can let one trusted seller do refunds without giving that to the others.
3. As a branch manager, I can give a seller who forgot their PIN a new one while the owner is away, and cannot give myself or anyone more than I have.
4. As an employee, I can choose a PIN that nobody else knows, on whichever work device I stand at, with no connection.
5. As the owner, I can suspend somebody who left and keep everything they recorded.
6. As anyone who works here, I see only what I may use, in the same place every time.

## Business rules

### Roles and permissions

- BR-1 The roles are المالك، مدير فرع، بائع، فني، محاسب. An employee has exactly one.
- BR-2 A shop has exactly one owner: the person who created it. The owner holds every permission, and cannot be suspended or given another role.
- BR-3 There are twelve permissions. Choosing a role sets all twelve to the usual values of this table; after that each can be switched for this employee alone.

  | | Permission, as shown | مدير فرع | بائع | فني | محاسب |
  |---|---|---|---|---|---|
  | 1 | رؤية الكلفة والربح | yes | no | no | yes |
  | 2 | البيع تحت السعر | yes | no | no | no |
  | 3 | الخصم فوق الحد | yes | no | no | no |
  | 4 | حذف فاتورة أو تعديلها | yes | no | no | no |
  | 5 | الاسترجاع | yes | no | no | no |
  | 6 | تعديل الكمية | yes | no | no | no |
  | 7 | فتح الصندوق وتسجيل مصروف | yes | no | no | yes |
  | 8 | رؤية مبيعات الآخرين | yes | no | no | yes |
  | 9 | رؤية الديون | yes | yes | no | yes |
  | 10 | تغيير سعر الصرف | yes | no | no | no |
  | 11 | رؤية رموز القفل | no | no | yes | no |
  | 12 | تصدير البيانات | no | no | no | no |

  Permission 4 names what the shop person asks for. What happens is a reversal entry or a credit note, never a deletion.
- BR-4 Changing the role of an employee sets all twelve again to the usual values of the new role, within BR-7. The form says so before saving.
- BR-5 The usual values are the starting point only. A later version that changes the table changes no existing employee.
- BR-6 **The owner** may add, change, suspend and bring back everybody else, and change their own name.
- BR-7 **A branch manager** may do the same with sellers, technicians and accountants only, with three limits. They cannot change the owner, another branch manager or themselves. They cannot give the role مدير فرع. A permission that the manager does not hold cannot be switched by them, on or off; when a manager adds an employee or changes a role, such a permission is off, even if it is usual for the role. Example: a manager with the usual permissions adds a technician; «رؤية رموز القفل» is off until the owner switches it on.
- BR-8 Sellers, technicians and accountants manage nobody.
- BR-9 These limits hold when the change is saved, not only by hiding a button.
- BR-10 A permission is asked on the device when the action is made (0011, point 9). Every later slice that builds an action of the table carries a check that the action is refused without its permission.
- BR-11 A change of role, permission or suspension takes effect at once on the device where it is saved, and on another device when it arrives, also for somebody who is signed in there.

### People

- BR-12 A name has 1 to 40 characters, without spaces at its ends. It is refused when an employee who is not suspended already has it.
- BR-13 An employee is never deleted. A suspended one is absent from the sign-in screen, cannot sign in and is signed out where they are working; everything they recorded keeps their name. Bringing them back always gives a new temporary PIN; their old one never works again.

### PIN and sign-in

- BR-14 The rules of 0011, points 1 to 9, hold unchanged: name and then PIN, 6 digits for the owner and 4 for everybody else, easy PINs refused, the waits, the stop after ten wrong attempts in a row.
- BR-15 The application makes the temporary PIN: 4 random digits that pass the rule for easy PINs. It is shown once, to the person who asked for it. It does not expire. A new one replaces it.
- BR-16 Somebody who signs in with a temporary PIN has to choose their own before anything else opens. It must differ from the temporary one. Until it is saved, the temporary PIN stays valid.
- BR-17 Everybody can change their own PIN after typing the present one. Wrong attempts there count together with those at the sign-in, with the same waits and the same stop; at the stop the person is signed out.
- BR-18 A new temporary PIN given to somebody who is signed in does not sign them out. It is asked for the next time.
- BR-19 The time of automatic sign-out is 1, 2, 5, 10, 15, 30 or 60 minutes, 5 at first. The owner and a branch manager set it. It belongs to this work device only.
- BR-20 Starting the application always asks for the PIN.

### Audit log

- BR-21 These are written, each with who, when, on which device, about whom, and the value before and after: employee added, renamed, role changed, each permission changed, suspended, brought back, temporary PIN given, own PIN changed, time of automatic sign-out changed. The entries about waits and stops exist already. No entry holds a PIN or its check value.

### Places, bar and home

- BR-22 The places and their order are those of 0016, point 1. A place is open to somebody as follows; everything else is absent for them.

  | Place | Open to | Switch |
  |---|---|---|
  | الرئيسية | everybody | |
  | البيع | the roles المالك، مدير فرع، بائع | |
  | الصيانة | the roles المالك، مدير فرع، بائع، فني | `repair` |
  | المخزون | every role | |
  | الشحن | the roles المالك، مدير فرع، بائع | `topup` |
  | الزبائن | whoever holds «رؤية الديون» | |
  | المشتريات | whoever holds «رؤية الكلفة والربح» | |
  | الصناديق | whoever holds «فتح الصندوق وتسجيل مصروف» | |
  | التقارير | whoever holds «رؤية الكلفة والربح» | |
  | الإعدادات | the roles المالك، مدير فرع | |

- BR-23 The bar on a phone shows الرئيسية, the places of the role by 0016, point 3, and «المزيد». For each of them that is absent, the next open place after it in the order of the table that is not yet in the bar joins; when there is none after it, the first one from the beginning. The places in the bar always stand in the order of the table. With every place built and the usual permissions this gives:

  | Role | Switches | In the bar, between الرئيسية and المزيد | Places under المزيد |
  |---|---|---|---|
  | المالك، مدير فرع | all on | البيع، الصيانة، المخزون | الشحن، الزبائن، المشتريات، الصناديق، التقارير، الإعدادات |
  | | `repair` off | البيع، المخزون، الشحن | الزبائن، المشتريات، الصناديق، التقارير، الإعدادات |
  | | `topup` off | البيع، الصيانة، المخزون | الزبائن، المشتريات، الصناديق، التقارير، الإعدادات |
  | | all off | البيع، المخزون، الزبائن | المشتريات، الصناديق، التقارير، الإعدادات |
  | بائع | all on | البيع، الصيانة، المخزون | الشحن، الزبائن |
  | | `repair` off | البيع، المخزون، الشحن | الزبائن |
  | | `topup` off | البيع، الصيانة، المخزون | الزبائن |
  | | all off | البيع، المخزون، الزبائن | none |
  | فني | all on, or `topup` off | الصيانة، المخزون | none |
  | | `repair` off, or all off | المخزون | none |
  | محاسب | any | الزبائن، الصناديق، التقارير | المخزون، المشتريات |

  `devices`, `used` and `software` change no place.
- BR-24 **A place that has no screen yet is absent**, for everybody, and counts as absent in BR-23. After this slice only الرئيسية and الإعدادات have one. So the bar shows الرئيسية، الإعدادات، المزيد to the owner and a branch manager, and الرئيسية، المزيد to everybody else. The same holds for the search field, a job button and a line on the home.
- BR-25 The home shows, under «ينتظرك اليوم», a line only when it counts something. This slice has two:

  | Line | Seen by | Counts | Opens |
  |---|---|---|---|
  | «رموز دخول متوقفة» | the owner; a branch manager for the people they manage | Employees who are not suspended and whose PIN stopped | The list of employees |
  | «صلاحيات غيّرها اثنان» | the owner | Employees with a difference that was not looked at (BR-28) | The list of employees |

### Feature switches

- BR-26 The keys are the five of release 1 in `docs/product/feature-switches.json`. Every shop has all five on, those created before this slice included. No screen shows or changes them.
- BR-27 While `repair` is off, the permission «رؤية رموز القفل» is absent from every list. Its value stays, and is there again when the switch is on. Switching any group off and on again changes no record.

### Two devices without a connection

- BR-28 When two people change the same role, the same permission or the suspension of one employee without seeing each other's change, and the results differ, the later one counts on every device (0009) and the owner is told. The notice stays, on every device, until the owner presses «اطّلعت» or changes that value again.

## Data

| Record | Kind | When two devices change it offline |
|---|---|---|
| Employee: name, role, twelve permissions, suspended or not, the PIN's check value, whether the PIN is temporary, whether it stopped | Changes field by field, with its history; never deleted | The later change of each field counts. For role, permissions and suspension the owner is told (BR-28). The PIN's check value and whether it is temporary change together, so that a temporary PIN can never pass for the person's own |
| That the owner has looked at a difference | Insert-only | Both stay; one is enough |
| Feature switches of the shop | Changes field by field; nothing in this slice changes them | The later change counts |
| Time of automatic sign-out | This work device only, does not sync | Cannot happen |
| Wrong attempts | This work device only, as today | Cannot happen |
| Audit entry | Insert-only | Both stay |

- Every synced record carries the branch (F-BRN-001).
- Records of the walking skeleton stay readable: whoever is the owner there is المالك here, and anybody else is a بائع with the usual permissions.
- A device with the previous version that receives the new records says that it needs an update and keeps working (0009, point 14).

## Screens and states

`{…}` is filled in by the application. Digits are Western (0012). Strings that exist in `app_ar.arb` and are not named here stay as they are. The component pages of `docs/design/components/` hold for all of them, and the menu, the bar, a line of the home and a row with a switch get pages of their own.

### 1. Frame

- **Windows:** the side menu at the start of the screen. The name of the shop, the open places with icon and word, and below them the person's name and role, signing out and the sync line. The open place has the black bar. When the window is too low, the places scroll and the part below them stays.
- **Phone:** at the top the title of the place and the sync line; at the bottom the bar.
- **«المزيد»**, a phone only: under «بقية الأقسام» the places that are not in the bar, absent when there are none; then the person, with «حسابي» and «تسجيل الخروج».
- On Windows, pressing the person's name opens «حسابي».
- The bands that exist for sync and for a wrong clock stand above the content of every place.
- **Back on Android:** one step back; from a place to الرئيسية; from there out of the application. `Esc` does the same on Windows and never closes the application.
- **Leaving a form with unsaved changes asks**, by back, by `Esc` and by choosing another place: «لم تُحفظ التغييرات»، «إن خرجت الآن ضاع ما كتبته.»، buttons «متابعة الكتابة» and «خروج دون حفظ».

### 2. الرئيسية

- Phone: the name of the shop, and below it «{name}، {role}». Windows: the title «الرئيسية».
- «ينتظرك اليوم» with the lines of BR-25. Each has an icon, its title, below it the name of the employee or, for more than one, «{name} وغيره», the number, and an arrow.
- Nothing waits: «لا شيء ينتظرك الآن.»
- Nothing waits and the owner is the only employee: «لا شيء ينتظرك الآن. تضيف موظفيك من «الإعدادات».»
- Loading: grey bars, by the rule of the design system. Offline: the sync line only.
- Not read: «تعذّر عرض ما ينتظرك»، «بياناتك محفوظة ولم تُحذف. أغلق التطبيق وافتحه من جديد.»

### 3. الإعدادات

Rows, in this order:

| Row | Second line | Seen by |
|---|---|---|
| الموظفون | «عدد من يعمل في المحل: {count}», the owner included and without the suspended; when the owner is alone: «أنت وحدك حتى الآن» | owner, branch manager |
| الخروج الآلي | the time that is set | owner, branch manager |
| ربط المحل بالخادم, or إضافة جهاز عمل once connected | | owner |
| الحركات التجريبية | «للتجربة فقط، وتزول لاحقًا» | owner, branch manager |
| تراخيص البرمجيات | | owner, branch manager |

The trial entries of the walking skeleton move here from the first screen and leave in M3. Their screens do not change.

**الخروج الآلي** is a page with the seven times: «دقيقة»، «دقيقتان»، «5 دقائق»، «10 دقائق»، «15 دقيقة»، «30 دقيقة»، «ساعة». Above them: «يخرج التطبيق إلى شاشة الأسماء إن لم يستعمله أحد هذه المدة. يخص {device} فقط.» with «هذا الهاتف» or «هذا الحاسوب». Choosing one saves it, with the short message «حُفظ».

### 4. الموظفون

- Title «الموظفون»، button «إضافة موظف» (`F3` on Windows).
- Each row: name, role, and a chip only where something asks for it: «رمز الدخول متوقف» (red), «راجع الصلاحيات» (amber, the owner only), «لم يدخل بعد» (muted, while the PIN is temporary).
- Order: those with the first two chips, then the owner, then by name. The suspended follow under the heading «موقوفون».
- Only the owner exists: below their row «لا موظفين بعد. أضف من يعمل معك ليدخل كل واحد باسمه.»
- Not read: «تعذّر عرض الموظفين»، «بياناتهم محفوظة ولم تُحذف. أغلق التطبيق وافتحه من جديد.»

### 5. إضافة موظف

- «اسم الموظف», with the help «كما يظهر على شاشة الدخول».
- «الدور»: «مدير فرع» «يدير العمل والموظفين»، «بائع» «يبيع ويستلم الصيانة»، «فني» «يصلح الأجهزة»، «محاسب» «الصناديق والحسابات». None is chosen at first. A branch manager does not see «مدير فرع».
- «الصلاحيات»: twelve rows with a switch. Before a role is chosen: «اختر الدور أولًا، وتظهر صلاحياته المعتادة.»
- A permission that this manager may not switch shows «نعم» or «لا» instead of a switch, and below its name «يمنحها المالك فقط».
- Button «إضافة الموظف». When it cannot be pressed it says why: «اكتب اسم الموظف.» or «اختر الدور.»
- The name exists: «يوجد موظف بهذا الاسم. أضف ما يميّزه، مثل اسم العائلة.» Too long: «الاسم طويل. اكتب 40 حرفًا على الأكثر.»
- Not saved: «لم يُضف الموظف», with the existing text about free space.

### 6. The temporary PIN

Shown after adding, after bringing back and after «إعطاء رمز دخول مؤقت».

- Title «رمز دخول مؤقت»، «لـ {name}», the four digits in the size of an amount, from left to right.
- «قل له رمز الدخول هذا. عند أول دخول يختار رمز دخوله الخاص، فلا يعرفه غيره. لن يظهر هنا مرة ثانية.»
- Button «تم», back to the list. The digits cannot be copied, and are gone after leaving the page or after automatic sign-out.

### 7. The page of an employee

- Name, role and the twelve permissions as in 5, with the button «حفظ التغييرات»; until something changed it says «لم يتغيّر شيء بعد.»
- After choosing another role: «تتغيّر الصلاحيات إلى المعتاد لدور {role}.»
- «إعطاء رمز دخول مؤقت» asks first: «رمز دخول جديد لـ {name}؟»، «يتوقف رمز دخوله الحالي، ويدخل بالمؤقت على كل جهاز عمل بعد المزامنة.»، buttons «إعطاء رمز دخول مؤقت» and «رجوع».
- «إيقاف الموظف», red words, asks first: «إيقاف {name}؟»، «لن يستطيع الدخول. جهاز العمل الذي لم يتزامن بعد يبقى يقبله حتى يتزامن. كل ما سجّله يبقى، وتستطيع إعادته لاحقًا.»، buttons «إيقاف الموظف» (red) and «رجوع».
- Suspended: a chip «موقوف», nothing can be changed, and one button «إعادة الموظف».
- PIN stopped: a band «توقف رمز دخول {name}»، «كُتب خطأً عشر مرات متتالية. أعطه رمز دخول مؤقتًا ليعود إلى العمل.», with the button «إعطاء رمز دخول مؤقت».
- Changed by two people, the owner only: a band «غيّر اثنان صلاحيات {name}», one line for each difference: «{what}: {value} من {person}، ثم {value} من {person}. المعمول به: {value}.», and the button «اطّلعت». For the role and the suspension {what} is «الدور» and «الإيقاف».
- The owner's own page: only the name can be changed; «المالك يملك كل الصلاحيات.»
- What a branch manager may not change opens without fields and buttons, with «يعدّله المالك فقط.»
- Saved: the short message «حُفظت التغييرات». Not saved: «لم تُحفظ التغييرات», with the existing text about free space.

### 8. Sign-in

As it is today, with these changes: the second line of a name is the role; the suspended are absent; the text of a stopped PIN becomes «توقف رمز الدخول هذا بعد محاولات خاطئة كثيرة. اطلب من المالك أو مدير الفرع رمز دخول مؤقتًا.»

- **اختر رمز دخولك**, after a temporary PIN: «لن يعرفه غيرك. لا تستعمل رمز بطاقة المصرف أو المحفظة الإلكترونية.», the fields «رمز الدخول الجديد» and «رمز الدخول مرة ثانية», the button «حفظ والدخول», and «تسجيل الخروج». The temporary PIN again: «هذا رمز الدخول المؤقت. اختر غيره.» The messages for length, an easy PIN and two different PINs exist.
- Suspended while working: the sign-in screen with the short message «أُوقف {name}، فسُجّل الخروج.»

### 9. حسابي

Name and role, and «تغيير رمز الدخول»: a page with «رمز الدخول الحالي»، «رمز الدخول الجديد»، «رمز الدخول مرة ثانية» and «حفظ رمز الدخول». Wrong: «رمز الدخول الحالي غير صحيح.» The waits are shown as at the sign-in. Saved: «تغيّر رمز دخولك».

### 10. No permission

When a page that is open is no longer permitted, its content goes at once and this stands there: «لم تعد هذه الصفحة متاحة لك»، «يفتحها المالك أو مدير الفرع. اطلب منه إن كنت تحتاجها.»، button «إلى الرئيسية».

## Edge cases

| Case | What happens |
|---|---|
| Power cut while an employee is saved | Added whole or not at all. When the temporary PIN was not seen, give a new one from the employee's page |
| Power cut while one's own PIN is chosen | The temporary PIN is still valid and still has to be replaced |
| Employee added without a connection | Works on this device at once, on the others after sync |
| One employee chooses their own PIN on two devices that have not synced | Each PIN works on its device until sync; then the later one counts everywhere |
| Two devices add the same name while offline | Both stay. Each row shows its role, and one can be renamed |
| A manager changes an employee while the owner takes the manager's role away on another device | The change that was allowed where and when it was made stays. The audit log shows both |
| Automatic sign-out with a changed form open | What was typed in a staff form is lost. The draft of a trial entry stays, as today |
| The time is set shorter than the time that has already passed | It counts from the choice, which was a touch |
| Suspended person with an unfinished draft | The draft stays on that device and is there if they are brought back |
| `repair` is off and an employee is a technician | The role stays. They see الرئيسية and المخزون |
| A manager gives a technician a temporary PIN and signs in with it | Possible, and it goes around BR-7. The technician notices, because their own PIN no longer works, and the audit log names the manager. No rule here prevents it |

## Acceptance checks

"The combinations" are those of 0015, point 11: all on, all off, and each of the five off alone.

People and permissions

- AC-1 Given a shop with only its owner, when the owner adds an employee of each of the four other roles without touching a permission, then each has exactly the values of BR-3.
- AC-2 Given a seller, when the owner switches «الاسترجاع» on for them, then only this seller has it, another seller does not, and the audit log holds one entry with the owner, the seller, the permission, off before and on after.
- AC-3 Given a seller with «الاسترجاع» switched on, when the owner makes them an accountant, then the form shows the sentence of screen 7 before saving, and afterwards the twelve are those of محاسب.
- AC-4 Given a branch manager with the usual permissions, when they add a technician, then «رؤية رموز القفل» shows «لا» and «يمنحها المالك فقط» and is off after saving; the role «مدير فرع» is not offered; and when the owner then switches the permission on, it is on.
- AC-5 Given each of the five roles, when each change of BR-6 and BR-7 is tried below the interface on each kind of employee, then exactly those that the two rules allow are saved, and every other is refused and leaves no record.
- AC-6 Given an employee named «سامر», when another «سامر» or « سامر » is added, or the name is empty or has 41 characters, then it is refused with the message of screen 5; and when the first is suspended, the name is accepted.
- AC-7 Given an employee who recorded a trial entry, when they are suspended, then their name is absent from the sign-in screen, the entry still shows it, and they stand under «موقوفون»; and when they are brought back, the old PIN is refused and the new temporary one accepted.

PIN and sign-in

- AC-8 Given 1,000 temporary PINs made by the application, then all have 4 digits, all pass the rule for easy PINs, and at least 800 are different.
- AC-9 Given an employee with a temporary PIN, when they sign in, then nothing but the choice of a PIN can be reached, by back, `Esc` or a restart either; the temporary PIN itself, an easy one and two different ones are refused with their messages; and after saving, the new PIN signs in and the temporary one does not. Given somebody who is signed in, when they are given a temporary PIN, then they stay signed in and need it the next time.
- AC-10 Given the program is killed at any moment while an own PIN is saved, when it starts again, then either the temporary PIN is valid and still has to be replaced, or the new one is valid.
- AC-11 Given a signed-in employee, when they change their PIN and type the present one wrongly, then the attempts count together with those at the sign-in, the fifth brings the wait of 30 seconds, and the tenth stops the PIN and signs them out; «رموز دخول متوقفة» then stands on the home of the owner and of a branch manager, opens the list with this employee first, and goes when a temporary PIN is given; when the stopped PIN is a branch manager's, only the owner sees the line; and for the owner the tenth brings the wait of 15 minutes and no stop.
- AC-12 Given the owner sets 1 minute on one of two work devices, when nobody touches either for 1 minute, in front or in the background, then this device asks for a PIN and the other one does not before 5 minutes; and after a restart the time is still 1 minute.
- AC-13 Given all of the above was done, when the stored log, the audit log and the output of the program are searched, then no PIN is found in any of them, and the events of BR-21 are each there with who, whom, before and after.

Frame, home and switches

- AC-14 Given every place counted as built, when the menu, the bar and «المزيد» are read for each of the five roles with the usual permissions in each of the combinations, then they equal BR-22 and BR-23, the order holds, and the bar is never without الرئيسية and المزيد.
- AC-15 Given every place counted as built and a seller, when «فتح الصندوق وتسجيل مصروف» is switched on for them, then الصناديق appears for them alone; and when «رؤية الديون» is switched off, الزبائن goes.
- AC-16 Given the application as delivered, when each role signs in on a phone and on Windows, then exactly the places of BR-24 appear, and no search field, job button, figure or key that does nothing.
- AC-17 Given each role on a phone and on Windows, then approved images exist and match of: the home as delivered with nothing waiting; the home with both lines, for the owner; the home as drawn for 0016, with every place counted as built and sample lines and jobs; and «المزيد».
- AC-18 Given the page of an employee three steps deep, when back is pressed on Android, then it goes to the list, to الإعدادات, to الرئيسية and out; `Esc` on Windows goes the same way and does not close; and with something unsaved each of them, and choosing another place, asks first.
- AC-19 Given Windows and no mouse, when only `Tab`, `Enter`, `F3` and `Esc` are used, then an employee can be added from the sign-in on.
- AC-20 Given the five keys in the code, then they equal the release 1 keys of `docs/product/feature-switches.json`, and asking for any other key fails the repository check; and given a shop with employees and trial entries, when each group is switched off and on again, then every record is unchanged, «رؤية رموز القفل» is absent exactly while `repair` is off, and its value is as before.
- AC-21 Given every screen of this slice in each of its states (sections 1 to 10), then its approved image exists on a phone and on Windows, and it holds on a small phone with large text and in the smallest window.

Several devices

- AC-22 Given Windows without a connection, when the owner adds a seller there and both devices then sync, then the seller signs in on the Android device with the temporary PIN and its network switched off, chooses a PIN, and after the next sync that PIN signs in on Windows. This runs in the journey, `node scripts/e2e.mjs`.
- AC-23 Given a seller signed in on one device, when another device suspends them and the change arrives, then the first one goes to the sign-in screen with the message of screen 8; and given a branch manager with «الموظفون» open, when the owner makes them a seller elsewhere, then the page shows section 10 and no name of an employee.
- AC-24 Given two devices without a connection, when the owner switches «الاسترجاع» on for a seller on one, a manager gives the same seller another role on the other, and both sync in either order, then both devices show the same role and permissions; the owner's home shows «صلاحيات غيّرها اثنان»; the page names both values and people; and after «اطّلعت» on one device the line goes on both. When both chose the same value, no line appears.
- AC-25 Given a database and a log written by the walking skeleton, when this version opens them, then the owner is المالك, any other employee is a بائع with the usual permissions, all entries are there; and a device with the previous version that receives a new record says that it needs an update and keeps recording.

## Assumptions and clarifications

Decided by the owner on 2026-12-24, in the session that wrote this spec:

1. A place that is not built is absent; no page says "later" (BR-24).
2. The owner and, within limits, a branch manager manage the staff (BR-6, BR-7).
3. Permissions are set for each employee, starting from the role, with the usual values of BR-3.
4. A manager who adds a technician leaves «رؤية رموز القفل» off until the owner grants it (BR-7).
5. One owner for now (BR-2).
6. The application makes the temporary PIN (BR-15).
7. Work places follow the role, money places follow a permission (BR-22).

Chosen by the session, and approved by the owner together with this spec on 2026-12-24:

8. The ruling that the roadmap asks for on F-EMP-003 and F-POS-013: phase 1 signs in and out by PIN; the fast switch that keeps an invoice open is phase 2.
9. Suspending instead of deleting, and a new temporary PIN after bringing back (BR-13).
10. The two lines of the home (BR-25), and that the trial entries stand under الإعدادات until M3.
11. The seven times of automatic sign-out (BR-19), and that connecting the shop and adding a work device stay with the owner alone.
12. The names of roles are written in one form for everybody («محاسب»), because no record says how somebody wants to be addressed.

F-EMP-002 is delivered here as the permissions, who may set them, and the places they open. Most of the twelve have nothing to forbid until their action exists; BR-10 binds the later slices.

Terms that the build adds to `GLOSSARY.md`: role (دور), branch manager (مدير فرع), seller (بائع), technician (فني), accountant (محاسب), permission (صلاحية), temporary PIN (رمز دخول مؤقت), suspended (موقوف, said of an employee; a PIN that stopped is «متوقف»), automatic sign-out (الخروج الآلي).

Not checked by this slice: a real cheap phone (the gate of 0003 comes before the build), and whether shops find these roles and usual values right; nobody was asked.

## Definition of done

- Every acceptance check passes, with evidence in the "Verification record" below: the command and its output, or a screenshot.
- `node scripts/verify.mjs` passes.
- The screens were looked at as rendered, on both clients, and reviewed once by the `critic` subagent before the owner saw them.
- The `spec-reviewer` subagent reviewed the change against this file, and each finding was fixed or answered.
- `docs/progress/feature-status.json`, `docs/progress/STATUS.md` and `docs/progress/log.md` are updated.
- Durable rules settled here are written to their home: BR-1 to BR-8 and BR-13 in `docs/product/modules/12-staff-permissions.md`, the terms in `GLOSSARY.md`, the new components in `docs/design/components/`.
- The work is committed on the slice's branch and a pull request is open.

## Verification record

Run on 2026-12-24 on the branch `feat/s-001-staff-sign-in`. Tests are named after the check they prove; the whole suite ran with `node scripts/verify.mjs`.

| Command | Result |
|---|---|
| `node scripts/verify.mjs` | OK: 323 tests (rules 62, sync 14, data 72, server 15, client 160), format, analysis, and the builds of the server, Windows and Android. Before the slice there were 173, and none was taken away |
| `node scripts/e2e.mjs --avd Medium_Phone_API_36.1` | "OK: the journey passed on Windows and on Android, each as the first and as the second work device", 373 seconds, of which about 110 its Windows window was minimised. After it only the band of a failed save changed (its place on the form), which the client's tests cover |
| Release builds in use | `docs/specs/evidence/S-001/`: `windows-new-seller.png`, `windows-staff.png`, `android-choose-pin.png`, `android-home-seller.png`, opened and judged |

| Check | Evidence | Result |
|---|---|---|
| AC-1, AC-5, AC-8 | `packages/data/test/staff_test.dart`, `packages/rules/test/staff_test.dart` | passed |
| AC-2, AC-3, AC-4, AC-6, AC-7 | the same data tests, and through the screens in `apps/client/test/staff_test.dart` | passed |
| AC-9, AC-11, AC-12 | `apps/client/test/pin_and_sign_in_test.dart`, `packages/data/test/staff_test.dart` | passed |
| AC-10 | `packages/data/test/kill_sign_in_test.dart`: a program killed 12 times or more at random moments | passed |
| AC-13 | `packages/data/test/sync_test.dart` searches the operations and the log of the server. `apps/client/build/e2e/*.log`, the output of both applications in the journey: the owner's PIN and the seller's own appear in neither. `scripts/source-rules.mjs` forbids printing | passed |
| AC-14, AC-15 | `packages/rules/test/staff_test.dart`, on the functions that the menu and the bar use | passed |
| AC-16, AC-18, AC-19 | `apps/client/test/frame_test.dart` | passed |
| AC-17, AC-21 | `apps/client/test/staff_screens_{phone,desktop,small,window}_test.dart`; images under `apps/client/test/approved/`, each opened | passed |
| AC-20 | `apps/client/test/frame_test.dart`, `packages/data/test/staff_test.dart`, `scripts/feature-switches.mjs` | passed |
| AC-22 | the journey: "added a seller with no connection", "the seller came in with the temporary PIN and chose their own, with no network", "the seller signed in with the PIN chosen on the other work device", in both directions | passed |
| AC-23 | `apps/client/test/pin_and_sign_in_test.dart`; the change is made below the interface of the same device, and that a change arrives by sync is AC-24 and AC-22 | passed |
| AC-24 | `packages/data/test/staff_test.dart`, in both orders, and through the screens in `pin_and_sign_in_test.dart` | passed |
| AC-25 | `packages/data/test/earlier_version_test.dart`, on a database written by the walking skeleton. The device "with the previous version" is this version given a record of a later format, not the old program | passed |

Reviews, one round each. The `critic` had twelve findings on the rendered screens. Corrected: the main button of a long form was out of sight on Windows; the page jumped when permissions appeared; how many digits a PIN has was said only after a mistake, and signing out stood before saving for the keyboard; the short message covered the button; giving a temporary PIN stood below twelve permissions; the arrow of signing out pointed the wrong way; «تسجيل الخروج» under «المزيد» was no row; the answers of a question changed places on a phone; the differences ran together; the sync line changed sides; two images did not show the real screen. Not taken over:

- The name under «المزيد» does not open «حسابي»: the row below it does, as section 1 says.
- «المعمول به» is not set in bold: the sentence is one string of this spec.
- The underline of a text button crosses letters: that is the look of 0014 for every screen, not of this slice.
- On the sign-in screen of a phone a short message covers the sync line for four seconds: higher up it would cover the digit 0.

The `spec-reviewer` had twelve findings. Corrected, each with a test: a manager could take the owner's notice of BR-28 away by switching the value back; a temporary PIN could be kept as an own one by somebody who was signed in when it was given; closing the application during the tenth wrong attempt avoided the stop; a question with a name stayed after the role was taken away; a suspension during the PIN check was missed; the owner's name had no limit when the shop was created; «اطّلعت» settled a difference that was not shown; the cursor could jump in the field of the name; AC-5 did not try a forbidden permission together with an allowed change; the states "not saved", "connected" and "name too long" had no image. Bringing somebody back whose name was taken meanwhile is under "As-built notes".

The journey found one more: the arrow back stayed on a place that was drawn again while a page stood on it.

Not checked: a real cheap phone (0017), daylight, a screen reader, a person from a shop.

## As-built notes

- On a phone only the first page of a place has the bar. So "choosing another place" with something unsaved can happen on Windows only.
- Bringing somebody back whose name another employee has meanwhile is allowed: both then stand in the list, each with their role, and one can be renamed. The spec does not name the case, and refusing it would leave no way back.
- When a branch manager changes a value again that the owner has yet to look at, the notice stays and its last sentence names the value that counts now.
- A manager who changed the same thing twice without a connection, ending with the same value as the owner, also leaves a notice.
- The trial entries keep their screens, but stand in the frame of a place.
- On Windows a form that is opened inside a place starts at the top of the window, no longer in the middle, and its main button stays in sight. This changed the approved images of older forms too.
