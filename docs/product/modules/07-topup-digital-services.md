# 07 — Top-up, Bills and Digital Services

- Module code: `TOP`
- Arabic name: الشحن والفواتير والخدمات الرقمية
- Source: approved scope report, section 4.7 (`docs/research/product-scope-report.ar.md`)

## Purpose
This module covers the shop's agency sales: mobile top-up, balance transfers, bill payment, game cards and related digital services. Top-up is an agency sale with a small commission and a separate revenue line. The proposed model gives the shop one balance wallet per channel, records each operation manually, and reconciles each balance wallet by hand at the end of the shift.

## What the evidence says
This is the least documented section of the report. The sources confirm only the general structure:

- Top-up is an agency sale with a small commission and an independent revenue line ([Qoyod](https://www.qoyod.com/templates/%d9%86%d9%85%d9%88%d8%b0%d8%ac-%d8%ad%d8%b3%d8%a7%d8%a8%d8%a7%d8%aa-%d9%85%d8%ad%d9%84-%d9%85%d9%88%d8%a8%d8%a7%d9%8a%d9%84%d8%a7%d8%aa/)).
- The 2021 rules in Syria had top-up go through approved secondary distributors (snippet, from the former era, [Enab Baladi](https://www.enabbaladi.net/485044/)).
- A completed transfer to a wrong number is usually not reversed by top-up providers (snippet, [Ding](https://support-checkout-western-union.ding.com/hc/en-us/articles/12840447217297-What-can-I-do-if-I-top-up-the-wrong-number)).

No reliable source was found for how a Syrian shop buys its balance, its commissions, the apps it uses, the suppliers of game cards, or what happens to MTN dealer accounts after Zain.

The whole proposed model (a balance wallet per channel, reconciled manually) is field knowledge that needs confirmation before it is built. No official API for agents was found, so entry is manual and fast.

## Features

| ID | Feature | Phase | Differentiator | Evidence | Note |
|---|---|---|---|---|---|
| F-TOP-001 | A balance wallet (محفظة رصيد) for each channel (an agent line (خط وكيل) for each operator, the bill-payment app, the game-card panel), with its own balance and currency | 1 | no | field | |
| F-TOP-002 | One fast entry screen: operator, number, amount; it remembers the customer's previous numbers and works offline | 1 | no | field | |
| F-TOP-003 | Every operation records: customer number, value delivered, price collected, balance wallet deduction, employee, time; profit = amount collected − cost of the units | 1 | no | field | |
| F-TOP-004 | Topping up the balance wallet = a purchase from the distributor (cost, bonus or discount, paid in cash or as debt on the distributor's account) | 1 | no | field | |
| F-TOP-005 | Reconciliation at shift close: the employee reads the actual balance from the line or app and enters it; the system compares it with the expected balance and records the difference with a reason (wrong number, unrecorded sale, operator fee, bonus) | 1 | yes | field | |
| F-TOP-006 | Re-entering or confirming the number above a certain amount, before the transfer is executed | 1 | no | inferred | |
| F-TOP-007 | Operators, codes, bundles and commissions are editable tables with an effective date | 1 | no | inferred | |
| F-TOP-008 | A "failed or disputed transfer" status (تحويل فاشل أو متنازع عليه) with the distributor's complaint reference | 2 | no | inferred | |
| F-TOP-009 | Paper top-up cards held as stock, by denomination for each operator | 2 | no | sourced | |
| F-TOP-010 | SIM card sales with a flexible identity form (name, national ID number or passport, optional photo) | 2 | no | inferred | |
| F-TOP-011 | Reports: units sold and profit per channel per day, balance wallet balances, debts to distributors (ديون الموزعين), shortfall per employee | 2 | no | field | |
| F-TOP-012 | Ready-made USSD templates to copy | 3 | no | inferred | |

## Domain details
None beyond the feature table.

## Constraints and open questions touched
- C-05: operators, USSD codes, bundles and commissions are shop-editable data with effective dates.
- C-08: the entry screen must work offline.
- Q-03: the whole model rests on undocumented practice for buying, selling and reconciling balance, bills and game cards, and on the fate of MTN dealer accounts.
