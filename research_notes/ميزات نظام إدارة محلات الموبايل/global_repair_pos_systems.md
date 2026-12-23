# Leading international software for cell phone retail and phone/electronics repair shops: feature inventory (state as of 23 Dec 2026)

Reading notes for the report writer:

- "Fetched" means the page itself was read on 22-23 Dec 2026. "Snippet" means the fact comes from a search-engine summary of that URL and the page itself could not be opened (RepairDesk's main site and blog, Capterra, GetApp, Software Advice and mygadgetrepairs.com all refused automated fetches: bot wall, HTTP 403 or HTTP 500). Snippet facts are weaker; treat them as leads.
- Most comparison articles in this category are written by a vendor that ranks itself first (SpudgerHQ, SpotsPOS, RepairFlow, CellSmart, RepairDesk, BytePhase). Their descriptions of competitors come from the competitors' public pages, not hands-on testing. This is flagged per item.
- Several third-party pages carry odd dates (titles saying "2027", an article dated October 2026 with prices "checked December 2026"). Prices below carry the date the source says it checked them.
- **[W]** marks a feature that depends on Western infrastructure (card processors, US carriers, QuickBooks/Xero, Twilio-class SMS gateways, US insurers, US parts distributors). The brief states these are unavailable in Syria; I did not independently verify availability per service.

---

## 1. What are the full feature sets of the leading products?

### Takeaway
RepairDesk is the broadest phone-shop-specific suite (ticketing, POS, serialized inventory, trade-in, forms, portal, phone system with AI receptionist, 40+ integrations) and ships 20-30 changes per month; RepairShopr, RepairQ, Orderry, CellStore, CellSmart and My Gadget Repairs cover the same core (ticket, POS, IMEI stock, customer notifications) with different emphases, while Square, Lightspeed and Odoo are general retail/ERP tools that lack phone-specific intake, IMEI checks and grading. Fixably is a niche product for Apple-authorised service providers.

### Cited Findings

#### 1.1 RepairDesk (repairdesk.co)
- Target: single-store, multi-store, franchise and mail-in repair depot businesses (snippet) — [AlternativeTo](https://alternativeto.net/software/repairdesk/about)
- Platform: web/browser. A competitor claims RepairDesk's 2020 iOS/Android apps are no longer listed and the iPad POS app was retired in 2023 ("as of September 2026"); this is a competitor's claim, and an App Store listing titled "RepairDesk App" does appear in search results, so the claim is disputed/unverified — [BytePhase comparison, fetched](https://bytephase.com/bytephase-vs-repairdesk/); contradicted by [App Store listing, snippet](https://apps.apple.com/us/app/repairdesk/id6827493483)
- Core modules named by third parties: repair tickets, estimates, check-in, POS, inventory, purchasing, customer records, invoices, payments, warranties, employee and location management, buyback/trade, self-check-in, repair tracker, reporting, integrations — [SpudgerHQ guide, fetched, vendor-biased](https://spudgerhq.com/guides/best-pos-systems-for-repair-businesses)
- Integrations (as listed on RepairDesk's integrations page, relayed by SpudgerHQ, checked 16 Dec 2026): Payments **[W]** RepairDesk Payments, Square, PayPal, Stripe, Paymentsense, Tyro; Accounting **[W]** QuickBooks, Xero; SMS **[W]** RepairDesk SMS, Clickatell, SMS Broadcast, SMS Global; Marketing Campaigner, MailChimp; Parts suppliers **[W]** Injured Gadgets, MobileSentrix, Reusely, Phone LCD Parts, Wholesale Gadget Parts, Parts4Cell, Nexus Cellular, Balaji Wireless, Mobilenzo, One Source Suppliers; E-commerce WooCommerce, Shopify, STACKS; Other ShipStation, Avalara, Google Calendar, phone system, customer-facing widgets — [SpudgerHQ alternatives page, fetched](https://spudgerhq.com/compare/repairdesk-alternatives)
- RepairDesk claims "40+ integrations" and a developer API (snippet) — [RepairDesk cell phone page](https://www.repairdesk.co/cell-phone-repair-shop-software/); BlockChyp and Square Terminal are named under payments on that page (snippet)
- The official changelog is the best feature-level source. Features shipped May 2025 - Nov 2026, all from [RepairDesk product updates, fetched](https://feedback.repairdesk.co/updates):
  - **Tickets**: new ticket UI; Quick Check-In (one-page, drag-and-drop form builder, templates per repair type, each issue as its own line item with its own price and warranty); repair category tree (multi-level, e.g. Laptop > MacBook > Keyboard); ticket workflows (mandatory workflow selection, highlighting of skipped/violated steps, moving backward); ticket tags; bulk assign; bulk status update by scanning several ticket barcodes; Sub-IDs for each asset in multi-device tickets; clone asset / clone service to quote alternatives; ticket-level shipping address; status-history tab; "days since last update" filter; unread customer email/SMS indicator; line-linked private comments; automatic repair time tracking driven by status; technical repair reports; ticket counter display with custom sort order; multiple tickets on one invoice; select ticket status at checkout.
  - **Custom fields**: conditional (IF/THEN) custom fields for repair jobs; private "for internal use" fields hidden from receipts/emails; attachment fields that capture webcam photos; on-the-fly dropdown values; permission to restrict creating options.
  - **Customer assets**: devices stored on the customer profile with a per-device service log; search assets in POS; update/delete assets.
  - **Labels**: ticket label macros (repair category tree, customer group, additional notes, day of week for created/due dates), serial labels printed from transfer orders, barbell label template, created-date macros for inventory/serial labels.
  - **POS**: discount coupons (fixed/percentage, dates, limits, minimums, auto-apply), percentage line items that auto-recalculate (fees/surcharges), tickets for product/service bundles from POS, billable-hour services in bundles, require product notes at checkout, suggestive-sales alert, paused transactions, POS category images and ordering, add/edit product side drawer, negative-stock control (block selling out-of-stock items), edit misc item cost (activations, fees), PIN-protected user switching, private comments when unlocking POS sections.
  - **Inventory**: product variants (storage, colour, grade) under a base item; merge duplicate products; inventory count revamp (barcode scanning, bulk category adds, audio feedback); inventory aging report (last sold date, days unsold); inventory transfer revamp, transfer order snapshots, match transferred products by SKU; low-stock report with negative-stock filter and cost; granular stock-adjust permissions (increase / decrease / revalue cost); recycle bin for deleted inventory, tickets, invoices, services; parts-only filter; physical location (shelf/bin/drawer) printed on receipts and transfer orders; price sync between stores.
  - **Serialized/IMEI**: dedicated Serials tab and Manage Serials page; serial/IMEI creation history (user, GRN/PO reference); block un-serialized stock for serialized products; bulk serialized import/export with custom attributes (warranty, colour, condition); IMEI/serial in custom reports and on portal ticket lists.
  - **Purchasing**: purchase orders, goods received notes (GRN, exportable), per-supplier tax settings, pending/received/paid/due columns, PO line internal reference/URL, special orders (notes and tracking ID copied to PO), **[W]** OrderSync (import supplier orders; MobileSentrix US/UK/EU) and ScanPro (AI-mapped scanning of supplier items, draft mode, cross-store cost sync).
  - **Trade-in**: separate "Add Trade-In Item" permission, trade-in custom fields (also via Excel), trade-in pre/post checklist, trade-in info shown on refurbishment tickets, retail-price sync with linked inventory item, "last status update" column, seller and buyer employee columns in the Trade-In Report, VAT-margin option to exclude refurbishment costs, WooCommerce trade-in condition sync.
  - **Customer-facing**: rebuilt Customer Facing Display and Self Check-In (code/QR pairing, check-in form builder, terms shown with signing, idle-screen media); Customer Portal (IMEI on ticket list, linked tickets and estimates, hide invoices, share attachments, service visibility, B2B custom repair requests, password change, **[W]** pay with Square); RepairDesk Forms (public intake forms capturing IMEI/serial, passcode and device network, multiple attachments, shipping charge, SMS/email consent, country restrictions, draft tickets for unpaid submissions, **[W]** embedded Stripe / RepairDesk Payments deposits); Appointments Pro widget (brand colours, holiday management, email verification code before booking, per-service online price, hide locations, billable categories/quote requests).
  - **Communications**: RepairDesk Connect revamp (July 2026: live chat, PWA install, automatic review responses, WhatsApp integration, multi-MMS, call logs); grouped device notifications (one message per device); send invoice by SMS as payment link or PDF; customer labels for phone numbers with a primary notification number; marketing call consent captured at POS/ticket/profile; estimate replies and form replies update ticket status automatically; **[W]** Webex Interact two-way SMS replaced Textlocal (Nov 2025).
  - **Phone system and AI**: call logs with daily stats, spam marking, transcripts and recordings; link calls to tickets/leads; Phone System Report (answered vs missed per store); ARIA Report (appointments booked, quotes shared, revenue from ARIA calls); "AI polish" for diagnostic/private notes using custom instructions (Feb 2026).
  - **Finance**: revamped Tax Report (invoice-level, handles partial payments/refunds/discounts), COGS accuracy on cash basis, parts and labour as separate line items with independent tax rules, third-party billing with custom-day payment terms per customer group, customer-group pricing (including $0), subscriptions/recurring billing plans with memberships, gift card export (balances, redemption), consolidated expense PDF by expense code, employee commissions (global toggle; bulk commission import for bill payments), technician gratuity assignment, open cash drawer from Start Shift/End Shift screens, cash register changes in the Activity Log, refund invoices with their own title, **[W]** QuickBooks/Xero sync logs, QuickBooks automated sales tax (US), Avalara, BlockChyp batch report, Square partial-payment links, Stripe invoice links.
  - **Other**: bill payments module (payment history, plan due dates, reminder emails, multi-plan checkout); **[W]** AKKO and Safeware device-protection plans sold through POS; **[W]** ShipStation labels; Shopify/WooCommerce sync; leads module; Microsoft single sign-on; OAuth 2.0 for the API; language editor with one-click translation revert; custom report builder, report sharing (view/edit/export), multi-store report, employee activity report, employee sales performance, employee referral tracking, role-based service visibility, cross-store ticket visibility by role.
  - Bug-fix counts published monthly: 65-125 per month in 2026 (e.g. 114 in July, 96 in September, 79 in November).
- ARIA is an AI phone agent that answers common questions, gathers customer details, gives store directions and handles appointment requests, including after hours (snippet, vendor blog) — [RepairDesk blog, Oct 2026](https://blog.repairdesk.co/2026/10/06/repairdesk-vs-repairshopr-which-offers-better-value-in-2026/)
- B2B Customer Portal lets commercial clients submit tickets, check status and pay invoices online (snippet, vendor blog) — [RepairDesk blog, Jun 2026](https://blog.repairdesk.co/2026/06/12/repairdesk-vs-repairshopr-in-2026-whats-changed-and-what-hasnt/)
- M360 diagnostics integration: runs IMEI, blacklist and diagnostic checks inside RepairDesk (April 2025 changelog); M360 says it can diagnose devices automatically at check-in and attach reports to repair tickets (snippet) — [RepairDesk updates, fetched](https://feedback.repairdesk.co/updates); [M360](https://m360soft.com/promotions/repairdesk)

#### 1.2 RepairShopr (repairshopr.com; same company as Syncro)
- A CellSmart article labels it "RepairShopr (by Syncro)" and positions it for shops repairing a wide range of electronics or offering IT consulting — [CellSmart blog, Sep 2024, fetched, competitor](https://www.cellsmartpos.com/blog/cell-phone-repair-shop-management-software)
- Feature list from the vendor's own page — [RepairShopr features, fetched](https://www.repairshopr.com/features):
  - **CRM**: multiple contacts per customer, referral source tracking, summary billing statements, customer credit, stored credit cards **[W]**, PBX/phone integration for call tracking, customer map (Google Maps).
  - **Customer web portal**: login or email-link access, full account history, PDF downloads, estimate approve/decline, translation.
  - **Tickets**: ticket list by status/problem type/customer/tech; "heads-up" in-shop ticket display for a TV; progress bar workflow; status update with log note in one step; inbound/outbound email and SMS on the ticket; private notes; canned messages; custom ticket fields; built-in time tracker; parts orders linked to tickets; convert charges to invoice in one click; attach images/files via drag-drop, webcam or phone.
  - **Intake form**: custom intake form with shop terms inside the new-ticket flow; digital signature on phone, tablet, touchscreen or USB signature pad, or a paper signature.
  - **Invoicing/estimates**: barcode scanning, recurring invoices, payment links, serial scanning for warranty tracking, custom payment types, deposits; estimates built from inventory, emailed for approval, one-click convert.
  - **Inventory**: reorder reminders, barcode labels, CSV import/export, cost averaging, change history, cost/retail/wholesale prices, attached warranties, vendor and PO system, batch tracking, RMA/return tracking, rework tracking.
  - **POS**: barcode or large-button selection, multiple cash registers, one-click employee switching.
  - **Parts orders**: tracked from order to arrival, attached to tickets, auto-charged on invoicing, notifications to a designated "parts purchaser".
  - **Marketing ("Marketr")**: automated 14-day and 90-day follow-ups, custom campaigns, automatic warranty-expiry emails, customer group targeting.
  - **Leads**: website wizard embeds, customers can create tickets from the website, inbound email parsed into leads, in-store kiosk for customer self-check-in.
  - **Other**: field jobs with two-way Google Calendar sync, HTML/PDF template system with data tags, reporting (plus Domo BI add-on), localisation (international currency and cash denominations, tax-inclusive pricing/VAT invoices, portal translation), multi-location with per-location templates and access, custom domain, time clock, admin/tech permission levels.
  - **Integrations [W]**: QuickBooks, Stripe, PayPal, Authorize.net, Google Calendar, Google Cloud Print, Toggl, TeamViewer and others; Xero, eTech Parts and Slack are named by [SpudgerHQ, fetched](https://spudgerhq.com/compare/repairdesk-alternatives)
- Inventory knowledge base details (serialized stock, refurbs, customer purchases, POs, RMAs, stock takes, bundles) are in section 3 — [RepairShopr KB, fetched](https://repair.uservoice.com/knowledgebase/articles/1934851-inventory)

#### 1.3 Orderry (orderry.com, formerly RemOnline)
- Target: multi-industry service businesses; a competitor notes it is "built for several service industries, not only phone repair" — [SpudgerHQ guide, fetched](https://spudgerhq.com/guides/best-pos-systems-for-repair-businesses)
- Platforms: web, plus an Orderry mobile app for work orders and a separate Dashboard app for owners, on all plans — [Orderry pricing, fetched](https://orderry.com/pricing/)
- Full feature matrix (from the pricing page, fetched 23 Dec 2026) — [Orderry pricing](https://orderry.com/pricing/):
  - Clients: clients and contacts, online booking, customer reviews (5-point; expanded reviews on Business+), lead funnel (Business+).
  - Communication: Instagram and Facebook messaging, WhatsApp two-way (Business+), email, VoIP with AI **[W]** (Aircall, Twilio Voice, Zadarma), SMS **[W]** (Twilio, Bulk SMS, Zadarma), scheduled SMS (Business+).
  - Jobs: job management, estimates, scheduler, job funnel (Business+).
  - Sales/e-commerce: sales, Shopify/WooCommerce/Etsy.
  - Inventory: product posting, articles/barcodes/labels, units of measurement, document editing (Business+), expiration alerts (Business+), stock reservation (Business+).
  - Warehousing: unlimited warehouses, purchase orders, stocktaking, serial tracking, bin locations (Business+).
  - AI tools (all plans): transcription of calls and voice messages, sentiment analysis, product posting from Excel, suggested replies in chats, product recognition by photo.
  - Payments: **[W]** Square, Stripe, SumUp; invoicing; unlimited accounts (cash boxes); prepayments and combined payment methods.
  - Finance: cash flow, balances and settlements, analytics, assortment analysis.
  - Employees: work schedule, clock in/out and timesheets, payroll calculation, tasks.
  - Automation: API, webhooks, MCP, Zapier and Make.
  - Security: 2FA, IP whitelisting, access settings, activity log (Business+).
- Phone-repair page adds: intake and final-test checklists (touchscreen, charging, cameras, audio); statuses Diagnosed / Waiting on parts / In repair / Ready for pickup / Completed; status-change history; unlimited photo/file storage on any plan; search by device, serial, IMEI, phone; IMEI lookup that identifies the device; notifications by SMS or email "in the customer's preferred language"; payment links and QR-code payments where connected; minimum stock settings; **[W]** QuickBooks Online and Xero sync — [Orderry phone repair page, fetched](https://orderry.com/cell-phone-repair-shop-software/)

#### 1.4 RepairQ (Service Central; repairq.io redirects to servicecentral.com)
- Described as "web-based point-of-sale and management software designed specifically for mobile device repair"; reference customers shown include Mobile Klinik, Cell Phone Repair (CPR), C-Spire, Batteries Plus, Experimax, Simply Mac. Sister products: QvoiceAI (AI receptionist for calls and chat) and "RepairQ:Next" (waitlist) — [Service Central RepairQ page, fetched](https://www.servicecentral.com/products/repair-q/)
- Features named: buy, sell, trade and repair at the POS; customers and devices; scan devices for sale or parts; bundled products and services; extended warranties and protection plans; total due and e-signatures on the "Qpop" customer-facing experience; marketing lists; customisable online appointment booking; quotes with conversion tracking; loyalty and store credit; inventory, purchasing and returns (RMAs); employee time and performance; multi-location; **[W]** QuickBooks Online; service approval and waiver signatures; photos and files on tickets; forms and checklists; labour, parts and retail tracked separately; customer updates online or by text/email — [Service Central RepairQ page](https://www.servicecentral.com/products/repair-q/)
- Tier-gated feature list is in section 7 — [RepairQ pricing, fetched](https://repairq.io/products/repair-q/pricing)

#### 1.5 Fixably (fixably.com)
- Target: OEM-authorised service providers, especially Apple Authorised Service Providers; also multi-brand authorised repair, depot operations and refurbishers/recommerce — [Fixably pricing, fetched](https://www.fixably.com/pricing)
- Features listed on the pricing page: Apple GSX integration, Apple purchase invoice handling, labour reimbursement handling, Apple appointment scheduler, custom workflows (up to 5 on the entry tier, unlimited above), basic workflow automations, one-way vs two-way SMS by tier, "Fixably Paperless" (e-signature for order confirmation; photos and supporting documents such as loaner-device handling on higher tiers), customer portal, online payments **[W]** (Stripe; Moneris and CCV on higher tiers), batch import and edit, shipping integrations, custom fields, Google Maps address lookup, B2B service contracts, Slack integration, API access, standard vs custom reports, accounting integrations — [Fixably pricing](https://www.fixably.com/pricing)
- Third-party review (last reviewed 24 Mar 2026, editorial rating 3.5/5): two modules, Repair and Refurb; "smart macros" that the vendor claims automate up to 80% of repair tasks; autofill suggestions from repair history; multi-location stock with consignment tracking; batch repairs; POS; no generative-AI features described — [Tools for Humans, fetched](https://www.toolsforhumans.ai/ai-tools/fixably)

#### 1.6 CellSmart POS (cellsmartpos.com)
- Target: specialty repair stores, phone/wireless retailers (prepaid carrier dealers), electronics stores, wholesalers. Modules named on the homepage: POS, layaway, loyalty, used/resale inventory, employee, alerts, repair, expense, CRM, bill payment module, integrated payment processing and "Access Capital" **[W]**; Spanish-language support; free training and 24/7 support; footer IMEI checker — [CellSmart homepage, fetched](https://www.cellsmartpos.com/)
- Owner-facing alerts: sales status three times a day, an alert when a transaction is deleted, end-of-day summary email; customer texts when a repair is done or a bill is paid, and a reminder two days before a bill is due; commissions module and daily targets for employees; inventory pitched as preventing "inside theft" — [CellSmart homepage](https://www.cellsmartpos.com/)
- Used/resale: attach a photo of the seller to each used item; verify IMEI to confirm a used phone is clean; any mix of serialized and general inventory — [CellSmart blog, Sep 2024, fetched](https://www.cellsmartpos.com/blog/cell-phone-repair-shop-management-software)
- Wireless-retail features: tracks device details, service plans, protection plans and trade-in values; contract renewal alerts; upgrades and activations; individual employee goals and commission tracking — [CellSmart blog, Jan 2024, fetched](https://www.cellsmartpos.com/blog/wireless-store-pos)
- **[W]** Carrier activation platform integrations (e.g. Cequent) and bill pay; strong IMEI/ESN handling; weaknesses per reviewer: dated UI, limited Shopify/WooCommerce integration, basic reporting — [AppIntent, updated 24 May 2026, fetched](https://www.appintent.com/software/point-of-sale/retail/cell-phone-store/)

#### 1.7 CellStore (cellstore.co)
- Positioned for cell phone repair stores, electronics stores and mobile phone wholesalers. Features: repair tracking, customisable checklists, electronic signatures, automated customer communication, custom repair statuses, technician assignment, repair history, online customer portal for repair status; IMEI and serial tracking, IMEI-based sales, low-stock alerts, purchase orders and supplier records; email and SMS, automated reminders; website builder, website widgets and appointment calendar; repair, sales and inventory-usage reports; multi-store — [CellStore features, fetched](https://www.cellstore.co/features.php)
- Repairs searchable by ticket number, customer, IMEI, technician, date started, last updated; stock takes and transfers of serialized devices between locations (snippet) — [CellStore repair tracking page](https://www.cellstore.co/cell_phone_store_repair_tracking_software.php); [CellStore electronics POS page](https://www.cellstore.co/electronic-store-pos.php)

#### 1.8 My Gadget Repairs (MGR, mygadgetrepairs.com) — thin coverage, vendor site returned HTTP 500
- Vendor pages (snippets) describe: creating, assigning and tracking tickets with automation, customer notifications and invoicing; tickets created manually, by bulk XLSX upload or via a "Quick Check-in Wizard"; estimates and appointments built from a ticket; IMEI and serial number tracking; a "Customer Purchases / Buyback / Refurb / Trade-In" module; customer portal on every tier; verticals beyond phones (bike, jewellery) — [MGR features](https://www.mygadgetrepairs.com/features/); [MGR repair and ticketing](https://www.mygadgetrepairs.com/features/repair-ticketing-management/)
- GetApp highlights employee management, API, accounting integration, multi-location, repair tickets and POS (snippet) — [GetApp](https://www.getapp.com/computer-repair-shop-software/a/mygadgetrepair)

#### 1.9 Square and Lightspeed as used by phone stores
- Square for Retail's pages "do not mention repair tickets, device check-in or repair status tracking"; serial numbers, layaways and repair work orders are not listed on its pricing page (snippet, Canadian comparison) — [SpotsPOS guide, fetched](https://spotspos.com/guides/best-repair-shop-software); [ToolboxPOS](https://toolboxpos.ca/compare/lightspeed-vs-square)
- Square offers checkout, payments **[W]**, retail inventory, customer directory, staff tools, estimates, deposits, projects, notes/attachments, invoices, broad hardware — but no purpose-built phone repair ticket with device stages, technician records, QA or pickup — [SpudgerHQ guide](https://spudgerhq.com/guides/best-pos-systems-for-repair-businesses)
- Lightspeed Retail (R-Series) has a Service module with work orders: customer required; Date In and Due; receipt note and internal note; employee per order or per line; default statuses Open / Estimate / Waiting / Finished plus custom statuses (name, order, colour, optional "reserve local inventory"); attach the customer's serialized item; labour priced from a location labour rate or flat override; "Save Parts" checkbox (keep old parts); Warranty checkbox zeroes service cost; items added are reserved; special-order toggle; print tag; print/email quote; emailed payment request for a deposit **[W]**; up to 12 images per order; service locations as workflow stages; calendar feed to Google/Outlook/Apple — [Lightspeed help centre, fetched](https://retail-support.lightspeedhq.com/hc/en-us/articles/229131428-Creating-and-completing-work-orders)
- A Canadian comparison concludes that for phone and repair stores "neither alone" suffices: neither lists repair tickets, IMEI checks or phone grading (snippet) — [ToolboxPOS](https://toolboxpos.ca/compare/lightspeed-vs-square)

#### 1.10 Odoo Repair + POS + Inventory
- Repair order fields: customer, product to repair, quantity, Return (link to the return order), Under Warranty (customer not charged for parts), scheduled date, Responsible, tags, company. Parts lines typed Add / Remove / Recycle with demand, done and "used". Stages: Confirm Repair (reserves components) > Start Repair (Under Repair) > End Repair (Repaired), or Cancel. Non-warranty repairs go through "Create Quotation", which opens a sales order prefilled with parts; labour is added as a service product; internal repair notes tab — [Odoo 18 docs, fetched](https://www.odoo.com/documentation/18.0/applications/inventory_and_mrp/repairs/repair_orders.html)
- A Lot/Serial field appears on the repair order when the product is serial-tracked (snippet) — [Odoo docs, master](https://www.odoo.com/documentation/master/applications/inventory_and_mrp/repairs/repair_orders.html); opening a serial number shows its deliveries, repair orders and parts used — [Hawklify guide, fetched](https://hawklify.com/blog/odoo-repairs-orders-spare-parts-warranty/)
- POS: adding a serial-tracked product prompts for its serial/lot; a missing number does not block the sale but raises a warning (snippet) — [Odoo 18 POS docs](https://www.odoo.com/documentation/18.0/applications/sales/point_of_sale/shop/serial_numbers.html)
- A repair order can be created from a Helpdesk ticket when the Repairs after-sales option is enabled (snippet) — [Odoo 19 docs](https://www.odoo.com/documentation/19.0/applications/services/helpdesk/advanced/after_sales.html)
- No native "repair order from POS" flow was found in Odoo 18/19; phone-specific fields come from third-party apps, e.g. `eg_mobile_repair` storing brand, model, IMEI/serial, warranty status and physical condition (snippet) — [Odoo Apps store](https://apps.odoo.com/apps/modules/18.0/eg_mobile_repair)

#### 1.11 Other products discovered
- **SpudgerHQ**: small-shop phone repair tool; intake with IMEI capture, tickets, technician assignment, "waiting for parts" status, QA step, inventory, purchasing/receiving, serialized assets, POS, deposits, end-of-day close; Square Terminal only **[W]** — [SpudgerHQ guide](https://spudgerhq.com/guides/best-pos-systems-for-repair-businesses)
- **SpotsPOS (RepairSpots)**: native iPhone/iPad app plus web portal; tickets capture passcode, photos and signature; IMEI tracking; buybacks; iPad Repair Board; offline access to repairs, customers and inventory; "Spots Intelligence"; a companion diagnostics app that converts diagnostics into repair orders — [SpotsPOS guide](https://spotspos.com/guides/best-repair-shop-software); [App Store, snippet](https://apps.apple.com/us/app/-/id1623823554)
- **RepairFlow**: web POS plus Android app with real-time sync; built-in one-click WhatsApp updates; IMEI by camera scan on Android — [RepairFlow blog, vendor, updated 4 Dec 2026, fetched](https://repairflow.app/blog/best-cell-phone-repair-software-2026)
- **BytePhase** (India-origin): job sheets; OTP-verified device handover; pickup-and-drop scheduling; outsourced repair tracking; AMC maintenance contracts with renewal alerts; data-recovery module; WhatsApp status notifications and UPI/PhonePe payment links; GST invoicing; native Android and iOS apps on every plan; interface in 9 languages; multi-branch on Enterprise — [BytePhase, vendor, updated 8 Dec 2026, fetched](https://bytephase.com/bytephase-vs-repairdesk/)
- **RepairCMS Ultimate**: repair tickets, barcode/label management, inventory, invoicing, customer portal (snippet) — [Capterra](https://www.capterra.com/p/10025093/RepairCMS-Ultimate/)
- **Wireless-dealer suites [W]**: B2B Soft (carrier activations portal, automated commission and spiff tracking), iQmetrix RQ (carrier activation portals, trade-ins, BI), CelluPos (repair tracker, serialized inventory) — [AppIntent](https://www.appintent.com/software/point-of-sale/retail/cell-phone-store/)
- **Open source** (snippets, GitHub): OpenRepairPOS (tickets, inventory, invoices, reports, IMEI/serial, Cloudflare or Docker deploy), DBRepairs (GPL-3.0, cross-platform, multi-language), mobile-repair-shop, RepairLib (MIT, local-first, web UI/CLI/API/MCP), RepairNOTE (Next.js + MySQL, release "still being prepared") — [OpenRepairPOS](https://github.com/turkert/openrepairpos); [DBRepairs](https://github.com/claudiodb007/DBRepairs); [mobile-repair-shop](https://github.com/SunilBB07/mobile-repair-shop); [RepairLib](https://github.com/obionar/repairlib); [RepairNOTE](https://github.com/srmming/repairnote-open-source)

### Inferences
- The category splits into four families: (1) repair-first suites (RepairDesk, RepairShopr, RepairQ, MGR, CellStore, Fixably); (2) wireless-dealer POS built around carrier activations, bill pay and commissions (CellSmart, B2B Soft, iQmetrix, CelluPos); (3) horizontal service-business platforms (Orderry); (4) general retail POS/ERP (Square, Lightspeed, Odoo). A Syrian phone shop that both sells and repairs needs family (1) depth plus family (2)'s IMEI/commission/owner-alert features, minus the carrier plumbing.
- Odoo, Square and Lightspeed are weak benchmarks for intake and device handling but good benchmarks for generic retail, purchasing and accounting.
- The newest low-priced entrants (SpudgerHQ, SpotsPOS, RepairFlow, BytePhase) compete on mobile-first apps, offline use and WhatsApp, which are the features the older suites lack or charge extra for.

### Gaps
- RepairDesk's own feature, pricing and integrations pages could not be opened (bot verification); its feature list here is reconstructed from the changelog, the help centre and third-party relays.
- My Gadget Repairs: vendor site returned HTTP 500 on every attempt; feature depth is unverified.
- "PhoneTech-style" products, Repair Pilot, mHelpDesk, Reparo and RO App: no usable sources surfaced in the searches run; not covered.
- Whether RepairDesk currently ships native mobile apps is disputed between a competitor page and an App Store listing; not resolved.
- Odoo's own pricing page was not fetched; a native POS-to-repair flow in Odoo 19/20 was not confirmed either way.

---

## 2. How do they implement the repair workflow?

### Takeaway
The common pattern is: fast check-in (wizard or one-page form) that captures customer, device, IMEI, issue, passcode/pattern, condition checklist, photos and a signed terms/waiver; a configurable status pipeline with technician assignment and automatic customer messages; parts reserved or ordered against the ticket; estimate approval by link; and one-click conversion to an invoice. RepairDesk goes furthest (enforced workflows, mandatory photos, conditional fields, auto-clearing passcodes), while Odoo and Lightspeed offer only a generic order with statuses and parts.

### Cited Findings
- **Intake forms**: RepairShopr builds a custom intake form with shop terms into the new-ticket flow — [RepairShopr features](https://www.repairshopr.com/features). RepairDesk has a one-page Quick Check-In built with a drag-and-drop form builder, with templates per repair type, and public "RepairDesk Forms" that create tickets and assets — [RepairDesk updates](https://feedback.repairdesk.co/updates). MGR has a Quick Check-in Wizard and bulk XLSX ticket upload (snippet) — [MGR](https://www.mygadgetrepairs.com/features/repair-ticketing-management/). RepairQ has custom forms (Qpop) from the Essential tier and boilerplate waivers on Starter — [RepairQ pricing](https://repairq.io/products/repair-q/pricing)
- **Pre/post-repair condition checklist**: in RepairDesk it opens from the Details step of a ticket; items are configured per repair category under Store Settings > Repairs > Pre/Post repair condition; a trigger makes it mandatory before booking or after completing a repair (snippet) — [RepairDesk help](https://help.repairdesk.co/portal/en/kb/articles/how-to-add-device-pre-post-repair-condition-12-8-2025). July 2025 added custom condition labels and toggle or dropdown views — [RepairDesk updates](https://feedback.repairdesk.co/updates). Orderry has intake and final-test checklists — [Orderry](https://orderry.com/cell-phone-repair-shop-software/). CellStore has customisable checklists — [CellStore](https://www.cellstore.co/features.php). RepairQ has forms and checklists — [Service Central](https://www.servicecentral.com/products/repair-q/)
- **Passcode/pattern capture**: RepairDesk POS has a "Passcode" entry and a "Pattern Lock" control where staff draw the pattern; a "Show Passcode" button on the ticket (snippet) — [RepairDesk help](https://help.repairdesk.co/portal/en/kb/articles/how-does-the-pos-section-work). Since Feb 2026 passcodes/patterns can be auto-removed when a ticket is closed, for privacy compliance (the vendor cites Quebec's Law 25) — [RepairDesk updates](https://feedback.repairdesk.co/updates). SpotsPOS tickets capture passcode, photos and signature — [SpotsPOS guide](https://spotspos.com/guides/best-repair-shop-software). Lightspeed's help article warns staff not to put login details in work-order notes — [Lightspeed](https://retail-support.lightspeedhq.com/hc/en-us/articles/229131428-Creating-and-completing-work-orders)
- **Customer signature**: RepairDesk captures it at ticket creation or edit, or on the customer-facing display with terms shown at signing (snippet + changelog) — [RepairDesk help](https://help.repairdesk.co/portal/en/kb/articles/how-does-the-pos-section-work); [RepairDesk updates](https://feedback.repairdesk.co/updates). RepairShopr: phone, tablet, touchscreen, USB pad or paper — [RepairShopr features](https://www.repairshopr.com/features). RepairQ: service approval and waiver signatures, total due and e-signature on Qpop — [Service Central](https://www.servicecentral.com/products/repair-q/). Fixably Paperless e-signature for order confirmation — [Fixably](https://www.fixably.com/pricing)
- **Photos**: RepairDesk can require at least one pre-repair device photo before a ticket is confirmed (Aug 2026), with a separate permission for deleting pre/post images — [RepairDesk updates](https://feedback.repairdesk.co/updates). Orderry stores unlimited photos/files on any plan — [Orderry](https://orderry.com/cell-phone-repair-shop-software/). Lightspeed caps at 12 images per work order — [Lightspeed](https://retail-support.lightspeedhq.com/hc/en-us/articles/229131428-Creating-and-completing-work-orders)
- **Statuses and workflows**: RepairDesk workflows can be mandatory, flag skipped or violated steps, and allow backward moves; status changes are audited in the Employee Activity Report — [RepairDesk updates](https://feedback.repairdesk.co/updates). Orderry default statuses: Diagnosed, Waiting on parts, In repair, Ready for pickup, Completed, plus custom job stages — [Orderry](https://orderry.com/cell-phone-repair-shop-software/). Fixably limits custom workflows to 5 on its entry tier — [Fixably](https://www.fixably.com/pricing). Lightspeed custom statuses carry a colour and an optional "reserve inventory" flag — [Lightspeed](https://retail-support.lightspeedhq.com/hc/en-us/articles/229131428-Creating-and-completing-work-orders). Odoo has fixed stages: Confirmed, Under Repair, Repaired, Cancelled — [Odoo docs](https://www.odoo.com/documentation/18.0/applications/inventory_and_mrp/repairs/repair_orders.html)
- **Technician assignment and time**: RepairDesk bulk-assigns tickets, routes portal tickets to a default assignee, and starts/stops the repair clock from status — [RepairDesk updates](https://feedback.repairdesk.co/updates). RepairShopr has a built-in time tracker and a job timer — [RepairShopr features](https://www.repairshopr.com/features); [RepairShopr pricing](https://www.repairshopr.com/pricing). Lightspeed assigns an employee per order or per line — [Lightspeed](https://retail-support.lightspeedhq.com/hc/en-us/articles/229131428-Creating-and-completing-work-orders)
- **Parts reservation and ordering**: Odoo reserves components at "Confirm Repair" and shows a forecast column — [Odoo docs](https://www.odoo.com/documentation/18.0/applications/inventory_and_mrp/repairs/repair_orders.html). Lightspeed reserves items when added to a work order (estimates do not reserve) — [Lightspeed](https://retail-support.lightspeedhq.com/hc/en-us/articles/229131428-Creating-and-completing-work-orders). Orderry gates stock reservation to the Business plan — [Orderry pricing](https://orderry.com/pricing/). RepairShopr tracks special-order parts per ticket and auto-charges them on invoicing — [RepairShopr features](https://www.repairshopr.com/features). RepairDesk special orders copy notes and tracking ID to the PO — [RepairDesk updates](https://feedback.repairdesk.co/updates)
- **Estimates and approvals**: RepairShopr customers preview and approve/decline estimates in the portal — [RepairShopr features](https://www.repairshopr.com/features). RepairDesk: customer replies to an estimate trigger status automation; alerts when a customer adds estimate notes; warranty per service shown on estimates; custom estimate status rules — [RepairDesk updates](https://feedback.repairdesk.co/updates). RepairQ gates "Ticket Approvals" to Essential and tracks quote conversions — [RepairQ pricing](https://repairq.io/products/repair-q/pricing)
- **Notes**: RepairDesk separates diagnostic notes (optionally printed on invoices), private comments (also per line) and customer-visible notes; AI can rewrite notes — [RepairDesk updates](https://feedback.repairdesk.co/updates). RepairShopr has private notes and canned messages — [RepairShopr features](https://www.repairshopr.com/features)
- **QC**: Orderry runs a final-test checklist — [Orderry](https://orderry.com/cell-phone-repair-shop-software/). RepairDesk's post-repair condition checklist can be mandatory (snippet) — [RepairDesk help](https://help.repairdesk.co/portal/en/kb/articles/how-to-add-device-pre-post-repair-condition-12-8-2025). SpudgerHQ has an explicit QA step — [SpudgerHQ guide](https://spudgerhq.com/guides/best-pos-systems-for-repair-businesses)
- **Warranty and re-repair**: RepairDesk has a warranty card on tickets, per-service warranty, a "hide No Warranty on receipts" toggle and part reattachment while managing warranty claims — [RepairDesk updates](https://feedback.repairdesk.co/updates). RepairShopr attaches warranty templates to products, tracks "rework", and uses serial scanning for warranty lookup — [RepairShopr features](https://www.repairshopr.com/features); [RepairShopr KB](https://repair.uservoice.com/knowledgebase/articles/1934851-inventory). Odoo and Lightspeed offer only a warranty checkbox that zeroes charges — [Odoo docs](https://www.odoo.com/documentation/18.0/applications/inventory_and_mrp/repairs/repair_orders.html); [Lightspeed](https://retail-support.lightspeedhq.com/hc/en-us/articles/229131428-Creating-and-completing-work-orders)
- **Ticket labels and tags**: RepairDesk label templates with macros; Lightspeed prints a paper tag; RepairShopr auto-prints barcode labels on creation — [RepairDesk updates](https://feedback.repairdesk.co/updates); [Lightspeed](https://retail-support.lightspeedhq.com/hc/en-us/articles/229131428-Creating-and-completing-work-orders); [RepairShopr features](https://www.repairshopr.com/features)
- **Customer status tracking**: RepairDesk has a customer Repair Tracker widget — [AppIntent](https://www.appintent.com/software/point-of-sale/retail/cell-phone-store/); RepairShopr and RepairQ use portals (RepairQ's online portal is gated to Advanced) — [RepairShopr features](https://www.repairshopr.com/features); [RepairQ pricing](https://repairq.io/products/repair-q/pricing); CellStore has an online portal for repair status — [CellStore](https://www.cellstore.co/features.php)
- **In-shop displays**: RepairShopr "heads-up" ticket display for a wall TV; RepairDesk Ticket Counter Display; SpotsPOS iPad Repair Board — [RepairShopr features](https://www.repairshopr.com/features); [RepairDesk updates](https://feedback.repairdesk.co/updates); [SpotsPOS guide](https://spotspos.com/guides/best-repair-shop-software)
- **Handover control**: BytePhase verifies device handover with an OTP to prevent wrong returns — [BytePhase](https://bytephase.com/bytephase-vs-repairdesk/)
- **Multi-device tickets**: RepairDesk gives each device a Sub-ID with its own label and searchable identifier — [RepairDesk updates](https://feedback.repairdesk.co/updates)

### Inferences
- Three workflow details recur as explicit product decisions and should be designed deliberately: (a) what is mandatory at intake (photos, checklist, signature); (b) who sees which notes (customer, technician-only, internal); (c) the lifetime of the stored passcode (RepairDesk now deletes it at close).
- "Waiting on parts" is a first-class status everywhere, tied to parts ordering; a system for a market with slow parts supply should make this status drive reminders and a parts-to-order list.
- Enforced step order (RepairDesk's workflow violations) and OTP handover (BytePhase) are controls against staff shortcuts and wrong-customer returns, which matter more in owner-absent shops.

### Gaps
- No vendor documentation was found describing how re-repairs are linked to the original ticket (parent/child tickets) beyond RepairDesk's warranty-claim part reattachment and RepairShopr's "rework tracking" label.
- RepairDesk's default status list and the exact content of its customer tracking page were not readable (docs.repairdesk.co returned 404).
- CellSmart's repair module fields are not documented publicly; only "tracks key repair information" and SMS on completion.

---

## 3. How do they handle serialized inventory (IMEI), trade-in/buyback, refurbishing and stock operations?

### Takeaway
Serialized stock is per-unit with a history per IMEI and a hard rule that a serial must be picked at sale; trade-in is a purchase document that feeds a refurbishment ticket whose parts and labour are added to the unit's cost before it moves into sellable inventory. No product reviewed has a documented standard grading scale or built-in ID-document capture; grading is a free condition field or a variant, and seller verification is at most a photo (CellSmart).

### Cited Findings
- **Serialized items (RepairShopr)**: per-unit tracking; serials entered manually or scanned during PO check-in; auto-generated 15-digit serials for items without one; a serial must be selected on each invoice line before sale; the serialized flag cannot be switched off once enabled; each serial keeps purchase date, vendor, PO and activity history — [RepairShopr KB](https://repair.uservoice.com/knowledgebase/articles/1934851-inventory)
- **Serialized items (RepairDesk)**: valid serials required for stock increases and sales (Sep 2026); serial/IMEI creation history with user and GRN/PO reference; Manage Serials page; bulk import/export of serial attributes (warranty, colour, condition); serial labels — [RepairDesk updates](https://feedback.repairdesk.co/updates)
- **Odoo**: POS prompts for a serial but only warns if it is missing (snippet) — [Odoo POS docs](https://www.odoo.com/documentation/18.0/applications/sales/point_of_sale/shop/serial_numbers.html)
- **IMEI checks**: RepairDesk via M360 (IMEI, blacklist, diagnostics) — [RepairDesk updates](https://feedback.repairdesk.co/updates); Orderry IMEI lookup identifies the device — [Orderry](https://orderry.com/cell-phone-repair-shop-software/); CellSmart verifies a used phone's IMEI is clean and offers a public IMEI checker — [CellSmart blog](https://www.cellsmartpos.com/blog/cell-phone-repair-shop-management-software); [CellSmart homepage](https://www.cellsmartpos.com/)
- **Trade-in/buyback (RepairDesk)** — [RepairDesk help, fetched](https://help.repairdesk.co/portal/en/kb/articles/buyback-trade-in):
  - Add a device with Cost (amount paid) and Retail Price; bulk import by CSV; custom fields.
  - The purchase records the "Employee Making Purchase"; buying on behalf of another employee can require that employee's PIN.
  - A purchase can be saved and confirmed later; stock changes only on confirmation; each gets a transaction reference number.
  - Partial payments are not allowed on trade-ins; payout can run through a RepairDesk Pay terminal **[W]**; the seller invoice can be emailed.
  - If the device needs work, a Refurbishment Ticket is created and its cost is added to the item's total cost; condition can be set only after a refurbishment ticket exists.
  - "Move to Inventory" creates a new serialized or non-serialized item or adds to an existing one, mapping manufacturer, model, condition and cost; cost method LIFO, FIFO or WACC.
  - Trade-in toward a new device has no native flow: the documented workaround is a negative-quantity "casual item" on the POS sale.
  - Trade-In Report: total purchases and sales, purchase date, seller, cost, sale price, buyer, invoice ID, IMEI/serial, tax and profit — also [Trade-In Report help, snippet](https://help.repairdesk.co/portal/en/kb/articles/trade-in-report-28-1-2025-1)
- RepairDesk blog guidance: check IMEI against a blacklist and confirm no activation lock before paying; fields at intake are item name, IMEI, manufacturer, model, condition, cost, retail price (snippet, vendor blog) — [RepairDesk blog, Sep 2026](https://blog.repairdesk.co/2026/09/29/how-to-manage-trade-ins-and-buybacks-alongside-repairs-in-one-system/)
- **Customer purchases and refurbs (RepairShopr)**: buying from the public must be enabled in preferences; a purchased device goes to Refurbs with an issue description; labour, inventory parts (reserved and deducted immediately) and one-off items are added; on completion the device returns to inventory with cost increased by all work and parts; deleting a refurb returns it to Customer Purchases — [RepairShopr KB](https://repair.uservoice.com/knowledgebase/articles/1934851-inventory)
- **RepairQ**: "Device Buyback and Trade" is gated to the Essential plan ($90/location/month) — [RepairQ pricing](https://repairq.io/products/repair-q/pricing)
- **Seller identity**: CellSmart attaches a photo of the seller to each used item — [CellSmart blog](https://www.cellsmartpos.com/blog/cell-phone-repair-shop-management-software). RepairDesk's trade-in article does not describe ID capture or seller signature — [RepairDesk help](https://help.repairdesk.co/portal/en/kb/articles/buyback-trade-in)
- **Grading**: RepairDesk models grade as a product variant ("storage, colour, grade") and as a condition attribute on serials — [RepairDesk updates](https://feedback.repairdesk.co/updates). RepairShopr has a condition field (e.g. New or Used) and no variants at all ("each variant must be a separate item") — [RepairShopr KB](https://repair.uservoice.com/knowledgebase/articles/1934851-inventory)
- **Margin-scheme tax on used goods**: RepairDesk supports a VAT margin calculation with an option to exclude refurbishment costs — [RepairDesk updates](https://feedback.repairdesk.co/updates)
- **Bundles**: RepairShopr bundles have their own UPC, a single or per-line price, show as one line to the customer, and can be cloned (e.g. screen replacements across models) — [RepairShopr KB](https://repair.uservoice.com/knowledgebase/articles/1934851-inventory). RepairDesk creates tickets for product/service bundles from POS — [RepairDesk updates](https://feedback.repairdesk.co/updates)
- **Low stock**: RepairShopr uses a reorder point and desired stock level, a daily low-inventory email, and adds low-stock items to a PO by vendor or all at once — [RepairShopr KB](https://repair.uservoice.com/knowledgebase/articles/1934851-inventory). RepairDesk low-stock report with filters, cost and negative-stock view; thresholds exposed in the API — [RepairDesk updates](https://feedback.repairdesk.co/updates)
- **Purchase orders**: RepairShopr PO statuses created > Ordered (email vendor) > Check-In > Finished; receive all or line by line; serial entry at check-in; tracking number; CSV import/export; backorders ("pending orders") fulfilled on receipt — [RepairShopr KB](https://repair.uservoice.com/knowledgebase/articles/1934851-inventory). RepairDesk adds GRNs, supplier tax settings and payment tracking per PO — [RepairDesk updates](https://feedback.repairdesk.co/updates)
- **Supplier RMAs**: RepairShopr Returns Manager statuses: Restock, RMA requested, RMA sent, RMA declined, RMA repaired, RMA refunded, RMA replaced, Breakage, Canceled; replacing a serialized item prompts for the new serial; refunds can push products into the Returns Manager — [RepairShopr KB](https://repair.uservoice.com/knowledgebase/articles/1934851-inventory). RepairQ gates RMA tracking to Essential — [RepairQ pricing](https://repairq.io/products/repair-q/pricing)
- **Stock transfers**: RepairDesk transfer orders with in-transit report and snapshots; RepairQ "Internal Transfers" only on Advanced; RepairShopr's KB does not describe transfers — [RepairDesk updates](https://feedback.repairdesk.co/updates); [RepairQ pricing](https://repairq.io/products/repair-q/pricing); [RepairShopr KB](https://repair.uservoice.com/knowledgebase/articles/1934851-inventory)
- **Stock counts**: RepairShopr Stock Take Lists (by item, category, random sample or all), assignable to a tech and schedulable, scan or type, then a resolve step with a reason per variance (Borrowed, Broken, Lost) and read-only once finalised — [RepairShopr KB](https://repair.uservoice.com/knowledgebase/articles/1934851-inventory). RepairDesk inventory count with barcode scanning and audio feedback — [RepairDesk updates](https://feedback.repairdesk.co/updates)
- **Parts vs inventory**: RepairShopr separates regularly stocked "inventory" from one-off "parts" ordered for a ticket — [RepairShopr KB](https://repair.uservoice.com/knowledgebase/articles/1934851-inventory). Odoo distinguishes parts added, removed and recycled during a repair — [Odoo docs](https://www.odoo.com/documentation/18.0/applications/inventory_and_mrp/repairs/repair_orders.html)
- **Catalogues**: RepairShopr imports standard products/SKUs from iFixit **[W]**; RepairDesk OrderSync/ScanPro map supplier catalogues **[W]** — [RepairShopr KB](https://repair.uservoice.com/knowledgebase/articles/1934851-inventory); [RepairDesk updates](https://feedback.repairdesk.co/updates)

### Inferences
- The "purchase from customer > refurb ticket > cost roll-up > sellable serialized unit" chain is the shared design in RepairDesk and RepairShopr and is the model to copy; both lack a first-class "trade-in as payment on a sale" flow, a structured grading scale and ID-document capture, which are openings for a new product in a market where used phones dominate.
- Because none of the Western suites document seller ID capture, a Syrian product that records seller ID photo, signature and a stolen-device declaration would exceed the benchmark rather than match it.
- Supplier-catalogue integrations are all tied to US/EU distributors and are irrelevant locally; the transferable idea is fast PO creation from a low-stock list and scanning serials at receipt.

### Gaps
- No source confirmed an A/B/C or percentage grading scheme in any reviewed product; a search summary explicitly reported finding none for RepairDesk.
- No source described accessory-specific handling (compatibility by model) beyond variants and categories.
- CellStore and MGR trade-in workflows are named but not documented in anything that could be read.

---

## 4. What customer communication features exist?

### Takeaway
Automatic SMS/email on status change is universal; the differentiating layer is a unified two-way inbox (SMS, WhatsApp, Instagram/Facebook, calls), review requests, appointment widgets, and loyalty/store-credit/gift cards. WhatsApp is native in emerging-market tools (BytePhase, RepairFlow) and an add-on or higher-tier feature in the Western suites.

### Cited Findings
- **Status notifications**: RepairDesk groups messages per device and can notify by SMS and email, with per-customer notification preferences — [RepairDesk updates](https://feedback.repairdesk.co/updates). Orderry sends in the customer's preferred language — [Orderry](https://orderry.com/cell-phone-repair-shop-software/). CellSmart texts when a repair is done — [CellSmart homepage](https://www.cellsmartpos.com/)
- **Two-way messaging on the ticket**: RepairShopr inbound/outbound email and SMS inside the ticket — [RepairShopr features](https://www.repairshopr.com/features). RepairDesk flags tickets with unread customer replies — [RepairDesk updates](https://feedback.repairdesk.co/updates). Fixably: one-way SMS on Basic, two-way on Premium — [Fixably](https://www.fixably.com/pricing)
- **WhatsApp**: RepairDesk Connect added a WhatsApp integration in July 2026 — [RepairDesk updates](https://feedback.repairdesk.co/updates); a competitor table lists WhatsApp as an "add-on" for RepairDesk and RepairShopr and "No" for RepairQ — [RepairFlow blog, vendor](https://repairflow.app/blog/best-cell-phone-repair-software-2026). Orderry two-way WhatsApp only from the Business plan ($99+) — [Orderry pricing](https://orderry.com/pricing/). BytePhase sends WhatsApp status notifications and payment links on its plans — [BytePhase](https://bytephase.com/bytephase-vs-repairdesk/). RepairFlow has built-in one-click WhatsApp — [RepairFlow blog](https://repairflow.app/blog/best-cell-phone-repair-software-2026)
- **Social inboxes**: Orderry connects Instagram and Facebook on all paid plans — [Orderry pricing](https://orderry.com/pricing/)
- **SMS gateways [W]**: Orderry uses Twilio, Bulk SMS, Zadarma; RepairDesk uses RepairDesk SMS, Clickatell, SMS Broadcast, SMS Global, Webex Interact; RepairShopr includes a monthly SMS allowance that varies by plan and claims "worldwide SMS support" — [Orderry pricing](https://orderry.com/pricing/); [SpudgerHQ](https://spudgerhq.com/compare/repairdesk-alternatives); [RepairShopr pricing](https://www.repairshopr.com/pricing); [RepairShopr features](https://www.repairshopr.com/features)
- **Review requests**: Orderry customer reviews on a 5-point scale (expanded on Business); RepairDesk Connect posts automatic review responses — [Orderry pricing](https://orderry.com/pricing/); [RepairDesk updates](https://feedback.repairdesk.co/updates)
- **Marketing automation**: RepairShopr Marketr (14-day and 90-day follow-ups, campaigns, warranty-expiry emails, customer groups) and US-only "snail mail" with paid stamp credits **[W]** — [RepairShopr features](https://www.repairshopr.com/features); [RepairShopr pricing](https://www.repairshopr.com/pricing). RepairQ marketing lists and third-party marketing opt-in — [Service Central](https://www.servicecentral.com/products/repair-q/). RepairDesk captures marketing, SMS and email consent — [RepairDesk updates](https://feedback.repairdesk.co/updates)
- **Loyalty, store credit, gift cards**: RepairQ tracks loyalty and store credit — [Service Central](https://www.servicecentral.com/products/repair-q/). CellSmart loyalty software — [CellSmart homepage](https://www.cellsmartpos.com/). RepairDesk gift cards (balances, redemption) and discount coupons — [RepairDesk updates](https://feedback.repairdesk.co/updates). RepairShopr customer credit — [RepairShopr features](https://www.repairshopr.com/features)
- **Appointment booking**: RepairDesk Appointments Pro widget; RepairQ customisable online booking; Orderry online booking on all paid plans; CellStore appointment calendar; RepairShopr website lead wizard that creates tickets — [RepairDesk updates](https://feedback.repairdesk.co/updates); [Service Central](https://www.servicecentral.com/products/repair-q/); [Orderry pricing](https://orderry.com/pricing/); [CellStore](https://www.cellstore.co/features.php); [RepairShopr features](https://www.repairshopr.com/features)
- **Telephony and AI**: RepairDesk phone system with transcripts and ARIA AI answering; Orderry VoIP with AI transcription and sentiment analysis; Service Central QvoiceAI receptionist — [RepairDesk updates](https://feedback.repairdesk.co/updates); [Orderry pricing](https://orderry.com/pricing/); [Service Central](https://www.servicecentral.com/products/repair-q/)
- **Reminders for recurring payers**: CellSmart texts two days before a bill is due and a thank-you after payment — [CellSmart homepage](https://www.cellsmartpos.com/)

### Inferences
- For Syria, the transferable design is a channel-agnostic notification engine with templates and macros per status; the delivery layer must be swappable (local SMS gateway, WhatsApp, or a "send from the shop's own phone" deep link), because every benchmark product hard-wires Western gateways.
- One-click WhatsApp (a prefilled message opened in the shop's own WhatsApp) as in RepairFlow needs no gateway contract, which makes it the lowest-dependency option; whether BytePhase/RepairFlow use the WhatsApp Business API or deep links was not verified.

### Gaps
- No pricing found for RepairDesk Connect, its phone number add-on or ARIA.
- No reliable detail on how any product implements loyalty point rules (earn/burn rates).
- WhatsApp Business API availability and local SMS gateway options for Syria are outside this research scope.

---

## 5. What financial features exist?

### Takeaway
Every suite has cash registers with shift open/close, deposits/prepayments, refunds, taxes and a QuickBooks/Xero export; fewer have built-in cash-flow accounting, expenses, commissions and payroll calculation (Orderry, CellSmart and RepairDesk are strongest here). Layaway and bill payment are wireless-dealer features; multi-currency is essentially absent from the benchmark set.

### Cited Findings
- **Cash registers and shifts**: RepairShopr multiple cash registers; RepairDesk Start Shift/End Shift screens with cash-drawer button, logged register configuration changes, batch and reconciliation reports with their own permissions; SpudgerHQ end-of-day close — [RepairShopr features](https://www.repairshopr.com/features); [RepairDesk updates](https://feedback.repairdesk.co/updates); [SpudgerHQ guide](https://spudgerhq.com/guides/best-pos-systems-for-repair-businesses)
- **Owner oversight**: CellSmart sends sales status three times a day, an alert when a transaction is deleted, and a day-end email — [CellSmart homepage](https://www.cellsmartpos.com/)
- **Cash flow and accounts**: Orderry has cash flow, unlimited accounts (cash boxes), balances and settlements with customers/suppliers, combined payment methods — [Orderry pricing](https://orderry.com/pricing/)
- **Expenses**: CellSmart expense software; RepairDesk expense reporting with expense codes and a consolidated PDF — [CellSmart homepage](https://www.cellsmartpos.com/); [RepairDesk updates](https://feedback.repairdesk.co/updates)
- **Commissions and payroll**: CellSmart commissions module with daily targets and individual goals; RepairDesk employee commissions, technician gratuity, employee sales performance; Orderry payroll calculation, timesheets and work schedule; RepairShopr time clock; B2B Soft automated commission and spiff tracking — [CellSmart homepage](https://www.cellsmartpos.com/); [RepairDesk updates](https://feedback.repairdesk.co/updates); [Orderry pricing](https://orderry.com/pricing/); [RepairShopr features](https://www.repairshopr.com/features); [AppIntent](https://www.appintent.com/software/point-of-sale/retail/cell-phone-store/)
- **Deposits and partial payments**: RepairDesk online deposit link per device, deposits on forms, signatures plus partial payment on emailed invoices (requires RepairDesk Payments **[W]**); Orderry prepayments; RepairShopr deposit checkout; Lightspeed emailed deposit request — [RepairDesk updates](https://feedback.repairdesk.co/updates); [Orderry pricing](https://orderry.com/pricing/); [RepairShopr features](https://www.repairshopr.com/features); [Lightspeed](https://retail-support.lightspeedhq.com/hc/en-us/articles/229131428-Creating-and-completing-work-orders)
- **Layaway**: CellSmart layaway module — [CellSmart homepage](https://www.cellsmartpos.com/); Lightspeed layaways/special orders — [Lightspeed](https://retail-support.lightspeedhq.com/hc/en-us/articles/229131428-Creating-and-completing-work-orders)
- **Credit sales / terms**: RepairQ net-term invoicing (Advanced); RepairDesk third-party billing with custom payment-term days per customer group; RepairShopr summary billing statements — [RepairQ pricing](https://repairq.io/products/repair-q/pricing); [RepairDesk updates](https://feedback.repairdesk.co/updates); [RepairShopr features](https://www.repairshopr.com/features)
- **Recurring billing**: RepairDesk subscription plans and memberships; RepairShopr recurring invoices — [RepairDesk updates](https://feedback.repairdesk.co/updates); [RepairShopr features](https://www.repairshopr.com/features)
- **Refunds**: RepairDesk refund invoices; trade-in refunds return the unit to inventory; QuickBooks refund mapping by payment method **[W]** — [RepairDesk updates](https://feedback.repairdesk.co/updates); [RepairDesk help](https://help.repairdesk.co/portal/en/kb/articles/buyback-trade-in)
- **Taxes**: tax-inclusive pricing and VAT invoices (RepairShopr); separate tax rules for parts vs labour, VAT margin scheme, tax report (RepairDesk); Avalara **[W]** — [RepairShopr features](https://www.repairshopr.com/features); [RepairDesk updates](https://feedback.repairdesk.co/updates)
- **Currency**: RepairShopr supports "international currency and cash denominations" (a single store currency, localised) — [RepairShopr features](https://www.repairshopr.com/features). SpudgerHQ restricts store currency to AUD, CAD, EUR, GBP or USD — [SpudgerHQ](https://spudgerhq.com/compare/repairdesk-alternatives)
- **Inventory costing**: RepairDesk LIFO, FIFO or WACC; RepairShopr cost averaging — [RepairDesk help](https://help.repairdesk.co/portal/en/kb/articles/buyback-trade-in); [RepairShopr features](https://www.repairshopr.com/features)
- **Accounting integrations [W]**: QuickBooks and Xero across RepairDesk, RepairShopr, Orderry, RepairQ (QuickBooks Online only) — [SpudgerHQ](https://spudgerhq.com/compare/repairdesk-alternatives); [Orderry](https://orderry.com/cell-phone-repair-shop-software/); [Service Central](https://www.servicecentral.com/products/repair-q/)
- **Card processing [W]**: Square, Stripe, PayPal, SumUp, BlockChyp, Authorize.net, Moneris, CCV, Tyro, Paymentsense, RepairDesk Payments, CellSmart integrated processing — [SpudgerHQ](https://spudgerhq.com/compare/repairdesk-alternatives); [Orderry pricing](https://orderry.com/pricing/); [Fixably](https://www.fixably.com/pricing); [RepairShopr features](https://www.repairshopr.com/features)
- **Bill payment [W]**: CellSmart and RepairDesk both have a carrier bill-payment module with commissions — [CellSmart homepage](https://www.cellsmartpos.com/); [RepairDesk updates](https://feedback.repairdesk.co/updates)

### Inferences
- None of the benchmark products documents true multi-currency operation (prices in one currency, payment in another, per-transaction exchange rate, cash drawers per currency). For Syria (SYP/USD dual pricing, cash-heavy) this is a requirement the benchmark does not cover and must be designed from scratch.
- Because accounting integrations are unavailable locally, the Orderry model (built-in cash flow, account balances, supplier/customer settlements, payroll calculation) is the better benchmark than the "export to QuickBooks" model.
- CellSmart's owner alerts (deleted transaction, three daily sales summaries) and RepairDesk's PIN-attributed purchases are theft-control features, a selling point for owner-absent shops.

### Gaps
- No documentation was found for customer installment plans (scheduled multi-payment sales with due dates) in any product; "layaway" (CellSmart, Lightspeed) and RepairDesk's "bill payments ... plan due dates" are the nearest, and their mechanics were not readable.
- Z-report contents and cash-count/denomination screens were not documented in any page that could be read.
- Multi-currency: absence is inferred from silence in sources, not from an explicit vendor statement.

---

## 6. What do reviews say shop owners love, hate and wish existed?

### Takeaway
Owners praise all-in-one coverage, SMS updates and responsive support; they complain about bugs after updates, dated/cluttered interfaces, weak mobile apps, paid add-ons, tier jumps, difficult data export and unreliable third-party integrations. Reddit threads could not be retrieved, so community sentiment rests on review-site summaries and (biased) competitor write-ups.

### Cited Findings
- **Ratings**: RepairDesk 4.7 on Capterra (244 reviews) and 4.7 on G2 (49 reviews); RepairShopr 4.4 (128 reviews); MyGadgetRepairs 4.7 (15 reviews, some from 2018-2019); CellSmart 4.5 (18 reviews); CellStore 31 reviews (snippets) — [Capterra RepairDesk](https://www.capterra.com/p/146659/RepairDesk/reviews/); [G2 RepairDesk](https://www.g2.com/products/repairdesk-repairdesk/reviews); [Capterra MGR alternatives](https://www.capterra.com/p/170715/mygadgetrepairs/alternatives/); [Capterra CellSmart](https://www.capterra.com/p/150535/CellSmart-POS/); [Capterra CellStore](https://www.capterra.com/p/157041/CellStore-Software/reviews/1590193/)
- **RepairDesk praise**: inventory tracking, support, ease of use and POS; it "helps in streamlining all basic operations like Creating Ticket, Creating Invoices, Managing Inventory" (snippet) — [Capterra RepairDesk reviews](https://www.capterra.com/p/146659/RepairDesk/reviews/?page=4)
- **RepairDesk complaints** (snippets): persistent bugs/glitches and slow performance; some features "underdeveloped or buggy"; functions that need an extra fee such as the RD phone number; setup "really left up to the customer"; a Software Advice reviewer said the company kept breaking things while adding workflows enabled by default, and reported QuickBooks sync problems with inventory and COGS; one Trustpilot 1-star calls support "very bad" among several recent 5-star reviews — [Capterra](https://www.capterra.com/p/146659/RepairDesk/reviews/); [GetApp](https://www.getapp.com/customer-management-software/a/repairdesk/reviews/); [Software Advice](https://www.softwareadvice.com/retail/repair-desk-profile/reviews/); [Trustpilot](https://nz.trustpilot.com/review/www.repairdesk.co)
- **RepairDesk per an editorial reviewer**: dated, slow UI on complex tickets; steep pricing tiers for single-location shops; printer setup difficult without paid support — [AppIntent](https://www.appintent.com/software/point-of-sale/retail/cell-phone-store/)
- **RepairShopr complaints** (snippets): frequent crashes and downtime, third-party services "constantly down, almost weekly"; one reviewer says the product stalled after the company launched Syncro; "clunky"; mobile app "not fluid"; "ALMOST complete, but not quite"; limited or buggy payroll and payment integrations; inconsistent support. Praise: good value and feature breadth — [Capterra RepairShopr reviews](https://www.capterra.com/p/133945/RepairShopr/reviews/); [GetApp](https://www.getapp.com/retail-consumer-services-software/a/repairshopr/)
- **RepairShopr per editorial reviewers**: cluttered, dated UI with a steep learning curve; slows with large databases; limited mobile app; basic reporting — [AppIntent](https://www.appintent.com/software/point-of-sale/retail/cell-phone-store/); (snippet) [RepairFlow guide](https://repairflow.app/blog/best-repair-shop-software)
- **CellSmart**: reviewers praise ease of use, loyalty and text alerts; an editorial review cites dated navigation and basic reporting; a competitor post claims users report crashes and limited exports, and another says it can be buggy after updates (competitor-sourced, snippets) — [CellSmart blog](https://www.cellsmartpos.com/blog/cell-phone-repair-shop-software); [AppIntent](https://www.appintent.com/software/point-of-sale/retail/cell-phone-store/); [RepairDesk blog, Aug 2026](https://blog.repairdesk.co/2026/08/28/cellsmart-pos-alternatives-what-to-look-for-before-you-switch/)
- **CellStore**: one reviewer says it takes "a long way to do one ticket" for a basic repair shop (snippet) — [Capterra CellStore](https://www.capterra.com/p/157041/CellStore-Software/reviews/1590193/)
- **RepairQ per an editorial reviewer**: dated, clunky UI needing significant training; higher-end pricing; hard report customisation — [AppIntent](https://www.appintent.com/software/point-of-sale/retail/cell-phone-store/)
- **Fixably**: reviewers value GSX integration removing re-entry; one said demos suggested more workflow flexibility than the product has; high entry price for small shops (snippet + fetched review) — [Capterra Fixably](https://www.capterra.com/p/208839/Fixably/); [Tools for Humans](https://www.toolsforhumans.ai/ai-tools/fixably)
- **Wireless-dealer suites**: B2B Soft bugs in inventory and commission tracking "can last weeks"; iQmetrix opaque pricing and rigid reporting — [AppIntent](https://www.appintent.com/software/point-of-sale/retail/cell-phone-store/)

### Inferences
- "Dated UI" is the single most repeated criticism across RepairDesk, RepairShopr, RepairQ, CellSmart, CelluPos, B2B Soft and iQmetrix in the one editorial source that reviews them all; a clean, fast, mobile-friendly counter workflow is a credible differentiator on its own.
- Wishes implied by complaints: fewer clicks per ticket, stability at the counter, a real mobile app, full data export, transparent pricing without add-on surprises, guided setup/onboarding, and accounting that does not depend on a fragile third-party sync.
- High star ratings coexist with serious bug complaints; RepairDesk's own changelog (65-125 bug fixes a month) is consistent with a broad, fast-moving but unstable surface area.

### Gaps
- Reddit (r/mobilerepair, r/smallbusiness) threads did not surface in any search; no first-hand community quotes are included.
- Capterra, GetApp and Software Advice pages returned HTTP 403; quotes above are from search snippets and lack review dates.
- No review evidence was found for Orderry, Odoo Repair or Lightspeed in a phone-shop context.

---

## 7. What are the price points and how are plans structured?

### Takeaway
Pricing is mostly per store (location) per month with a user cap, in a band of about $39-$190, with ticket caps on the cheapest tiers; newer entrants undercut at $10-$49. Orderry prices by employees plus locations; Fixably caps repairs per year; add-ons (extra users, SMS, phone system, forms, onboarding) are the main hidden cost.

### Cited Findings
| Product | Plans and prices (USD unless noted) | Unit / limits | Date and source |
|---|---|---|---|
| RepairDesk | Essential $99 (billed quarterly) or $79 (annual); Growth $149 or $119; Advanced custom | Per store/month; 5 / 8 / unlimited users per location; unlimited tickets | Checked 16 Dec 2026 — [SpudgerHQ](https://spudgerhq.com/compare/repairdesk-alternatives); "billed monthly" per [SpotsPOS](https://spotspos.com/guides/best-repair-shop-software); contradicted by "$59/mo" verified 13 Feb 2026 in [AppIntent](https://www.appintent.com/software/point-of-sale/retail/cell-phone-store/) |
| RepairShopr | Starter $89.99 monthly / $74.99 annual; Repair Shop $179.99 / $164.99; Big Chain $189.99 / $174.99 | Starter: 1 user, 1 location, 75 tickets+invoices/month; Repair Shop: 10 users, 1 location, unlimited; Big Chain: 10 users, 2+ locations. Same feature list on all tiers; SMS allowance varies by plan | Fetched 23 Dec 2026 — [RepairShopr pricing](https://www.repairshopr.com/pricing); older figures ($59.99, $129) appear in [AppIntent](https://www.appintent.com/software/point-of-sale/retail/cell-phone-store/) and [CellSmart blog](https://www.cellsmartpos.com/blog/cell-phone-repair-shop-management-software) |
| Orderry | Hobby $39; Startup from $69; Business from $99; Enterprise from $199; annual billing saves 10%; 7-day trial | Hobby: 2 employees, 1 location, 100 work orders/sales per 30 days, not extendable. Others include 3 employees; extra employee $6 / $9 / $19; extra location $49 / $79 / $179; caps 15 / 150 / 1,500 employees | Fetched 23 Dec 2026 — [Orderry pricing](https://orderry.com/pricing/) |
| RepairQ | Starter $20; Essential $90; Advanced $150; Professional $180 | Starter per account: 1 user, 1 location, 75 tickets/month after 90 days, 5 GB. Others per location: 5 / 10 / 10 users, unlimited tickets. Add-ons: user $5, 50 tickets $5, Inventory Management $15, Custom Forms (Qpop) $15, Qsite $15. Onboarding $299 / $399, custom support $120/hour | Fetched 23 Dec 2026 — [RepairQ pricing](https://repairq.io/products/repair-q/pricing); older listings show $75 / $125 / $150 — [Capterra](https://www.capterra.com/p/158385/RepairQ/) |
| Fixably | Basic / Premium / Enterprise, quote only | Basic: up to 6,000 repairs/year, 1 location, 10 users; Premium: 12,000 repairs, 5 locations, 50 users | Fetched 23 Dec 2026 — [Fixably pricing](https://www.fixably.com/pricing); a third party lists Starter $169 and Performance $499/month (reviewed Mar 2026, different tier names) — [Tools for Humans](https://www.toolsforhumans.ai/ai-tools/fixably) |
| CellSmart POS | Quote via "Build & Price"; third parties list $80/month, $99/user/month, or $69/month on a multi-year contract | Unclear | [CellSmart homepage](https://www.cellsmartpos.com/); [Software Advice, snippet](https://www.softwareadvice.com/retail/cellsmart-profile); [Capterra, snippet](https://www.capterra.com/p/150535/CellSmart-POS/); [AppIntent, verified 3 Feb 2026](https://www.appintent.com/software/point-of-sale/retail/cell-phone-store/) |
| CellStore | $39/store/month, one plan, 14-day trial | Unlimited users, tickets, invoices; no contract | Checked Dec 2026 — [SpotsPOS](https://spotspos.com/guides/best-repair-shop-software); older listings $29.99-$39.99 — [GetApp, snippet](https://www.getapp.com/retail-consumer-services-software/a/cellstore-software/) |
| My Gadget Repairs | From £20/month flat (GetApp); $99/user/month on Capterra US; tiers with 25 / 75 / unlimited tickets and invoices; free version and trial listed | Ticket caps by tier | Snippets, conflicting — [GetApp](https://www.getapp.com/computer-repair-shop-software/a/mygadgetrepair); [Capterra](https://www.capterra.com/p/170715/mygadgetrepairs/) |
| Square for Retail | Free $0; Plus $49; Premium $149 | Per location/month, plus processing fees **[W]** and hardware | Checked 20 Oct 2026 — [SpotsPOS](https://spotspos.com/guides/best-repair-shop-software) |
| Lightspeed Retail | Conflicting: from $89 (annual), $109, or $139/month | Per location/register | Snippets — [Software Advice comparison](https://www.softwareadvice.com/compare/1932-Lightspeed-Retail/vs/374071-square-for-retail/) |
| Odoo | One App Free; Standard about $24.90/user/month first year then $31.10; Custom about $49 then $61 | Per user, all apps | Third-party figures, vary by source — [Swell](https://www.swell.is/content/odoo-pricing); [Gigabit](https://gigabit.agency/insights/odoo-pricing/) |
| SpudgerHQ | Solo $15/month ($144/year); Team $49/month ($468/year) | Per shop | [SpudgerHQ](https://spudgerhq.com/guides/best-pos-systems-for-repair-businesses) |
| SpotsPOS | Starter $45 (1 employee); Essential $74.99 (3); Pro $89.99 (10); Enterprise 4+ locations | Per employee band | [SpotsPOS](https://spotspos.com/guides/best-repair-shop-software) |
| RepairFlow | Mobile Premium from $9.99/month; Web Pro $39/month | Per shop | [RepairFlow, vendor](https://repairflow.app/blog/best-cell-phone-repair-software-2026) |
| BytePhase | Lite / Basic / Standard / Enterprise from $99/year; regional pricing (USD or INR); tiered by number of employees who log in; "per shop, not per repair" | Per shop | Snippet — [BytePhase pricing](https://pricing.bytephase.com/pricing) |
| RepairCMS Ultimate | €29/month Starter (Capterra) vs €99/month (GetApp) | Flat | Snippets, conflicting — [Capterra](https://www.capterra.com/p/10025093/RepairCMS-Ultimate/) |

- What is gated by tier:
  - RepairQ: buyback/trade, approvals, custom forms, RMA, inventory management and supplier integrations start at Essential; customer portal, multi-store, internal transfers, advanced reporting, net-term invoicing, custom roles and API at Advanced; franchise management, location-specific catalogue, custom report building and webhooks at Professional — [RepairQ pricing](https://repairq.io/products/repair-q/pricing)
  - Orderry: WhatsApp, scheduled SMS, lead and job funnels, stock reservation, bin locations, document editing, activity log and priority human support need Business — [Orderry pricing](https://orderry.com/pricing/)
  - Fixably: two-way SMS, extra payment processors, photo attachments on paperless forms and custom reports need Premium — [Fixably](https://www.fixably.com/pricing)
  - RepairShopr: no feature gating, only tickets, users and locations — [RepairShopr pricing](https://www.repairshopr.com/pricing)
  - RepairDesk: "some features depend on higher tiers or add-ons" — [SpudgerHQ guide](https://spudgerhq.com/guides/best-pos-systems-for-repair-businesses)

### Inferences
- Three pricing archetypes: per-location with user cap (RepairDesk, RepairQ, RepairShopr, Square), per-employee plus location (Orderry, SpotsPOS, BytePhase), flat unlimited (CellStore). Ticket caps appear only on entry tiers (75-100 per month) as an upgrade trigger.
- The benchmark price floor for a credible phone-shop system has dropped to roughly $10-$40/month through 2026 entrants; Western mid-market prices ($80-$190 per store) are far above what small shops in a low-income market can pay, so the emerging-market tools (BytePhase from $99/year, RepairFlow from $9.99/month) are the more relevant price anchors.

### Gaps
- RepairDesk's official pricing page could not be opened; add-on prices (SMS, Connect, phone number, ARIA, Appointments Pro, RepairDesk Forms) are unknown.
- CellSmart, Fixably and Lightspeed prices are either quote-only or conflicting.
- No per-ticket (pay-per-repair) pricing model was found in any product; BytePhase explicitly markets against it.

---

## 8. Consolidated master feature taxonomy (by module)

### Takeaway
The union of features across the benchmark set forms about 16 modules; the list below is the checklist to design against, with the product(s) that evidence each feature.

### Cited Findings
Sources for every item are the per-product findings in sections 1-5; a representative link is repeated per module. Key: RD RepairDesk, RS RepairShopr, OR Orderry, RQ RepairQ, FX Fixably, CS CellSmart, CL CellStore, MGR My Gadget Repairs, LS Lightspeed, OD Odoo, BP BytePhase, SP SpotsPOS, SH SpudgerHQ, RF RepairFlow.

- **Repair ticketing** — [RepairDesk updates](https://feedback.repairdesk.co/updates); [RepairShopr features](https://www.repairshopr.com/features)
  - Quick check-in / wizard / one-page form with templates per repair type (RD, MGR)
  - Customer + device (asset) record with service log per device (RD, RQ, OR)
  - IMEI/serial capture and device identification by IMEI (RD, OR, SH)
  - Repair category tree and per-model price list; multiple issues as separate lines (RD)
  - Passcode and drawn pattern capture; auto-delete on close (RD, SP)
  - Pre/post condition checklists per category, optionally mandatory (RD, OR, CL, RQ)
  - Photos at intake, optionally mandatory; attachments (RD, RS, OR, LS, BP)
  - Terms/waiver with customer e-signature (RD, RS, RQ, CL, FX)
  - Custom statuses; enforced workflows; status history (RD, OR, LS, FX)
  - Technician assignment, bulk assign, default assignee, time tracking/job timer (RD, RS, LS)
  - Custom fields, conditional fields, internal-only fields (RD, RS, FX)
  - Notes: diagnostic, private/internal, customer-visible; canned messages (RD, RS)
  - Parts on ticket with reservation; special-order parts; parts added/removed/recycled (RS, LS, OD, OR)
  - Estimates with online approve/decline; deposit request (RS, RD, RQ, LS)
  - QC / final test step (OR, SH, RD)
  - Warranty per service/part, warranty claims, rework tracking (RD, RS)
  - Ticket labels with barcodes and macros; multi-device sub-IDs; ticket tags (RD, LS, RS)
  - Wall/counter ticket board (RS, RD, SP)
  - OTP-verified handover; pickup-and-drop scheduling; outsourced repair tracking (BP)
  - Mail-in repair, shipping labels and per-ticket shipping address (RS, RD)
  - Combine several tickets into one invoice; ticket-to-invoice in one click (RD, RS)
- **POS / sales** — [RepairDesk updates](https://feedback.repairdesk.co/updates)
  - Barcode or button-grid selling, category images, search (RS, RD)
  - Paused/held sales, quick user switch with PIN (RD, RS)
  - Discounts, coupons, customer-group pricing, wholesale price level (RD, RS)
  - Bundles of products and services; upsell prompts (RS, RD, RQ)
  - Mixed payment methods, deposits, refunds, store credit, gift cards (OR, RD, RQ, RS)
  - Layaway and special orders (CS, LS)
  - Receipts (thermal/A4) with templates; send invoice by email/SMS (RD, RS)
  - Negative-stock blocking; required notes at checkout (RD)
  - Extended warranties / protection plans (RQ, RD, CS)
- **Inventory** — [RepairShopr KB](https://repair.uservoice.com/knowledgebase/articles/1934851-inventory)
  - Categories, variants (storage/colour/grade), condition, physical bin location (RD, RS, OR)
  - Reorder point and desired level, low-stock report and daily email (RS, RD, CL)
  - Stock adjustments with reasons and granular permissions; change history (RD, RS)
  - Stock counts by list/category/random, scan-based, variance reasons (RS, RD, OR)
  - Barcode/label printing; CSV import/export; merge duplicates; recycle bin (RS, RD)
  - Aging/dead-stock report; valuation (LIFO/FIFO/WACC, average cost) (RD, RS)
- **IMEI / serialized stock** — [RepairShopr KB](https://repair.uservoice.com/knowledgebase/articles/1934851-inventory)
  - Per-unit records with full history (purchase, vendor, PO, sale, repairs) (RS, RD, OD)
  - Serial mandatory at sale and at receipt; scan at PO check-in (RS, RD)
  - Serial attributes (colour, condition, warranty); serial labels (RD)
  - IMEI blacklist/lock check; search everything by IMEI (RD via M360, CS, CL)
- **Trade-in / buyback / refurbishing** — [RepairDesk help](https://help.repairdesk.co/portal/en/kb/articles/buyback-trade-in)
  - Purchase from customer with cost and target retail price; seller record (RD, RS, RQ, MGR)
  - Employee attribution with PIN; seller photo (RD, CS)
  - Trade-in checklist; custom fields (RD)
  - Refurbishment ticket with cost roll-up into the unit (RD, RS)
  - Move to inventory as serialized unit; condition set before resale (RD)
  - Trade-in report (profit per unit); margin-scheme VAT (RD)
- **Purchasing and suppliers** — [RepairShopr KB](https://repair.uservoice.com/knowledgebase/articles/1934851-inventory)
  - Supplier records, vendor SKUs, per-supplier tax (RS, RD, CL)
  - Purchase orders with statuses, partial receipt, GRN, payment tracking (RS, RD, OR)
  - Create PO from low-stock/backorder list (RS)
  - Supplier returns/RMA with statuses (RS, RQ)
  - Supplier catalogue/ordering integrations **[W]** (RD, RS)
- **Customers / CRM** — [RepairShopr features](https://www.repairshopr.com/features)
  - Profiles with contacts, devices, history, notes, custom fields, groups (RS, RD, OR)
  - Referral source tracking; leads/lead funnel (RS, OR, RD)
  - Business (B2B) customers with terms and statements (RD, RS, RQ)
  - Consent flags (SMS, email, marketing calls, GDPR) (RD)
- **Communications** — [Orderry pricing](https://orderry.com/pricing/)
  - Status-triggered SMS/email templates with macros; language per customer (RD, OR, RS)
  - Two-way inbox: SMS, WhatsApp, Instagram/Facebook, live chat (OR, RD)
  - Review requests and responses (OR, RD)
  - Campaigns and automated follow-ups (RS, RQ)
  - Telephony with call logs, recordings, transcripts, AI answering (RD, OR, RQ/QvoiceAI)
- **Payments** — [SpudgerHQ](https://spudgerhq.com/compare/repairdesk-alternatives)
  - Integrated card terminals and online payment links **[W]** (all Western suites)
  - Cash, combined methods, prepayments, QR payments where available (OR)
  - UPI/PhonePe links (BP) — an example of localising payments
- **Accounting / finance** — [Orderry pricing](https://orderry.com/pricing/)
  - Cash registers, shifts, drawer control, end-of-day close (RS, RD, SH)
  - Cash flow, multiple accounts, settlements with customers/suppliers (OR)
  - Expenses with categories (CS, RD)
  - Tax reports, tax-inclusive pricing, margin scheme (RD, RS)
  - QuickBooks/Xero sync **[W]** (RD, RS, OR, RQ)
- **Employees** — [RepairDesk updates](https://feedback.repairdesk.co/updates)
  - Roles and granular permissions, PIN login, activity log (RD, OR, RQ)
  - Time clock, schedules, timesheets (RS, OR, RQ)
  - Commissions, targets, tips, payroll calculation (CS, RD, OR)
  - Tasks (OR, BP)
- **Multi-store** — [RepairQ pricing](https://repairq.io/products/repair-q/pricing)
  - Per-location stock, prices, templates, catalogue; location switcher (RS, RQ, RD)
  - Transfers with in-transit tracking (RD, RQ, CL)
  - Consolidated and per-store reports; cross-store ticket visibility by role (RD, RS)
  - Franchise management (RQ)
- **Reports / analytics** — [RepairDesk updates](https://feedback.repairdesk.co/updates)
  - Sales, item-wise, tax, inventory, low stock, aging, trade-in, employee performance, activity (RD, RS, CL)
  - Custom report builder, saved views, scheduled snapshots by email (RD, RQ)
  - Dashboards and owner app (OR, RQ)
  - Owner alerts by SMS/email (CS)
- **Customer-facing portal / widgets** — [RepairDesk updates](https://feedback.repairdesk.co/updates)
  - Repair status tracker / portal with estimate approval and payment (RD, RS, RQ, CL)
  - Online booking widget; repair price calculator/quote; website lead form (RD, RQ, OR, CL, RS)
  - Public intake forms for mail-in (RD)
  - Customer-facing display for totals, terms and signature; self check-in kiosk (RD, RQ, RS)
- **Integrations** — [Orderry pricing](https://orderry.com/pricing/)
  - API, webhooks, Zapier/Make, MCP (OR, RD, RQ, FX)
  - E-commerce sync: Shopify, WooCommerce, Etsy (RD, OR)
  - Diagnostics (M360), insurers (AKKO, Safeware) **[W]**, shipping (ShipStation) **[W]**, Apple GSX **[W]** (RD, FX)
- **Hardware support** — [SpudgerHQ](https://spudgerhq.com/compare/repairdesk-alternatives)
  - Receipt printers, label printers, barcode scanners (USB/Bluetooth), cash drawers (CL, RS, RD)
  - Signature pads, webcams, customer-facing second screen/tablet (RS, RD, RQ)
  - Card terminals **[W]**

### Inferences
- Cross-cutting capabilities that recur in every module and should be platform features, not per-module code: custom fields, document/label templates with macros, role permissions per action, an activity log, and import/export.

### Gaps
- Hardware compatibility lists (specific printer and scanner models) were not readable for any vendor.

---

## 9. Table stakes vs differentiators

### Takeaway
A product without ticketing, IMEI stock, POS, auto-notifications and basic reports is not in the category; differentiation now comes from intake rigour, trade-in/refurb depth, omnichannel messaging, enforcement and audit controls, and customer self-service.

### Cited Findings
- Present in essentially every repair-first product reviewed (table stakes): tickets with statuses and technician assignment; customer and device records; POS linked to inventory; IMEI/serial tracking; estimates and invoices; automatic SMS/email on status; purchase orders; low-stock alerts; sales/inventory/repair reports; roles — [RepairShopr features](https://www.repairshopr.com/features); [CellStore features](https://www.cellstore.co/features.php); [Orderry pricing](https://orderry.com/pricing/); [SpudgerHQ guide](https://spudgerhq.com/guides/best-pos-systems-for-repair-businesses)
- Present in most (expected, sometimes tier-gated): e-signature, checklists, photos, customer portal/status tracking, online booking, multi-store, buyback/trade-in, RMA, time clock — [RepairQ pricing](https://repairq.io/products/repair-q/pricing); [CellStore features](https://www.cellstore.co/features.php); [Service Central](https://www.servicecentral.com/products/repair-q/)
- Present in few (differentiators): enforced workflows with violation flags, mandatory photos, conditional fields, auto-clearing passcodes, multi-device sub-IDs, AI note polish and AI phone agent, form builder for self check-in (RepairDesk) — [RepairDesk updates](https://feedback.repairdesk.co/updates); built-in cash flow, payroll calculation, social inboxes, AI call transcription and photo product recognition, MCP (Orderry) — [Orderry pricing](https://orderry.com/pricing/); owner alerts on deleted transactions, seller photo, commissions with daily targets, layaway, bill pay (CellSmart) — [CellSmart homepage](https://www.cellsmartpos.com/); OTP handover, pickup/drop, outsourced-repair tracking, native WhatsApp (BytePhase) — [BytePhase](https://bytephase.com/bytephase-vs-repairdesk/); offline mode and native iPad app (SpotsPOS) — [SpotsPOS guide](https://spotspos.com/guides/best-repair-shop-software); refurb cost roll-up (RepairDesk, RepairShopr) — [RepairShopr KB](https://repair.uservoice.com/knowledgebase/articles/1934851-inventory)

### Inferences
- Table stakes for the new system: check-in with IMEI, issue, passcode/pattern, condition checklist, photos and signature; status pipeline with technician; parts from stock; invoice/receipt and label printing; serialized stock with mandatory IMEI at sale; POS for accessories; purchase orders and low-stock list; customer notifications; cash register shifts; basic reports; roles with PIN.
- Differentiators most relevant to Syria (because the benchmark is weak or absent there): multi-currency with daily rate; offline-tolerant operation; WhatsApp-first communication without a gateway; structured used-phone buyback with seller ID, grading and margin per unit; built-in simple accounting (cash boxes, expenses, supplier/customer debts, installments); Arabic-first RTL UI; theft controls (deleted-transaction alerts, PIN attribution, activity log); low price.
- Features to deprioritise for Syria (Western plumbing): card terminals, carrier activations and bill pay, QuickBooks/Xero, Avalara, insurer plans, ShipStation, US supplier catalogues, Apple GSX, snail mail.

### Gaps
- The table-stakes classification is my synthesis from vendor pages; no independent market study ranking feature prevalence was found.

---

## 10. Recent innovations (2025-2026)

### Takeaway
The 2025-2026 wave is AI on the communication layer (voice agents, transcription, suggested replies, note rewriting), customer self-service (QR-paired self check-in, form builders, booking widgets with verification), diagnostics-tool integration, WhatsApp/social inboxes, and agent/API openness (MCP, OAuth).

### Cited Findings
- **AI voice receptionists**: RepairDesk ARIA books appointments, shares quotes and is reported per store with attributed revenue; Service Central QvoiceAI handles calls and chat — [RepairDesk updates](https://feedback.repairdesk.co/updates); [Service Central](https://www.servicecentral.com/products/repair-q/)
- **AI on text and data**: RepairDesk "AI polish" rewrites diagnostic/private notes (Feb 2026) and ScanPro uses AI mapping of supplier items; Orderry offers call/voice-message transcription, sentiment analysis, suggested chat replies, product recognition by photo and AI product import from Excel on all paid plans — [RepairDesk updates](https://feedback.repairdesk.co/updates); [Orderry pricing](https://orderry.com/pricing/)
- **Agent connectivity**: Orderry lists MCP alongside API and webhooks; open-source RepairLib and OpenRepairPOS advertise MCP / "works with Claude and ChatGPT" (snippets); a third party offers an MCP that opens an Odoo warranty repair from a photo of a label — [Orderry pricing](https://orderry.com/pricing/); [RepairLib](https://github.com/obionar/repairlib); [OpenRepairPOS](https://github.com/turkert/openrepairpos); [Hawklify](https://hawklify.com/blog/odoo-repairs-orders-spare-parts-warranty/)
- **Self-service intake**: RepairDesk rebuilt its Customer Facing Display and Self Check-In in Nov 2026 (code/QR pairing, check-in form builder, terms with signing) and lets staff review customer-entered changes before applying them; RepairShopr has an in-store kiosk for self check-in; RepairQ Qpop presents totals and signatures — [RepairDesk updates](https://feedback.repairdesk.co/updates); [RepairShopr features](https://www.repairshopr.com/features); [Service Central](https://www.servicecentral.com/products/repair-q/)
- **Online booking and forms**: Appointments Pro (email verification code, holiday blocking, online price per service, quote requests); RepairDesk Forms with embedded payment and draft tickets for unpaid submissions — [RepairDesk updates](https://feedback.repairdesk.co/updates)
- **Diagnostics integrations**: M360 inside RepairDesk (IMEI, blacklist, diagnostics; reports attached to tickets, April 2025); SpotsPOS diagnostics app turns results into repair orders; Phonecheck is described as a diagnostics/certification tool for refurbishers, with no direct integration to RepairDesk or RepairQ found — [RepairDesk updates](https://feedback.repairdesk.co/updates); [M360](https://m360soft.com/promotions/repairdesk); [App Store, snippet](https://apps.apple.com/us/app/-/id1623823554); [CellSmart blog, snippet](https://www.cellsmartpos.com/blog/electronics-repair-shop-software-pos-providers)
- **Automation and enforcement**: automatic repair time tracking from status, status changes triggered by customer replies, mandatory workflows with violation flags, auto-clear passcodes, mandatory pre-repair photos — [RepairDesk updates](https://feedback.repairdesk.co/updates); Fixably "smart macros" (vendor claim of up to 80% of repair tasks) — [Tools for Humans](https://www.toolsforhumans.ai/ai-tools/fixably)
- **Messaging**: RepairDesk Connect revamp (live chat, PWA, WhatsApp, automatic review responses, July 2026); Orderry Instagram/Facebook/WhatsApp inbox; RepairFlow one-click WhatsApp — [RepairDesk updates](https://feedback.repairdesk.co/updates); [Orderry pricing](https://orderry.com/pricing/); [RepairFlow](https://repairflow.app/blog/best-cell-phone-repair-software-2026)
- **Platform**: OAuth 2.0 for the RepairDesk API (Dec 2025), Microsoft SSO (Nov 2026), recycle bin with logged restores (Jul 2026), scheduled report snapshots — [RepairDesk updates](https://feedback.repairdesk.co/updates)
- **Mobile/offline-first entrants**: SpotsPOS offline access; RepairFlow Android app with camera IMEI scan; BytePhase native apps on every plan — [SpotsPOS guide](https://spotspos.com/guides/best-repair-shop-software); [RepairFlow](https://repairflow.app/blog/best-cell-phone-repair-software-2026); [BytePhase](https://bytephase.com/bytephase-vs-repairdesk/)

### Inferences
- AI features that work without Western telephony and are cheap to add in a new system: rewriting technician notes into customer-ready text, suggested replies, product/part recognition from a photo, and importing supplier price lists from spreadsheets. AI phone agents depend on VoIP providers **[W]** and are a poor fit locally.
- QR-based self check-in on the customer's own phone removes the need for kiosk hardware and suits small shops.
- Camera-based IMEI scanning on a phone replaces barcode scanners for the smallest shops.

### Gaps
- No pricing, accuracy data or independent evaluation was found for ARIA, QvoiceAI or Orderry's AI tools.
- Automated cosmetic grading (photo-based) appeared only as third-party tools (inphox, Device Network) in search results and was not investigated.
- "RepairQ:Next" is announced as a waitlist only; its scope is unknown.
