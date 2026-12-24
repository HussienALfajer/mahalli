# Open questions

Things the research could not confirm and that change the design. Q-01 to Q-10 come from the approved scope report (`docs/research/product-scope-report.ar.md`, section "ما لم يتحقق بعد ويجب تأكيده مع أصحاب محلات سوريين"). Q-11 onward were raised while setting up the project.

How to use this file:

- Only the owner changes a question's status or its working assumption. A build session never does.
- A question that is not blocking carries a working assumption: build on it, cite the question ID in the spec, and keep the choice cheap to reverse (the "design guard").
- A blocking question keeps its features out of the build queue until the owner answers it.
- When the owner answers a question, the answer becomes a constraint in `docs/product/constraints.md` or a decision in `docs/decisions/`, and the status line here points to it.
- Every feature graded `field` in the module tables is a hypothesis of the same kind: practitioner knowledge that no source confirmed. There are 35 of them; the module files carry the grade per row and `node scripts/catalogue.mjs stats` gives the totals.
- The questions and the "why it matters" and "how to confirm" lines come from the scope report. The working assumptions, design guards and blocking flags were proposed during project setup on 2026-12-23 and the owner has not reviewed them yet: treat them as defaults until the owner confirms or changes them.

The research behind the scope trialled no product and read no discussion among shop owners, so the order of what hurts owners most is not established. The most useful next step outside the code is to interview five to ten shop owners in more than one governorate, use Warshati Plus for a week, and ask a reseller of the Al-Ameen accounting program.

Contents: Q-01 device registration · Q-02 SYP circular · Q-03 top-up business model · Q-04 Syrian accounting programs · Q-05 owner pain points · Q-06 Warshati Plus depth · Q-07 installment sales · Q-08 used-device and unclaimed-device law · Q-09 sales tax · Q-10 hardware and messaging · Q-11 product name · Q-12 who the intended competitor is · Q-13 wording with two readings · Q-14 displayed digits · Q-15 new scope for modes and switches · Notes on sources

## Q-01 Device customs and IMEI registration after 1 June 2025

- Status: open
- Question: Did the fee come back, how much is it, is blocking still in force, and do the trade words "registered" (معرّف) and "customs-cleared" (مجمرك) still mean anything commercially?
- Why it matters: decides whether the registration attribute is on by default and whether it enters cost and pricing.
- Working assumption: the attribute exists as an optional per-IMEI field that is switched off by default (F-NEW-008 is phase 1 "field only").
- Design guard: the attribute and its fee are isolated settings; no price or report depends on them when switched off.
- How to confirm: the telecommunications and post regulator, and working device traders.
- Blocking: no. Touches: C-06; modules 01, 02.

## Q-02 Text and limits of the 16 December 2026 SYP-only circular

- Status: open
- Question: What does the circular say and what are its penalties? Does it tolerate internal books in USD or debts recorded in USD? Which exchange rate must be used for conversion?
- Why it matters: sets the limits of the currency engine and what may be enabled.
- Working assumption: ship compliant by default. Sell, display and invoice in SYP only; USD is an internal owner layer that can be switched off; other-currency settings are off until the owner turns them on after legal advice.
- Design guard: display-currency policy is a per-branch setting; every amount stores its currency; the rate type used (official or market) is recorded with each rate.
- How to confirm: the text of the circular, and a lawyer or chartered accountant.
- Blocking: no for building; yes before any setting that shows or sells in another currency is enabled by default. Touches: C-02, C-03; modules 08, 10, 11.

## Q-03 How the top-up business actually works

- Status: open
- Question: How does a shop buy its balance, what are the commissions, which distributor apps are used, how are game cards sold, and what happens to MTN dealer accounts under Zain?
- Why it matters: all of module 07 rests on undocumented knowledge.
- Working assumption: the model described in `docs/product/modules/07-topup-digital-services.md` (balance wallets per channel, fast entry, manual shift reconciliation).
- Design guard: operators, channels, bundles and commissions are editable data (C-05); no automatic integration in release 1.
- How to confirm: shop owners and a balance distributor.
- Blocking: yes for module 07 specs beyond the data model. Confirm with at least two shops before specifying its screens. Touches: C-05; module 07.

## Q-04 Syrian accounting programs and what shops use today

- Status: open
- Question: Do Al-Ameen, Al-Bayan and Al-Rasheed track serial numbers per unit? What are their real prices at resellers? Which programs do mobile shops use today?
- Why it matters: identifies the real competitor inside Syria and the price ceiling.
- Working assumption: none of them covers IMEI stock and repair tickets together; the price ceiling is about 200 USD one-time for a single user.
- Design guard: none needed in code; this drives pricing and positioning.
- How to confirm: program resellers and shop visits.
- Blocking: no. Touches: modules 17 (import), 18 (pricing).

## Q-05 What owners actually complain about and want

- Status: open
- Question: What are the real pain points and wishes of shop owners, in priority order?
- Why it matters: sets the order of work inside release 1.
- Working assumption: the release 1 content in `docs/roadmap/roadmap.md`, built in the proposed milestone order.
- Design guard: milestones are independently shippable slices, so the order can change without rework.
- How to confirm: interviews, and a manual read of mobile technicians' groups.
- Blocking: no. Touches: roadmap.

## Q-06 Real depth of Warshati Plus

- Status: open
- Question: How deep are its modules in practice, does it support SYP, and how many users does it have in Syria?
- Why it matters: shows where matching it is enough and where the product must be better.
- Working assumption: the gaps listed in `docs/product/competitors.md` are real (no documented IMEI stock, multi-currency, branches or backup; on-demand sync).
- Design guard: none needed in code.
- How to confirm: use the app for a week, and ask its two agents in Hama and Aleppo.
- Blocking: no. Touches: positioning.

## Q-07 How common installment sales are

- Status: open
- Question: How common is selling by installments inside shops, and which legal instruments are used (promissory note كمبيالة, trust receipt سند أمانة)?
- Why it matters: decides whether the installment contract moves up to release 1.
- Working assumption: it stays in release 2; release 1 has the debt ledger per customer and currency.
- Design guard: the debt ledger is built so that a schedule of installments can be added on top without changing recorded debts.
- How to confirm: shop owners and a lawyer.
- Blocking: no. Touches: module 10.

## Q-08 Law on buying used devices and on unclaimed devices

- Status: open
- Question: What do the law or the police require when a shop buys a used device? What is the legal period before a shop may dispose of a device that was never collected?
- Why it matters: sets the mandatory fields of the used-device purchase voucher and the text of the ticket terms.
- Working assumption: the used-device purchase voucher captures what F-USED-001 lists (name, national ID number, image of both sides of the identity document, phone, address, signature, declaration of ownership); the pickup deadline in the printed terms is text the owner edits (F-REP-012), with no default period claimed as legal.
- Design guard: mandatory fields of the voucher and the terms text are settings.
- How to confirm: a lawyer and shop owners.
- Blocking: no. Touches: modules 02, 04.

## Q-09 Sales tax and e-invoicing

- Status: open
- Question: Are the sales tax and e-invoicing in force? What is the registration threshold, and where does a small shop stand?
- Why it matters: sets when the tax engine is switched on.
- Working assumption: no tax is applied; the tax engine is configurable and off by default (phase 2), while invoice numbering is sequential without gaps from release 1.
- Design guard: issued invoices are immutable and reversed by credit note; tax fields exist in the data model from the start.
- How to confirm: the Ministry of Finance or a chartered accountant.
- Blocking: no. Touches: C-07; modules 08, 18.

## Q-10 Shop hardware and messaging services

- Status: open
- Question: Which Windows and Android versions, printers and scanners are common in shops? Are WhatsApp Business API and local SMS providers available?
- Why it matters: sets the performance limits and the options for automatic notifications.
- Working assumption: low-end Android phones and older Windows PCs; 58 mm and 80 mm thermal printers; USB barcode scanners; no WhatsApp Business API and no SMS gateway.
- Design guard: printing and scanning sit behind one interface each; notifications default to "open WhatsApp with the text ready".
- How to confirm: shop visits and direct trial.
- Blocking: no. The technology decisions that set minimum OS versions and printing (see `docs/decisions/README.md`) state this assumption and are revisited when shops are visited. Touches: C-09; modules 04, 08, 14.

## Q-11 Product name availability

- Status: open
- Question: Is «محلّي» (Mahalli) free to use: other apps with the same name, trademark registration in Syria and the region, and a suitable domain?
- Why it matters: the name appears in the installer, the receipts footer, the licence codes and all marketing; changing it late is costly.
- Working assumption: the name is «محلّي» in Arabic and "Mahalli" in Latin script, as the owner chose on 2026-12-23. No availability check was done.
- Design guard: the product name is one configuration value and one set of brand assets; it is never written inside business logic or database names.
- How to confirm: search the app stores and the web, check the trademark registry, check domain availability.
- Blocking: no for building; yes before public release. Raised during project setup, not in the scope report.

## Q-12 Which product the owner meant by "Warsha Plus"

- Status: open
- Question: The owner asked for an analysis of "ورشة بلس". No mobile-shop product with exactly that name was confirmed (the report notes one app on Google Play with the same title whose content could not be read); the research analysed «ورشتي بلس» (Warshati Plus) as the likely intended product. Is that the one?
- Why it matters: if a different product was meant, the competitor analysis needs one more entry.
- Working assumption: Warshati Plus is the intended product.
- Design guard: none needed.
- How to confirm: ask the owner.
- Blocking: no. Raised during project setup.

## Q-13 Wording in the approved scope that can be read two ways

- Status: open
- Question: Five feature rows and one constraint contain wording that allows two readings. (a) F-ACC-002 «الفئة»: is accessory pricing by quality tier or by item category? (b) F-EMP-004 «تغيير السعر»: does the audit log entry mean a change of an item's price or a change of the exchange rate? (c) F-LIC-008: does "for reading" limit both the API and the MCP endpoint, or only the MCP endpoint? (d) F-USED-006 «حد أدنى للسعر لكل قطعة يراه المالك»: is the minimum price of a used device something only the owner sees, or a minimum the owner sets as they see fit? (e) F-DEB-003 «عملة الدين اختيار مصرَّح به لكل حساب»: is the debt currency a choice that is stated explicitly on each account, or a choice that must be authorised for each account? (f) C-06 and F-NEW-001 «IMEI 1 و IMEI 2 إلزاميان»: a single-SIM phone has one IMEI, so is the second IMEI required only when the device has one?
- Why it matters: each reading produces a different screen or permission; choosing silently would change the approved scope.
- Working assumption: (a) a price group that the shop defines and names itself, which covers both readings; (b) the audit log records both item price changes and exchange-rate changes (the report's own wording elsewhere makes the item price the more likely meaning); (c) both are read-only; (d) the owner sets the minimum, and who may see it follows the same permission as F-POS-006; (e) the currency is stated explicitly on each account, and recording a debt in a currency other than SYP is available only when the owner has enabled it (C-02); (f) IMEI 1 is always required, and IMEI 2 is required unless the person entering the device marks it as having a single IMEI.
- Design guard: (a) the group is data, not a fixed list; (b) logging both costs nothing to keep; (c) a write API would be a new feature needing the owner's approval; (d) visibility of the minimum is a permission, so either reading is a settings change; (e) the assumption satisfies both readings; (f) "single IMEI" is an explicit mark on the unit, never an empty field, so the duplicate guard and the reports can tell "none" from "not entered".
- Answered in part: (b) on 2026-12-24, by the owner, while S-003 was specified: both. The audit log records a change of an item's price and a change of the exchange rate. The other points stay open.
- How to confirm: ask the owner when the slice that delivers each feature is specified.
- Blocking: no. Raised during project setup; the translation kept the Arabic word next to each row.

## Q-14 Which digits the interface displays

- Status: answered on 2026-12-23. The owner chose Western digits as the default after seeing the same invoice in both sets; each shop can change it. It is decision 0012. Still worth doing: look at receipts from three or four Syrian shops, because the Unicode data for Syria gives Arabic-Indic digits as the default.
- Question: Should amounts, quantities and dates be displayed in Western digits (0 to 9) or Arabic-Indic digits (٠ to ٩)? The scope report does not say.
- Why it matters: it shows on every screen, receipt and label, and mixing the two in one invoice looks like a fault.
- Working assumption: Western digits by default, because IMEI numbers, phone numbers and supplier price lists are written in them; input accepts both sets everywhere. This default is a setup proposal with no source behind it.
- Design guard: every number shown to a user goes through one formatting function, and the digit set is a shop setting.
- How to confirm: ask the owner; look at receipts from three or four Syrian shops.
- Blocking: no for the walking skeleton; decide before the first receipt or invoice slice (decision D-08).

## Q-15 New scope: two modes, feature switches, control panel, updates

- Status: answered on 2026-12-23. The owner approved all four rows; they are F-LIC-009 to F-LIC-012 in module 18, in the order (a) to (d).
- Question: On 2026-12-23 the owner asked for a local and a connected form of the product and for full control of features per shop, and accepted the principle (decision 0005). The approved 175 features have no row for it. Does the owner approve these four rows for module 18? (a) Phase 1: "Two modes in one application: local, with the data on one device and no server; and connected, with several devices that sync. Moving from local to connected keeps all data." (b) Phase 1: "Optional feature groups are switched on or off for each shop, by activation code in local mode and from the control panel in connected mode; switching off hides the feature and keeps its data readable and exportable." (c) Phase 1: "Control panel for the owner of Mahalli: the shops, their mode, enabled features, expiry date and issued codes." (d) Phase 1: "Updating the application from inside it or from a file, in both modes, with an automatic backup first."
- Why it matters: without rows, nothing is planned, built or verified for them; with them, release 1 grows from 108 to 112 features.
- Working assumption: decision 0005 binds the design now; the four rows are approved scope like any other.
- Design guard: the mode and the switches are data about the shop from the first version, so adding the rows later changes no stored record.
- How to confirm: ask the owner.
- Blocking: no. Raised by the owner's request, not in the scope report.

## Notes on sources

- Some names that appeared during the research could not be verified at all (for example «فكسها», «صيانة برو», «الميزان.نت»). Nothing is built on them.
- The figures for internal theft, margins and warranty in the scope report are American or Saudi illustrations. They show direction; they are not numeric targets for a Syrian shop.
