# Glossary

One English term per concept, with the Arabic the shop person sees. Read it before naming anything in code or writing interface text.

How it works:

- The English term is the link between documents, code identifiers and translation keys. Use the same word everywhere; do not introduce a synonym.
- The Arabic column is the wording of the approved scope report (a few terms are in the form the module files use, for example the singular «سند صرف»), in the trade's own vocabulary. Interface strings start from it. A spec quotes the final string exactly, and a string that differs from this column is a change to this file in the same commit.
- A new entity, status value or document type gets a row here in the same commit that introduces it.
- Code identifiers are added to each row when the entity is first built, as "In code". A term without one is not built yet.
- Arabic is written in Arabic script, never transliterated. In documents, terms that are not in this file are described in English and the Arabic is decided with the owner in the slice spec.

Contents: Product and people · Devices and stock · Used devices · Repair · Software services and parts · Top-up · Sales and documents · Money and cash boxes · Debts and installments · Staff and control · Finding the way · Sync and data · Words to keep apart

## Product and people

| English term | Arabic | Meaning |
|---|---|---|
| Mahalli | محلّي | The product. The name is one configuration value (Q-11). |
| Shop | محل | The business that uses the system; also a warranty type (the shop's own warranty, as opposed to the agent's). In code: `Shop`. |
| Owner | المالك | The person who owns the shop and holds every permission. In code: `Role.owner`, `PinOwner.owner`. |
| Agent | وكيل | Three uses, always qualified: brand agent (agent warranty), reseller agent (sells activation codes), agent line (خط وكيل, an operator SIM for selling balance). |
| Trader | تاجر | A customer type that buys at the trader price. |
| Supplier | المورد | Whoever the shop buys stock from. |
| Guarantor | كفيل | The person who guarantees an installment contract. |

## Devices and stock

| English term | Arabic | Meaning |
|---|---|---|
| Device unit | قطعة | One physical phone, identified by its IMEI. Never "item" or "product", which mean the model. The report's word «قطعة» is also everyday Arabic for a spare part, so the interface wording is settled in the slice spec. |
| IMEI | IMEI | The 15-digit device identifier; a dual-SIM device has two (IMEI 1, IMEI 2). |
| In stock | في المخزون | Device unit status. |
| Sold | مباع | Device unit status. |
| On a repair ticket | على تذكرة صيانة | Device unit status. |
| At an external workshop | عند ورشة خارجية | Device unit status. |
| Returned to supplier | مرتجع للمورد | Device unit status. |
| Consignment | أمانة / برسم الأمانة | Device unit status and arrangement: the device belongs to someone else and the shop sells it for them. |
| Missing | مفقود | Device unit status. |
| Device registration, customs status | التعريف / الجمركة | Optional attribute per IMEI (Q-01). |
| Fixed local price | سعر محلي ثابت | An item excluded from bulk repricing by exchange rate. |
| Awaiting supplier | بانتظار المورد | The bin for defective goods waiting for the supplier's credit. |
| Retail price | مفرق | Price tier. |
| Wholesale price | جملة | Price tier. |
| Trader price | سعر تاجر | Price tier. |
| Price code | رمز سعر | A code on the label that hides the cost from the customer. |
| To-buy list | للشراء | Items to reorder. |
| Low-stock list | قائمة النواقص | Items below their minimum quantity. |
| Stock count | جرد | Counting stock and recording differences. |

## Used devices

| English term | Arabic | Meaning |
|---|---|---|
| Used-device purchase voucher | سند شراء مستعمل | The document for buying a device from a person, with the seller's identity. |
| Declaration of ownership | «أقر بأن الجهاز ملكي وغير مسروق» | The seller's signed statement on the voucher. |
| Trade-in | التبديل | The customer hands in a device as part of the payment for another. |
| Trade-in difference | فرق التبديل | What the customer pays on top of the device handed in. |
| Grade: new in box | جديد بالكرتونة | Condition grade. |
| Grade: very clean | نظيف جدًا | Condition grade. |
| Grade: clean | نظيف | Condition grade. |
| Grade: visibly used | مستعمل واضح | Condition grade. |
| Grade: for parts | للقطع | Condition grade. |
| Reported, do not buy | مبلَّغ عنه / لا تشترِ | The shop's local list of IMEIs not to buy. |
| Inspection warranty | ضمان فحص | A short warranty on a used device. |

## Repair

| English term | Arabic | Meaning |
|---|---|---|
| Repair ticket | تذكرة صيانة | The record of one device received for repair, from intake to delivery. |
| Intake receipt | إيصال استلام | The printed receipt handed to the customer at intake. |
| Passcode | رمز القفل | The device unlock code or pattern; protected data (F-REP-003). |
| Status: received | مستلَم | Repair ticket status. |
| Status: under inspection | قيد الفحص | Repair ticket status. |
| Status: awaiting customer approval | بانتظار موافقة الزبون | Repair ticket status. |
| Status: awaiting part | بانتظار قطعة | Repair ticket status. |
| Status: under repair | قيد الإصلاح | Repair ticket status. |
| Status: ready for delivery | جاهز للتسليم | Repair ticket status. |
| Status: delivered | مُسلَّم | Repair ticket status. |
| Outcome: repaired | تم الإصلاح | Repair outcome. |
| Outcome: cannot be repaired | لا يمكن إصلاحه | Repair outcome. |
| Outcome: customer refused the price | رفض الزبون السعر | Repair outcome. |
| Outcome: warranty return | مرتجع ضمان | Repair outcome. |
| Deposit | عربون | Money taken in advance on a repair ticket. |
| Inspection fee | رسم فحص | A fee taken when the ticket is priced after inspection ("inspection first", فحص أولًا); deducted at delivery or refunded with a voucher on cancellation (F-REP-007). |
| Part needed | قطعة مطلوبة | A part request on a ticket; its states are needed (مطلوبة), ordered from the supplier (طُلبت من المورد), arrived (وصلت). |
| External repair | الصيانة الخارجية | Sending the device to another workshop. |
| Devices outside the shop now | الأجهزة خارج المحل الآن | The list of devices at external workshops. |
| Repair warranty | ضمان الصيانة | The warranty on a repair; a return under it opens a warranty ticket (تذكرة ضمان). |
| Unclaimed devices | الأجهزة غير المستلمة | Devices ready but not collected. |

## Software services and parts

| English term | Arabic | Meaning |
|---|---|---|
| Flashing | التفليش | Software service type. |
| Network unlocking | فك الشبكة | Software service type. |
| FRP or iCloud bypass | تخطي FRP أو iCloud | Software service type; needs the customer's identity and declaration (F-SWS-002). |
| Data transfer | نقل البيانات | Software service type. |
| Tool credit | كريديت | Prepaid balance on a servicing tool. |
| Part grade: original | أصلي | Spare part quality grade. |
| Part grade: original pulled | أصلي سحب | Spare part quality grade. The report names the grade and does not define it. |
| Part grade: copy | كوبي | Spare part quality grade. |

"IMEI change" (تغيير IMEI) is deliberately not a service type in the system (F-SWS-003).

## Top-up

| English term | Arabic | Meaning |
|---|---|---|
| Balance wallet | محفظة رصيد | The shop's prepaid balance with one operator or service, from which top-ups are sold. Not an e-wallet. |
| Agent line | خط وكيل | An operator SIM the shop uses to transfer balance. |
| Failed or disputed transfer | تحويل فاشل أو متنازع عليه | Top-up status. |
| Debts to distributors | ديون الموزعين | What the shop owes balance distributors. |

## Sales and documents

| English term | Arabic | Meaning |
|---|---|---|
| Invoice | فاتورة | The sales document. Never edited after issue (C-07). |
| Voucher | سند | A numbered document of a money or stock movement. |
| Receipt voucher | سند قبض | Money received from a customer. |
| Payment voucher | سند صرف | Money paid to a supplier or as an expense. |
| Credit note | إشعار دائن | The document that reverses an invoice or records a supplier's credit. |
| Reversal entry | قيد عكسي | The ledger entry that cancels another; the only way to "delete". In code: the `reverses` column. |
| Deleted, modified, refunded report | محذوف، معدَّل، مسترجَع | The daily report of cancelled, changed and returned transactions. |
| Credit sale | آجل | A sale paid later; the amount goes on the customer's account. |
| Transfer | تحويل | Payment method. The report lists it next to e-wallets and remittance without defining it. |
| Remittance | حوالة | Payment method. Listed by the report, not defined. |
| On account | على الحساب | Payment method: added to the customer's account. |
| Branch transfer voucher | سند تحويل بين الفروع | Stock moved between branches. |

## Money and cash boxes

| English term | Arabic | Meaning |
|---|---|---|
| SYP | ليرة | The Syrian pound. The new pound equals 100 old pounds (C-01). In code: `Currency.syp`. |
| SYP only mode | ليرة فقط | The default display policy: customers see SYP only (C-03). In code: `CustomerSees.poundsOnly`. |
| Show the equivalent in old pounds | أظهر المعادل بالليرة القديمة | The switch for the transition period: on the screen only, below an amount that stands alone (S-002). The feature row writes the shorter «أظهر المعادل بالقديمة». In code: `showsOldPounds`. |
| Amount in old pounds | المبلغ بالليرة القديمة | The option of a field for old balances: what is typed is divided by 100. In code: `readOldPounds`. |
| Exchange rate | سعر الصرف | How many new pounds equal 1 USD, from the owner's dated table; official or market (F-CSH-002). In code: `ExchangeRate`. |
| Market rate | سعر السوق | The rate the shop pays for its dollars. In code: `RateKind.market`. |
| Official rate | السعر الرسمي | The rate of the central bank. In code: `RateKind.official`. |
| Rate in use | السعر المعتمد | The one of the two that turns a USD price into pounds; beside a rate: «المعتمد للتسعير». In code: `inUse`, `rateInUse`. |
| Base price | سعر الأساس | The price of a piece in USD, from which its price in pounds is calculated. |
| Not priced yet | لم يُسعَّر | What stands in the place of a price while there is no rate in use. Never 0. |
| Cash rounding | تقريب النقد | Rounding what is paid in cash to notes that circulate (F-CSH-004). In code: `CashRounding`. |
| Rounding difference | فرق التقريب | The rounded amount less the exact one; a line of its own on the invoice. |
| What the customer sees | ما يراه الزبون | The display policy of a branch (F-CSH-003): «ليرة فقط» or «ليرة ومعها المعادل بالدولار». In code: `CustomerSees`. |
| Cash box | صندوق | A place money is held and counted: one for each currency the shop holds and one for each e-wallet (F-CSH-005). |
| Safe | خزنة | The cash box that holds money outside the drawer. |
| Daily close | إقفال يومي | Counting each cash box at the end of the day and recording the difference. |
| Owner withdrawals | مسحوبات المالك | Money the owner takes; a separate type, not an expense. |
| E-wallet | محفظة إلكترونية | A mobile payment service the shop receives or pays money through. Service names are data, never code (C-04). |

## Debts and installments

| English term | Arabic | Meaning |
|---|---|---|
| Customer account | ذمة الزبون | What a customer owes, per currency. |
| Supplier account | ذمة المورد | What the shop owes a supplier, per currency. |
| Owed to suppliers | المستحق للموردين | The total on the owner's dashboard. |
| Promised to pay on | وعد بالدفع في | The date field on a debt. |
| Installment contract | عقد تقسيط | The contract for a sale paid on a schedule. |
| Due this week | مستحق هذا الأسبوع | Installment list. |
| Late | متأخر | Installment list. |
| Pledge | رهن | An item held as security. |
| Consignment amounts owed | ذمم الأمانة | What the shop owes owners of consigned devices. |

## Staff and control

| English term | Arabic | Meaning |
|---|---|---|
| Employee | موظف | Somebody who signs in, the owner included; the interface calls the owner «المالك». In code: `Employee`. |
| Role | الدور | One of five for each employee; it sets the usual permissions and the work places (F-EMP-001). In code: `Role`. |
| Branch manager | مدير فرع | Runs the work and, within limits, the staff. In code: `Role.branchManager`. |
| Seller | بائع | Sells and receives repairs. In code: `Role.seller`. |
| Technician | فني | Repairs devices. In code: `Role.technician`. |
| Accountant | محاسب | Cash boxes and accounts. In code: `Role.accountant`. |
| Permission | صلاحية | One of twelve things an employee may or may not do (F-EMP-002). In code: `Permission`. |
| Suspended | موقوف | Of an employee who no longer works here. A PIN that stopped is «متوقف». In code: `Employee.isSuspended`, `isStopped`. |
| Temporary PIN | رمز دخول مؤقت | Four digits the application makes; the first sign-in with it asks for one's own. In code: `pinIsTemporary`. |
| Automatic sign-out | الخروج الآلي | After a time without use that is set for each work device. In code: `signOutAfter`. |
| PIN | رمز الدخول | The number an employee signs in with (F-EMP-003). Never only «رمز». In code: `pin`. |
| Audit log | سجل العمليات | The append-only record of sensitive actions (F-EMP-004). In code: the table `audit_log`. |
| Price override | تجاوزات السعر | Selling at a price other than the listed one. |
| Today's exceptions | استثناءات اليوم | The owner's daily summary of unusual actions. |
| Return rate | نسبة الرجوع | Share of repairs that come back, per technician or parts supplier. |

## Finding the way

The main places, their order and the home of each role are in decision 0016; the feature switches in 0015 and `docs/product/feature-switches.json`.

| English term | Arabic | Meaning |
|---|---|---|
| Place | قسم | One entry of the menu: الرئيسية، البيع، الصيانة، المخزون، الشحن، الزبائن، المشتريات، الصناديق، التقارير، الإعدادات. |
| Home | الرئيسية | The first screen: what to do now. Not the today dashboard. |
| Waiting today | ينتظرك اليوم | The list on the home: what is late, ready or due. |
| Today dashboard | أرقام اليوم | How the day went (F-RPT-001). Hidden on the home until asked for. |
| More | المزيد | The last entry of the bar on a phone: other jobs and the remaining places. |
| Unfinished invoice | مسودة، والزر «متابعة الفاتورة» | An invoice not issued yet. It has no number and stays with its person on that work device. |
| Feature switch | مفتاح | Turns a group of features on or off for a shop; set by the owner of Mahalli only. The shop sees «أقسام مطفأة». Not a setting and not a permission. |

## Sync and data

| English term | Arabic | Meaning |
|---|---|---|
| Work device | جهاز عمل، والجمع أجهزة العمل | A phone or computer that runs Mahalli for the shop. Never only «جهاز», which means a phone the shop sells or repairs (decision 0011). In code: `device`. |
| Last sync | آخر مزامنة | The indicator that is always visible (F-OFF-002). In code: `SyncState.lastComplete`, `SyncLine`. |
| Server address | عنوان الخادم | Where the shop's sync server is reached. Typed by hand, shown for copying. In code: `server`. |
| Joining code | رمز الانضمام | Eight letters and digits that let one work device join a shop, once, within 15 minutes (decision 0011). Never only «رمز». In code: `JoiningCode`. |
| Trial entry | حركة تجريبية، والجمع الحركات التجريبية | The one record of the walking skeleton: a number, a description and an amount. Not a product term; it leaves with the first real document. In code: `TrialEntry`, `EntryBook`. |
| Paper ledger | الدفتر | What the shop uses today; the quick-start import begins from it. |
| Commercial register | السجل التجاري | Shop identity field for statutory invoices. |
| Tax number | الرقم الضريبي | Shop identity field for statutory invoices. |
| Chamber of commerce | غرفة التجارة | Shop identity field for statutory invoices. |

## Words to keep apart

- **PIN (رمز الدخول)** is the employee's; the **joining code (رمز الانضمام)** lets a work device into the shop; the **passcode (رمز القفل)** belongs to the customer's phone; the **price code (رمز سعر)** is printed on a label.
- **Work device (جهاز عمل)** runs the application; a **device unit (قطعة)** is merchandise.
- **Credit sale (آجل)** puts the amount on the customer's account with no schedule; an **installment sale (تقسيط)** has a contract and a schedule.
- **Deposit (عربون)** is money taken in advance on a repair ticket; a **down payment** is the first payment of an installment contract.
- **Balance wallet (محفظة رصيد)** holds operator balance the shop resells; an **e-wallet** holds the shop's own money and is treated as a cash box.
- **Device warranty** covers a sold device (agent or shop); **repair warranty (ضمان الصيانة)** covers a repair; **inspection warranty (ضمان فحص)** covers a used device for a short period.
- **Consignment (أمانة)** is someone else's device sold by the shop; **trade-in (التبديل)** makes the device the shop's own.
- **Return** means a customer returning goods; **return rate (نسبة الرجوع)** means repairs that come back; **purchase return** means goods sent back to a supplier. Qualify the word every time.
- **Seller (بائع)** is an employee's role. Whoever sells their used device to the shop is described in full in documents and code, never as "seller" alone.
- **Agent (وكيل)** always needs its qualifier: brand agent, reseller agent, agent line.
- **Serial number** is not IMEI. Competitors say "serial"; Mahalli validates and tracks IMEI and stores the serial number as a separate field.
