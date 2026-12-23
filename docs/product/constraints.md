# Syria constraints register

Nine dated facts about Syria, each with the design decision it forces. They come from the approved scope report (`docs/research/product-scope-report.ar.md`, section "تسع حقائق سورية مؤرَّخة تتحوّل إلى قرارات تصميم"), researched in December 2026.

How to use this file:

- The design decisions are binding product rules. A spec or a change that conflicts with one stops and goes to the owner; it is not worked around.
- The decisions are conclusions from research, not legal text. Where a fact is weak, the linked open question in `docs/product/open-questions.md` says what must be confirmed.
- "Snippet only" means the source page was not opened and the fact comes from a search-engine summary.
- The facts will change. When one does, a session adds a dated line with the source under "Change log" at the end and tells the owner; the entry's design decision is rewritten only with the owner's approval. That regulations keep changing is itself the main lesson: anything a regulator or operator can change is data and settings, never code.

Contents: C-01 new pound · C-02 exchange rate · C-03 SYP-only display · C-04 e-wallets · C-05 operators · C-06 device registration · C-07 invoice and tax · C-08 power and internet · C-09 service availability · Cross-cutting rule · Change log

## C-01 New Syrian pound

**Fact.** The new pound entered circulation on 1 January 2026 at 100 old = 1 new, and the central bank announced the withdrawal of the old pound from circulation on 2 August 2026 ([Euronews](https://arabic.euronews.com/2026/12/21/1-year-since-removal-two-zeros-syria-new-lira-declines-inflation-soars-to-38)). The pound divides into 100 piastres, prices accept fractions, and the total is rounded at payment to the nearest circulating denomination ([Lana](https://lanatime.com/news/%D8%B3%D9%88%D8%B1%D9%8A%D8%A7-79-2026-01-02/)). Markets in Damascus and its countryside had not adapted to the removal of the two zeros by September 2026 (snippet only, [Enab Baladi](https://english.enabbaladi.net/archives/2026/09/successes-and-failures-of-syrias-new-currency-replacement/)).

**Design decision.**
- SYP amounts carry two decimal places.
- The cash rounding rule is configurable.
- A one-time migration tool divides old balances by 100.
- An optional on-screen switch "show the equivalent in old pounds" (أظهر المعادل بالليرة القديمة) serves people who still think in old figures.

**Affects.** Modules 08, 10, 11, 13, 17.

## C-02 Exchange-rate volatility

**Fact.** The official rate rose from about 110 new pounds per US dollar at launch to 134.50 in late November 2026 ([Al-Modon](https://www.almodon.com/economy/2026/11/25/%D8%A7%D9%84%D9%85%D8%B1%D9%83%D8%B2%D9%8A-%D8%A7%D9%84%D8%B3%D9%88%D8%B1%D9%8A-%D9%8A%D8%B1%D9%81%D8%B9-%D8%B3%D8%B9%D8%B1-%D8%B5%D8%B1%D9%81-%D8%A7%D9%84%D9%84%D9%8A%D8%B1%D8%A9-%D8%A3%D9%85%D8%A7%D9%85-%D8%A7%D9%84%D8%AF%D9%88%D9%84%D8%A7%D8%B1)). The parallel rate went from about 119 to 157–158 on 17 December 2026, and inflation was about 38% in October 2026 ([Euronews](https://arabic.euronews.com/2026/12/21/1-year-since-removal-two-zeros-syria-new-lira-declines-inflation-soars-to-38)).

**Design decision.**
- Cost and base price are stored in USD.
- The exchange rate comes from a dated table that the owner sets. It is never fetched automatically.
- The rate used is frozen on every invoice line.
- Profit is calculated in USD and in SYP, with a separate line for exchange-rate difference.
- Two rate types are kept per day: official and market.

**Affects.** Modules 01, 02, 03, 04, 06, 08, 09, 10, 11, 13.

## C-03 SYP-only customer-facing prices and documents

**Fact.** A Ministry of Finance circular of 13 December 2026 addressed public bodies. A circular of 16 December 2026 then obliged shops to display prices in SYP and banned pricing, advertising or selling in any other currency, with patrols and a three-day grace period in Azaz ([Al Jazeera](https://www.aljazeera.net/news/2026/12/18/%D8%AA%D9%88%D8%AC%D9%87-%D8%AD%D9%83%D9%88%D9%85%D9%8A-%D9%84%D8%AD%D8%B5%D8%B1-%D8%A7%D9%84%D8%AA%D8%AF%D8%A7%D9%88%D9%84-%D8%A8%D8%A7%D9%84%D9%84%D9%8A%D8%B1%D8%A9)).

**Design decision.**
- Everything the customer sees is in SYP only by default: price label, receipt, price list, customer display, WhatsApp messages.
- The USD view is an internal layer for the owner and can be switched off completely.
- The "display-currency policy" is a setting per branch, not fixed code.

**Why this needs care.** This is the most legally sensitive decision and the most recent one. Economists quoted by Al Jazeera on 18 December 2026 say traders still base prices on the dollar, and the price lists of the large distributors move with the exchange rate because devices are imported in dollars ([Emmatel price list](https://brandiphone.com/%D9%86%D8%B4%D8%B1%D8%A9-%D8%A3%D8%B3%D8%B9%D8%A7%D8%B1-%D8%A7%D9%84%D8%AC%D9%88%D8%A7%D9%84%D8%A7%D8%AA-%D9%81%D9%8A-%D8%B3%D9%88%D8%B1%D9%8A%D8%A7/)). So the internal USD basis is a real need and the SYP interface is a legal obligation. The text of the 16 December circular was not read directly: it is not known whether it tolerates internal books in USD or debts recorded in USD, nor which rate (official or market) must be used for conversion (Q-02). The system therefore ships compliant by default (sell, display and invoice in SYP only). Settings for other currencies stay in the owner's hands and are the owner's responsibility after legal advice; they are never enabled in advance.

**Affects.** Modules 01, 02, 03, 04, 08, 10, 11, 13, 14.

## C-04 No merchant API was found for any e-wallet

**Fact.** Sham Cash announced more than 4.2 million users in May 2026 ([SANA](https://sana.sy/locals/2470558/)), and Syriatel Cash offers merchant payment by QR ([Levant Business](https://levantbusiness.com/2026/08/24/electronic-payment-companies-syria/)). Central bank decision 1124 (August 2026) set three licence categories ([Economist-sy](https://economist-sy.com/2026/08/19/%D8%A7%D9%84%D8%AF%D9%81%D8%B9-%D8%A7%D9%84%D8%A5%D9%84%D9%83%D8%AA%D8%B1%D9%88%D9%86%D9%8A-%D9%81%D9%8A-%D8%B3%D9%88%D8%B1%D9%8A%D8%A7-%D8%A5%D9%86%D9%82%D8%A7%D8%B0-%D9%84%D9%84%D8%B3%D9%8A%D9%88/)). In December 2026 the governor said Sham Cash had not completed the licence conditions and gave the platforms six months (snippet only, [Kassioun](https://kassioun.org/syria/item/87460:hakm-almsrf-almrkzy-sham-kash-lm-tunjz-shrwt-altrkhys)). No merchant API documentation was found for any e-wallet.

**Design decision.**
- Payment methods are a list the shop defines (data, not code), because an e-wallet's name or legal entity may change within months.
- An e-wallet payment is recorded manually with a reference number and an optional photo of the notification. No network verification may hold up a sale.
- Each e-wallet has its own cash box.
- The shop's static QR code can be printed on the receipt.
- Release 1 promises no automatic payment.

**Affects.** Modules 07, 08, 11, 18.

## C-05 Mobile operators are changing

**Fact.** An international tender for a licence to replace MTN was launched on 3 March 2026 ([Enab Baladi](https://www.enabbaladi.net/798414/%D9%85%D8%B2%D8%A7%D8%AF-%D9%84%D8%A8%D8%AF%D9%8A%D9%84-mtn-%D9%81%D9%8A-%D8%B3%D9%88%D8%B1%D9%8A%D8%A7-%D8%A8%D8%A7%D8%B3%D8%AA%D8%AB%D9%85%D8%A7%D8%B1%D8%A7%D8%AA-%D9%82%D8%AF-%D8%AA%D8%AA%D8%AC/)). Zain won it around 1 July 2026, with commercial launch targeted for the first quarter of 2027 (snippet only, [Mobile World Live](https://www.mobileworldlive.com/operators/zain-wins-25-year-syria-telecoms-licence-for-750m/)).

**Design decision.**
- Operators, USSD codes, bundle lists, commissions and e-wallet names are tables the shop edits, each with an effective date.
- No operator name is written in code.

**Affects.** Modules 07, 13.

## C-06 Device registration and customs

**Fact.** The old system (a declaration fee per device and blocking of undeclared devices) was suspended for individuals until 1 June 2025 (snippets only, [Erem News](https://www.eremnews.com/economy/o6civpj)). No reliable source was found for what replaced it afterwards. The regulator announced that import approvals for 2G/3G-only phones stop from October 2026 (snippet only, [Syria 360](https://syria-360.com/2026/09/03/%D8%AD%D8%B8%D8%B1-%D8%A5%D8%AF%D8%AE%D8%A7%D9%84-%D9%87%D9%88%D8%A7%D8%AA%D9%81-%D8%A7%D9%84%D8%AC%D9%8A%D9%84%D9%8A%D9%86-%D8%A7%D9%84%D8%AB%D8%A7%D9%86%D9%8A-%D9%88%D8%A7%D9%84%D8%AB%D8%A7%D9%84/)).

**Design decision.**
- Registration or customs status is an optional attribute of each IMEI: status, fee, fee currency, date, who paid, receipt reference. It can be switched off completely and switched back on if the fee returns. The fee is added to the device cost.
- The item card has a "network generation" attribute.
- IMEI 1 and IMEI 2 are mandatory whatever the rule is (for a phone that has only one IMEI, see Q-13).

**Affects.** Modules 01, 02. Depends on Q-01.

## C-07 Invoice and tax

**Fact.** A decision of 17 November 2025 obliges producers, importers and wholesalers to issue compliant invoices that state the seller's name and address, the item, the quantity, the price and the total, and penalises a retailer who does not display prices ([Al-Araby Al-Jadeed](https://www.alaraby.co.uk/economy/%D9%81%D9%88%D8%A7%D8%AA%D9%8A%D8%B1-%D9%86%D8%B8%D8%A7%D9%85%D9%8A%D8%A9-%D9%84%D8%B6%D8%A8%D8%B7-%D8%A7%D9%84%D8%A3%D8%B3%D9%88%D8%A7%D9%82-%D9%88%D8%AD%D9%85%D8%A7%D9%8A%D8%A9-%D8%A7%D9%84%D9%85%D8%B3%D8%AA%D9%87%D9%84%D9%83%D9%8A%D9%86-%D9%81%D9%8A-%D8%B3%D9%88%D8%B1%D9%8A%D8%A9)). A draft general sales tax of about 5% with e-invoicing tied to the tax authority was, as far as found, still a draft with no confirmed effective date (snippets only, [Souria Alghad](https://www.souriaalghad.com/tax-law-sales-syria/)).

**Design decision.**
- Every sale produces an Arabic invoice in SYP with the shop's name and address, the date, the item, the quantity, the price and the total.
- Supplier invoices are stored together with their photo.
- Shelf price labels can be printed.
- The tax engine is configurable and off by default.
- The data model is ready for e-invoicing: sequential numbering without gaps, and an issued invoice is never edited but reversed with a credit note.

**Affects.** Modules 03, 08, 09, 18. Depends on Q-09.

## C-08 Unreliable power and internet

**Fact.** Electricity supply improved from about 8 to 20 hours a day in the first half of 2026 and then fell back in several governorates in November 2026 (snippets only, [Syria TV](https://www.syria.tv/%D9%85%D9%86-8-%D8%A5%D9%84%D9%89-20-%D8%B3%D8%A7%D8%B9%D8%A9-%D8%AA%D8%BA%D8%B0%D9%8A%D8%A9-%D8%A7%D9%84%D8%A8%D8%B4%D9%8A%D8%B1-%D9%8A%D8%B3%D8%AA%D8%B9%D8%B1%D8%B6-%D8%AD%D8%B5%D9%8A%D9%84%D8%A9-%D9%82%D8%B7%D8%A7%D8%B9-%D8%A7%D9%84%D9%83%D9%87%D8%B1%D8%A8%D8%A7%D8%A1-%D9%81%D9%8A-%D8%B3%D9%88%D8%B1%D9%8A%D8%A7-%D8%AE%D9%84%D8%A7%D9%84-2026)). Average internet speed was reported at 3.31 Mbit/s in February 2026 ([Al Jazeera](https://www.aljazeera.net/ebusiness/2026/2/10/%D9%87%D9%84-%D9%8A%D9%86%D8%AC%D8%AD-%D8%B3%D9%8A%D9%84%D9%83-%D9%84%D9%8A%D9%86%D9%83-%D9%81%D9%8A-%D8%A5%D9%86%D9%82%D8%A7%D8%B0-%D8%A7%D8%AA%D8%B5%D8%A7%D9%84%D8%A7%D8%AA)). Internet users are 35.8% of the population, against 21.2 million cellular connections of which 95% are broadband ([DataReportal](https://datareportal.com/reports/digital-2027-syria)).

**Design decision.**
- Working offline is a requirement, not an option: every device has a local database.
- Saves are atomic, and the invoice or ticket in progress is saved automatically in case the power goes out.
- Sync runs in the background in small compressed batches that can resume.
- A local-network mode works inside the shop.
- An Android phone on cellular data is a first-class client, not a companion app.
- Every feature that assumes the customer has internet has a printed or image alternative.

**Affects.** All modules; specified in module 16.

## C-09 Foreign services are unavailable or unstable

**Fact.** Comprehensive US sanctions ended legally (the programme was terminated on 1 July 2025 and the Caesar Act was repealed in December 2025), but PayPal declined to serve Syria in March 2026 ([Unblock Syria](https://unblocksyria.com/en/articles/syria-sst-removal-what-it-changes)). Google Play does not list Syria for developer registration, paid apps or billing, and Apple has no Syrian store in its official list (November 2026, [Innoveev](https://www.innoveev.com/guides/publish-app-store-google-play-syria)). Google Cloud, AWS and Azure do not list Syria for billing ([Innoveev](https://www.innoveev.com/guides/hosting-app-syria)). Meta for Developers is blocked (snippet only, [Unblock Syria](https://unblocksyria.com/en/services/meta-for-developers)), and Twilio stopping SMS delivery to Syria was reported by one commercial source (snippet only, [Sent.dm](https://www.sent.dm/resources/syria-sms-guide)).

**Design decision.**
- Distribution is a direct APK file and a Windows installer, with a free Google Play listing from a non-Syrian developer account if possible. iOS is low priority.
- Licensing uses activation codes that are verified offline and sold through reseller agents for cash or by e-wallet.
- Default notifications are "share through WhatsApp from the shop's phone" with a link that carries ready text. No WhatsApp Business API and no SMS gateway.
- The system depends on no single foreign service to work. The server can be hosted in a Gulf region or in the national data centre.

**Affects.** Modules 14, 16, 17, 18; also the technology decisions in `docs/decisions/README.md`.

## Cross-cutting rule: regulatory change is a design requirement

In twelve months the currency changed, the SYP circular was issued, one of the two operators changed owner, the e-wallets entered a new licensing track, and the device registration rule is still unknown. A system that writes operator names, e-wallet names, currencies and fees in its code needs an update with every decision. A system that keeps them as tables and settings, edited by the owner or the reseller agent, adapts the same day. Treat every such value as data with an effective date.

## Change log

- 2026-12-23: register created from the approved scope report. No changes since.
