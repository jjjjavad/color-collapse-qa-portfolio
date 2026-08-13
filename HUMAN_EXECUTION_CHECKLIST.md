# Human Execution Checklist

All items below are **NOT RUN** as of 2026-08-13 unless a signed result is attached. This file is the practical handoff for launch validation.

## P1 release gates

- [ ] **NOT RUN** — Second Chance purchase 0→3 and no-deduction fourth attempt.
- [ ] **NOT RUN** — First revival, no failed-stage Coins, second death elimination.
- [ ] **NOT RUN** — Failed respawn does not consume.
- [ ] **NOT RUN** — Disconnect during revival preserves correct inventory.
- [ ] **NOT RUN** — Shutdown during load/place/persist preserves correct inventory.
- [ ] **NOT RUN** — Simultaneous deaths do not cause premature winner.
- [ ] **NOT RUN** — Stage 16 and overtime revival behavior.
- [ ] **NOT RUN** — 0/1/2/8/24-player full lifecycle.
- [ ] **NOT RUN** — 24-player social counts, pushes, churn, and performance.
- [ ] **NOT RUN** — Locked/Offline DataStore fault injection and recovery.
- [ ] **NOT RUN** — Reward persistence through leave/shutdown/reconnect.
- [ ] **NOT RUN** — Real Xbox full shop navigation and couch readability.
- [ ] **NOT RUN** — Physical notched iPhone and low-end Android flows.
- [ ] **NOT RUN** — 30-minute performance/cleanup soak.
- [ ] **NOT RUN** — Full prompt/rule comprehension sweep.

## Configuration verification

- [ ] **NOT RUN** — Creator Dashboard shows Desktop, Mobile, Tablet, and Console enabled.
- [ ] **NOT RUN** — Creator Dashboard shows VR disabled.
- [ ] **NOT RUN** — Server cap is 24 in the published test configuration.
- [ ] **NOT RUN** — Experience remains Limited until sign-off.
- [ ] **NOT RUN** — Experience remains free-to-play/All Ages as intended.
- [ ] **NOT RUN** — Coin products remain disabled and no Buy Coins tab appears.
- [ ] **NOT RUN** — Outfit entries remain hidden/disabled.

## Commerce gate before any enablement

- [ ] **NOT RUN** — Sandbox purchase for every configured product.
- [ ] **NOT RUN** — Duplicate receipt grants exactly zero extra Coins.
- [ ] **NOT RUN** — Shutdown/reconnect during receipt processing is exactly once.
- [ ] **NOT RUN** — Receipt ID and Coins are durable before PurchaseGranted.
- [ ] **NOT RUN** — Product flag restored to disabled after test until approval.

## Execution sign-off

- Tester:
- Build ID:
- Place version:
- Date/time:
- Evidence folder:
- P0/P1 open:
- Decision:
