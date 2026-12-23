# 16 — Offline Operation and Sync

- Module code: `OFF`
- Arabic name: العمل دون إنترنت والمزامنة
- Source: approved scope report, section 4.16 (`docs/research/product-scope-report.ar.md`)

## Purpose

This module keeps every daily shop operation working without a connection and keeps the shop's devices consistent once a connection is available. It exists because power and internet in Syria are unreliable, so offline work is a condition and not an option. The report also identifies reliable, continuous sync as a direct opportunity to differ from the nearest competitor, whose on-demand sync produces conflicts.

## What the evidence says

- Syrian vendors make "without internet" their headline ([Wazn](https://waznsy.com/), [Siro](https://sirobusiness.com/)).
- A hosting guide specific to Syria advises that response size matters more than server region, and recommends testing on actual Syriatel and MTN connections ([Innoveev](https://www.innoveev.com/guides/hosting-app-syria)).
- Warshati Plus works offline, but with on-demand sync that generates conflicts its own support acknowledges. Reliable and continuous sync is therefore a direct differentiation opportunity.
- No data exists on the hardware actually used in Syrian shops, so support for weak devices is a cautious assumption, not a documented fact.
- The dated facts on electricity supply, internet speed and mobile connections, and the design decision drawn from them, are recorded under C-08 in `docs/product/constraints.md`. Some of the electricity figures there are snippet only.

## Features

| ID | Feature | Phase | Differentiator | Evidence | Note |
|---|---|---|---|---|---|
| F-OFF-001 | Local database on every device; all sales, stock, repair and debt operations work without any connection | 1 | no | sourced | |
| F-OFF-002 | Continuous background sync when a connection is available, in small, compressed, resumable batches, with a "last sync" (آخر مزامنة) indicator that is always visible | 1 | yes | inferred | |
| F-OFF-003 | Atomic transactions and autosave of the invoice and repair ticket in progress, and fast start-up after a power cut | 1 | no | inferred | |
| F-OFF-004 | Full Android client (not a companion app), and a Windows client for the cashier's computer | 1 | no | inferred | |
| F-OFF-005 | Inexpensive hardware: the phone camera serves as the barcode reader; a thermal printer and a USB reader are optional | 1 | no | inferred | |
| F-OFF-006 | Local-network mode: one device in the shop acts as a hub over Wi-Fi without internet | 2 | no | inferred | |
| F-OFF-007 | Clear conflict rules for a shop with several devices, and a visible resolution queue | 2 | no | inferred | |
| F-OFF-008 | Remote view for the owner on their phone, with the age of the data stated | 2 | no | inferred | |

## Domain details

None beyond the feature table.

## Constraints and open questions touched

- C-08: this module is the direct implementation of offline-first work, atomic saves and resumable sync.
- C-09: sync and remote view must not make the system depend on any foreign service.
- Q-06: the competitor's real sync behaviour has not been tested, only read from its published pages.
- Q-10: common shop hardware is unknown and sets the performance limits.
