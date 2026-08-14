# Test Plan

## Objective

Determine whether development build `CC-QA-2026.08.13-dev.1` is safe to publish while protecting player progress, earned currency, purchases, round fairness, device usability, and server stability.

## Scope

In scope: lobby, tutorial, round selection, spawning, prompts, standard/chaos/social rules, tile collapse/restore, Y-axis elimination, Void fallback, dash/push, Second Chance, rewards, shop, cosmetics, profile persistence, receipt handling, remotes, UI/device behavior, audio, performance, and shutdown/reconnect behavior.

Out of scope for this release: dormant outfit activation, new maps, quests, daily rewards, localization, live promotion, and changes to Creator Dashboard access/monetization settings.

## Quality risks

Highest-risk paths are competitive elimination, paid-adjacent Second Chance consumption, DataStore/session locking, receipt idempotency, simultaneous deaths/revivals, 24-player physics/network behavior, and controller/mobile usability.

## Test levels

### Unit

Pure `RoundRules` contracts: arena surface calculation, kill-depth validation, inclusive kill boundary, and round eligibility. Configuration modules are checked for stable launch invariants.

### Integration

Studio Play server checks world geometry, remotes, rule catalog, shop catalog, build metadata, and audio ceiling. Client/server remote probes validate malformed and unauthorized requests without mutation.

### System

Complete local round lifecycle, lobby/participant/spectator transitions, prompts, collapse, rewards, revival, reconnect, and shutdown.

### End-to-end

Published Limited server sessions, persistent reconnect, exactly-once sandbox receipts, 24 players, console/mobile hardware, and server shutdown during Second Chance activation.

### Regression

Re-run the 32 automated tests plus the focused checklist after any edit to GameController, PlayerData, ShopService, DashService, ShopCatalog, ChaosRules, or UI controllers.

## Environments

- Roblox Studio Edit and local Play, default desktop viewport.
- Studio Device Simulator: iPhone 17 Pro, Samsung Galaxy A06, iPad Pro M5 13-inch, Xbox One.
- Required manual environments: low-end Android hardware, notched iPhone hardware, tablet, desktop, Xbox hardware, and a 24-client Studio/limited-server session.
- Required commerce environment: Roblox sandbox/test purchase context only; never spend live Robux for QA.

## Test data

- Fresh profile with 0 Coins/0 Second Chances.
- Profile with at least 3,000 earned Coins.
- Second Chance counts 0, 1, 2, and 3.
- Existing profile version 2 migration sample and version 3 sample.
- Read-only active-session-lock sample.
- Simulated DataStore unavailable sample.
- Two distinct receipt IDs plus a duplicate delivery of each.
- Player counts 0, 1, 2, 8, and 24.

Do not use a creator’s valuable production profile for destructive or purchase tests. Use dedicated test accounts and a Limited server.

## Entry criteria

- Place saved as a distinct development version.
- BuildInfo ID matches this package.
- Coin products and outfits remain disabled.
- UnitTestRunner remains disabled except during intentional runs.
- Tester accounts and rollback path are available.
- No unrelated Studio changes are pending.

## Exit criteria

- Zero open P0 or P1 defects.
- Automated suite passes twice from clean Play sessions.
- All P1 rows in [test-cases.csv](test-cases.csv) are PASS.
- 0/1/2/8/24-player lifecycle results are recorded.
- Second Chance first/second death, failed respawn, disconnect, and shutdown cases pass.
- DataStore lock/outage and reconnect cases pass without misleading balances.
- Exactly-once sandbox receipt tests pass for every configured product before enabling Coin products.
- Device matrix passes on hardware, including full Xbox navigation.
- 30-minute performance soak has no rising custom-script unparented-instance trend or material degradation.

## Defect severity

- **P0:** data loss/corruption, duplicated/charged purchase, security compromise, server-wide crash, or publish blocker affecting most sessions.
- **P1:** unfair elimination/revival, unsavable rewards, repeatable round failure, major device inaccessibility, or exploitable economy path.
- **P2:** important but recoverable UX/function defect with a workaround.
- **P3:** cosmetic/polish issue with negligible gameplay effect.

## Status semantics

- **PASS:** executed and matched expected result.
- **FAIL:** executed and did not match.
- **BLOCKED:** environment or prerequisite prevented execution.
- **NOT RUN:** intentionally not executed; no inference of success.

## Evidence requirements

Every manual run records build ID, place version, date/time, server/client mode, device, player count, account type, steps, expected and actual result, Output logs, and screenshot/video location. Redact usernames, creator IDs, product IDs, receipt IDs, balances, and private asset IDs before portfolio use.
