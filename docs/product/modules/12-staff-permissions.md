# 12 — Staff and Permissions

- Module code: `EMP`
- Arabic name: الموظفون والصلاحيات
- Source: approved scope report, section 4.12 (`docs/research/product-scope-report.ar.md`)

## Purpose
This module defines who can do what in the shop and records what each person did. The report's premise is that an absent owner needs controls, not trust alone. It covers roles, permissions, PIN login and the audit log first, then owner approvals, alerts, commissions, simplified payroll and attendance.

## What the evidence says
Data from an American vendor attributes most internal losses to a minority of employees, through five routes: refunds, stock theft disguised by stock counts and transfers, discounts for acquaintances, inflated commissions, and attendance manipulation. The controls are all software controls: role limits with an owner override, exception reports per employee, blind stock counts, and a log that cannot be modified ([iQmetrix](https://www.iqmetrix.com/industry-intelligence/fraud-theft-in-wireless-retail-part-1)).

These figures come from American chains, not from Arab shops, where relatives often work and control is social. They should be read as a direction, not as ratios.

Commission design must settle one question: whether the cost of parts is deducted before the commission is calculated (snippet, [RepairDesk blog](https://blog.repairdesk.co/?p=8173)).

## Features

| ID | Feature | Phase | Differentiator | Evidence | Note |
|---|---|---|---|---|---|
| F-EMP-001 | Ready-made roles: owner, branch manager, seller, technician, accountant | 1 | no | inferred | |
| F-EMP-002 | Fine-grained permissions: seeing cost and profit, selling below the price, discounting above a limit, deleting or modifying an invoice, refunding, adjusting quantity, opening the cash box and recording an expense, seeing other employees' sales, seeing debts, changing the exchange rate, seeing passcodes (رمز القفل), exporting data | 1 | no | inferred | |
| F-EMP-003 | Personal login by PIN for each employee, and automatic logout | 1 | no | sourced | |
| F-EMP-004 | An append-only audit log (سجل العمليات) that cannot be modified: who, when, what, with the value before and after the change, for price overrides, discounts, deletions, refunds, stock adjustments, price changes (تغيير السعر), drawer openings and passcode reveals | 1 | yes | inferred | «تغيير السعر» may mean price or exchange rate; see Domain details |
| F-EMP-005 | Requesting the owner's approval by a code in the shop or remotely from the owner's phone; the request stays in a queue when the connection is down | 2 | no | inferred | |
| F-EMP-006 | Instant alerts to the owner: invoice deleted, sale below cost, cash box shortage, large expense, stock adjustment; and a "today's exceptions" summary (استثناءات اليوم) | 2 | yes | sourced | |
| F-EMP-007 | Exception reports for each employee: discounts, refunds, sales below the limit, cancellations, cash box differences, transfers to wrong numbers | 2 | no | sourced | |
| F-EMP-008 | Commissions with rules for each employee and each category: a percentage of sales or of profit, a fixed amount per device, and for the technician a percentage of labour or of the repair ticket profit; earned when payment is complete, and reversed on a return or when the device comes back under warranty | 2 | no | sourced | |
| F-EMP-009 | Simplified payroll: salary, advances from the cash box, deductions, commission, net pay, and an account statement for the employee | 2 | no | field | |
| F-EMP-010 | Attendance by clocking in and out from the employee's own account | 2 | no | inferred | |
| F-EMP-011 | Inviting an employee by link or QR | 3 | no | sourced | |

## Domain details
- Ambiguous term in F-EMP-004: the report lists «تغيير السعر» separately from price overrides («تجاوزات السعر»). It can mean a change of an item's price or of the exchange rate («سعر الصرف»). The report does not say which, but the permissions row (F-EMP-002) uses the full term «تغيير سعر الصرف» for the exchange rate, which makes "a change of an item's price" the more likely reading here.
- Commission question to settle (F-EMP-008): whether the cost of parts is deducted before the commission is calculated.

## Constraints and open questions touched
- C-02: changing the owner-set exchange rate is a separate permission.
- C-08: approval requests wait in a queue when the connection is down.
