# 03 — Accessories

- Module code: `ACC`
- Arabic name: الإكسسوارات
- Source: approved scope report, section 4.3 (`docs/research/product-scope-report.ar.md`)

## Purpose
This module covers the stock, pricing, labeling and sale of accessories such as cases and screen protectors. Accessories carry the highest margin in the shop, so they deserve proper stock care, but their variety by phone model and color is the hardest to manage. The proposed principle is not to force the owner to create an item for every model and color.

## What the evidence says
The margin on accessories is between 35 and 55% in the same illustrative Saudi figures ([Qoyod](https://www.qoyod.com/templates/%d9%86%d9%85%d9%88%d8%b0%d8%ac-%d8%ad%d8%b3%d8%a7%d8%a8%d8%a7%d8%aa-%d9%85%d8%ad%d9%84-%d9%85%d9%88%d8%a8%d8%a7%d9%8a%d9%84%d8%a7%d8%aa/)), so they deserve stock care.

No source was found that describes how small Arab shops handle the variety of cases and screen protectors by model. Most of this section is therefore undocumented field knowledge.

The proposed principle: do not force the owner to create an item for every model and color.

## Features

| ID | Feature | Phase | Differentiator | Evidence | Note |
|---|---|---|---|---|---|
| F-ACC-001 | A generic item (such as "silicone case" (كفر سيليكون)) with optional attributes: compatible model, color, quality tier; and quick sale by item with the model typed in | 1 | no | field | |
| F-ACC-002 | Pricing by tier or category (الفئة) rather than by variant, and bulk receiving ("50 assorted cases at a cost of X", «50 كفرًا متنوعًا بكلفة كذا») | 1 | no | field | |
| F-ACC-003 | Three price tiers per item: retail (مفرق), wholesale (جملة), trader price (سعر تاجر), selected according to the customer type | 1 | no | field | |
| F-ACC-004 | Generate an internal barcode and print labels on a thermal label printer, with a "price code" (رمز سعر) option that hides the cost from the customer | 1 | no | field | |
| F-ACC-005 | Minimum quantity, low-stock alert, and a "to buy" (للشراء) list | 1 | no | sourced | |
| F-ACC-006 | Offers and bundles (a case and a screen protector with the device) | 2 | no | sourced | |
| F-ACC-007 | Stock count (جرد) by box or shelf instead of by variant | 2 | no | field | |
| F-ACC-008 | Quantities per variant for those who want them, and shelf locations | 3 | no | sourced | |

## Domain details
None beyond the feature table.

## Constraints and open questions touched
- C-02: item cost and base price are kept in USD, which applies to tier pricing and bulk receiving (F-ACC-002, F-ACC-003).
- C-03: prices on labels the customer sees are in SYP (F-ACC-004).
- Q-10: common shop hardware affects thermal label printing (F-ACC-004).
