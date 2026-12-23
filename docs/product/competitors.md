# Competitors and the gaps they leave

A condensed English record of the competitor analysis in the approved scope report (`docs/research/product-scope-report.ar.md`, sections 2 and 3, and "عشر ثغرات يتركها المنافسون مفتوحة"). Read it when a spec needs to know what "as good as the competition" means, or when deciding where a feature must be better rather than equal. The report holds the full text and every source link.

Limits of this evidence: no product was trialled. Vendor feature lists are marketing claims that nobody tested independently. "Not mentioned" means the sources read did not mention a feature; it does not prove the feature is absent. Most comparison articles were written by vendors who rank themselves first.

Contents: Nearest competitor · Arabic systems · Syrian desktop accounting · Global systems · Comparison matrix · Prices · Ten gaps

## Nearest competitor: Warshati Plus

The owner asked about "ورشة بلس". That literal name belongs to car-parts and car-service products in Saudi Arabia and Egypt (the Egyptian one is known from a search snippet only), and to one app on Google Play whose content could not be read. The product built for mobile shops with a near-identical name is «ورشتي بلس» (Warshati Plus), and the analysis is built on it (see Q-12).

- Who: developer "raxdev", registered seller an individual, declared base Najaf, Iraq, no legal entity named. Sold through app stores and 15 authorised agents: 11 in Iraq, two in Syria (Hama and Aleppo), one each in Morocco and Lebanon ([warshatiapp.com](https://warshatiapp.com/?lang=en)). The product is recent: the oldest blog post found is dated 15 March 2026.
- Price: 7.99 USD for six months and 14.99 USD a year; WhatsApp notifications are a separate add-on at 2.99 USD a month or 24.99 USD a year; seven-day free trial ([App Store](https://apps.apple.com/iq/app/id6792390292), [warshatiapp.com](https://warshatiapp.com/?lang=en)). Subscription only, tied to device class and to activation codes that do not move between platforms ([support page](https://warshatiapp.com/support/?lang=ar)).
- Platforms: Android, iOS, Windows, macOS. Daily operations work offline; sync, AI and WhatsApp need a connection.
- What it advertises: repair tickets from intake to delivery with statuses, up-front or after-inspection pricing, intake receipt, QR label, photos, parts linked to the ticket for profit per job; barcode sales with discounts, cash, credit and installment sales, coupons and prize draws; stock with low-stock alerts, stock count, shelf locations, parts compatibility search; buying used devices with a cost record; warranties; multiple cash boxes, expenses, customer debts, installment plans, suppliers and purchases, receipt and payment vouchers; per-employee permissions with a log, attendance, payroll and repair commissions; customer file, statements, a public tracking page, a customer portal; daily and monthly profit reports with CSV and PDF export; AI helpers, an inter-shop exchange board, an online store marked "soon", a GSM tools store, and a read-only MCP endpoint.
- Weaknesses visible on its own support page: sync is on demand, not continuous; phone and computer data conflict; deleting the app erases records that were not synced; reports are incomplete when sync is incomplete; activation problems lead the frequently asked questions. Support is text chat only, with no phone or email.
- Not mentioned in any published material: IMEI or serial tracking per unit in stock, multiple currencies with an exchange rate, multiple branches, documented backup and restore, sales and purchase returns, barcode label printing for items, top-up and balance-transfer services.

## Arabic systems: three categories, each leaving half the shop

- Cloud systems from the Gulf and Egypt with a marketing page for mobile shops. Daftra is the richest: stock by quantity or serial number, installments with reminders, shifts and commissions, branch transfers, and a separate repair module that is the only documented repair-order flow in Arabic. It is cloud-based; only its desktop point of sale works offline, and a third-party review, written by a partial competitor of Daftra, reports that sales accept one currency. Qoyod states itself that repair tickets and device status tracking are outside what it covers, and that the device number is typed as free text.
- Desktop retail programs with sync that have a "mobile shop edition". Dexef advertises serial tracking with a warranty period, invoices by WhatsApp, top-up card categories and offline work with cloud sync (snippet only). Al Badr advertises serial registration, a warranty per device, installment sales, debt scheduling and top-up cards deducted from a balance, and says only "a special section for repair services".
- Custom systems built to order through freelancers. Repeated requests of this kind signal that off-the-shelf products do not fit the small shop.

In everything read, Arabic vendors say "serial number", not IMEI. None documents a 15-digit check, a second IMEI for dual-SIM devices, buying a used device from a customer, balance-transfer services, or automatic WhatsApp messages on repair status changes.

## Syrian desktop accounting: good at two currencies, blind to the device

The names in circulation are Windows desktop accounting programs that work offline and are sold as a licence with local support: Al-Ameen (the best documented), Al-Bayan, Al-Rasheed Soft and others. Their shared selling point is SYP with a variable exchange rate. Al-Ameen is described as built for accountants and medium to large companies; its cashier system has controls worth copying: no invoice deletion, manager approval for a manual discount, an alert when the cash drawer opens without a sale, and shift reconciliation. Neither of the two sources read, both promotional articles, mentions serial tracking or a repair module for any Syrian program; this is the most important open question in the Syrian comparison (Q-04). Newer Syrian apps (Siro, Wazn, Hesbeh, Rayyan Pro) market "pound and dollar" and "offline", but they are general accounting and sales programs and none was verified to cover IMEI, repair and top-up together.

## Global systems: deep in repair, built on Western infrastructure

- RepairDesk is the broadest: fast intake with a form builder, checklists before and after repair, passcode capture with automatic deletion when the ticket closes, a mandatory photo before repair, enforced workflows, serialized stock with a log per IMEI, and a buy-from-customer module that ends in a refurbishment ticket whose cost is added to the device cost.
- RepairShopr forces a serial number on every sale line and keeps purchase date, supplier and movements per number, with stock counts and supplier returns.
- Orderry offers what a market without external accounting links needs: cash flow, unlimited cash boxes, settlements with customers and suppliers, and payroll.
- CellSmart adds owner controls: an alert when a transaction is deleted, a sales summary three times a day, and a photo of the seller with every used device.
- Newer entrants: BytePhase (delivery confirmed by a one-time code, external repair tracking, WhatsApp notifications), RepairFlow (one-tap WhatsApp, IMEI scan by camera), SpotsPOS (offline access).

Three things no global system documents in what was read: real operation in two currencies (price in one, payment in another, a cash box per currency), installment plans with a due schedule, and capture of the used-device seller's identity document. Even RepairDesk has no native trade-in against a new device. What reviewers complain about most: failures after updates, old crowded interfaces, weak mobile apps, and paid add-ons.

## Comparison matrix

| Capability | Warshati Plus | Arabic cloud (Daftra, Qoyod) | Desktop with sync (Dexef, Al Badr) | Syrian accounting (Al-Ameen and similar) | Global (RepairDesk, RepairShopr) |
|---|---|---|---|---|---|
| IMEI or serial per unit | not mentioned | Daftra: serial; Qoyod: free text only | serial | not mentioned | yes, with a log per number |
| Repair tickets with statuses | yes | Daftra only (cloud) | Al Badr: a "section", not described | not mentioned | yes, in depth |
| Used-device purchase and trade-in | purchase and sale; trade-in not mentioned | not mentioned | not mentioned | not mentioned | purchase and refurbishment; no seller identity, no native trade-in |
| Top-up and balance transfer | not mentioned | not mentioned | top-up cards only | not mentioned | bill payment for American operators |
| Two currencies with an exchange rate | not mentioned | Qoyod: yes; Daftra: limited | not mentioned | yes | absent in what was read |
| Works offline | yes, with on-demand sync | Daftra desktop point of sale only | Dexef: yes | yes | SpotsPOS only |
| Automatic WhatsApp on repair status | paid add-on | not mentioned | Dexef: invoices only | not mentioned | add-on or higher plan |
| Multiple branches | not mentioned | yes | Al Badr: yes | yes in network editions | yes |
| Installments with a schedule | yes | Daftra: yes | Al Badr: yes | not mentioned | not documented |

## Prices set the ceiling

- Syria, desktop: a one-time licence of about 200 USD for a single user and more than 700 USD for network editions; real prices come as a quote from the reseller.
- Gulf cloud: monthly subscriptions in riyals; Daftra's own guide (September 2025) lists 99, 159 and 199 riyals a month, and a third-party review gives lower figures, so the numbers conflict.
- Global: roughly 39 to 190 USD a month per store in most plans.
- Warshati Plus: 14.99 USD a year.

A Syrian shop owner will compare two numbers: 15 USD a year for an Iraqi app, and 200 USD once for a local accounting program.

## Ten gaps the competitors leave open

These justify a new product. They are ordered roughly by the strength of the evidence that the gap is really empty.

1. **A compliant two-currency engine.** Cost in USD, interface in SYP, profit in both currencies, a rate frozen on every line. Global systems have no multi-currency, Warshati Plus does not mention it, and the Syrian programs that do it well do not know the device.
2. **Continuous sync and documented backup.** The nearest competitor's weak point by its own support page.
3. **IMEI as a first-class field.** Two numbers per device, a format check, a duplicate guard and a life history from one scan. Arabic vendors say only "serial number".
4. **Used-device purchase with the seller's identity, an inspection sheet and two-sided trade-in.** This goes beyond RepairDesk, which documents neither identity capture nor a native trade-in.
5. **Sales and repair together, offline.** The only documented Arabic repair flow is cloud-based, and the programs that work offline have no real ticket.
6. **Balance wallets with shift reconciliation.** No product documents balance-transfer services (and the business model itself needs field confirmation, Q-03).
7. **External repair and workshop accounts.**
8. **Theft controls and owner oversight.** No silent deletion, discount limits, a blind daily close and instant alerts.
9. **Passcode protection.** Encryption, deletion on close, and a log of every reveal.
10. **Local sales and support.** Activation codes through reseller agents, payment in cash or by e-wallet, and phone support, against Warshati Plus's text-chat-only support.
