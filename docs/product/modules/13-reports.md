# 13 — Reports

- Module code: `RPT`
- Arabic name: التقارير
- Source: approved scope report, section 4.13 (`docs/research/product-scope-report.ar.md`)

## Purpose

This module gives the owner the shop's figures: daily profit per business line, device and repair profitability, debts, cash box balances and stock. Its central aim, in the report's words, is the figure "how much did I earn today" in a stable currency. It therefore reports money in USD or in SYP at the historical rate of each transaction, and keeps revenue lines separate instead of merging them into one sales figure.

## What the evidence says

- The documented minimum set is: daily profit, an income statement by product line, stock turnover, and receivables aging ([Qoyod](https://www.qoyod.com/templates/%d9%86%d9%85%d9%88%d8%b0%d8%ac-%d8%ad%d8%b3%d8%a7%d8%a8%d8%a7%d8%aa-%d9%85%d8%ad%d9%84-%d9%85%d9%88%d8%a8%d8%a7%d9%8a%d9%84%d8%a7%d8%aa/)).
- The documented weekly repair indicators are: overdue rate, cycle time, backlog size, and the most frequent reasons for waiting ([Orderry](https://orderry.com/blog/keep-track-work-orders/)).
- Per-employee control reports are also documented ([iQmetrix](https://www.iqmetrix.com/industry-intelligence/fraud-theft-in-wireless-retail-part-1)).
- Merging all revenue into a single "sales" account is cited as a common mistake.
- No survey was found that shows which reports owners in the region actually look at.

## Features

| ID | Feature | Phase | Differentiator | Evidence | Note |
|---|---|---|---|---|---|
| F-RPT-001 | Today dashboard: sales and gross profit for each line (new devices, used devices, accessories, repair, software services, top-up and services); cash box balances per currency; expenses and withdrawals; debts collected and new debts; repair tickets received, delivered and overdue | 1 | no | inferred | |
| F-RPT-002 | Device reports: profit of each device by IMEI and its days in stock; stock value at cost for each category in USD; low-stock list (قائمة النواقص) | 1 | no | inferred | |
| F-RPT-003 | Repair reports: revenue, parts, external cost and profit for each repair ticket and for each technician; "waiting for part" (بانتظار قطعة) list; devices at external workshops | 1 | no | inferred | |
| F-RPT-004 | Money reports: customer debt aging and largest debtors; supplier balances; expense breakdown; net profit for the period | 1 | no | sourced | |
| F-RPT-005 | Every financial report available in USD or in SYP at the transaction's historical rate, not at today's rate | 1 | yes | inferred | |
| F-RPT-006 | CSV and PDF export, and printing | 1 | no | sourced | |
| F-RPT-007 | Best sellers by quantity and by profit; stagnant stock; used-device purchases with their sellers; trade-ins and what became of each one | 2 | no | sourced | |
| F-RPT-008 | Average repair time; return rate (نسبة الرجوع) for each technician and for each parts supplier; unclaimed devices by age; most frequent faults | 2 | no | sourced | |
| F-RPT-009 | Stock count differences by reason; balance wallet shortages; installments due and overdue; consignment amounts owed (ذمم الأمانة); exchange-rate difference | 2 | no | inferred | |
| F-RPT-010 | Custom report builder, and periodic report snapshots that are sent | 3 | no | sourced | |

## Domain details

None beyond the feature table.

## Constraints and open questions touched

- C-01: SYP report amounts are in the new pound with two decimals.
- C-02: financial reports rely on USD cost and on the rate frozen per invoice line.
- C-03: USD figures are an internal owner layer, not customer-facing.
- Q-02: whether the circular tolerates internal USD books, and which rate applies, is unknown.
- Q-03: top-up profit and balance wallet shortage figures rest on an unconfirmed top-up model.
- Q-05: which figures owners actually want first is unconfirmed.
- Q-07: the relevance of installment reports depends on how common in-shop installment sales are.
