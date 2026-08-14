# Color Collapse — Launch QA Case Study

## Context

Color Collapse is a Roblox round-survival experience approaching a public launch. Its core loop combines an 8×8 color arena, fast prompts, tile collapses, dashing/pushing, 100 chaos rules, persistent earned currency, cosmetics, and a competitive Second Chance consumable. The project had evolved through several launch plans: 24-player support, a five-category earned-Coin shop, postponed outfits, disabled Robux Coin products, device work, prompt fixes, reduced audio, and a Y-only elimination policy chosen to stop false tile deaths.

The QA assignment was intentionally broader than a code review: reconstruct the real game specification, identify the actual source of truth, make only low-risk fixes, add maintainable automated validation, measure runtime health, create manual/multiplayer/commerce test instructions, and give an honest release verdict.

## Constraints

- The local Git repository contained original outfit art and a generation tool, but no exported Roblox scripts or Rojo project.
- The connected Roblox Studio DataModel was the only complete gameplay source.
- Publishing, live purchases, monetization changes, and Creator Dashboard changes were out of scope.
- Production-like DataStore and receipt tests could affect real player state, so they could not be improvised on the creator’s profile.
- One local Play client could not prove 24-player races or full console hardware behavior.

These constraints shaped the evidence model: executed checks are PASS, environment limitations are BLOCKED, and human/multiplayer/commerce work is NOT RUN.

## Approach

### 1. Preserve and map

The existing local assets were checkpointed in Git before gameplay work. Studio was mapped service by service: Workspace arena/lobby, replicated catalogs/remotes, server controllers/data services, runtime-generated client UI, audio, lighting, and the empty ServerStorage/TestService baseline. Published place version 145 became the baseline; `CC-QA-2026.08.13-dev.1` became the non-secret development identifier.

### 2. Reconstruct the game

The audit read the complete server economy/persistence flow, GameController round/revival/reward flow, all 100 chaos rules, dash/push validation, shop authority, cosmetic behavior, HUD, shop UI, device layout, prompt RichText, and audio controller. That produced the [reconstructed game specification](game-spec.md) instead of relying on an aspirational design document.

### 3. Find failure paths, not style issues

Two launch-relevant defects were confirmed:

1. Social rules still referenced the deleted survivor validator’s ray parameter. Because nil is a valid unfiltered Raycast argument, characters/scenery could mask the arena tile. A temporary blocker reproduced the exact failure.
2. GameController equated `IsLoaded` with writable data. PlayerData deliberately returns loaded read-only/session-only profiles for Locked/Offline states, so those players could earn visible rewards that Save would refuse.

Both were fixed at the smallest safe boundary. A dedicated ArenaTiles ray filter repaired social counting without changing death policy. A pure `CanEnterRound` decision and `CanPersist` shop gating prevented unsavable reward sessions.

### 4. Extract testable decisions

The existing project had no test framework. A nonreplicated Studio harness was added under ServerStorage. Pure kill-line and eligibility logic was extracted into `RoundRules`, allowing contract tests for exact boundaries and unsafe configuration. Catalog, chaos-rule, world, collision, remote-inventory, build, and audio invariants were also covered.

The suite ran twice from clean audit sessions: **32 passed, 0 failed** both times. A third clean portfolio-verification run on 2026-08-14 returned the same 32/32 result.

### 5. Add integration and device evidence

Hostile ShopFunction payloads were rejected without Coin/ownership changes. Malformed and Lobby dash attempts caused zero displacement. Studio Device Simulator runs covered an iPhone 17 Pro, Galaxy A06, iPad Pro M5, and Xbox One. Measured phone/tablet shop panels stayed inside runtime viewports and no visible shop button was under 44×44. Xbox Button Y opened the shop and established focus, but Studio did not reliably enter the real gamepad layout branch; full Xbox flow remains a hardware test.

SceneAnalysisService provided a short one-player baseline: 868 client instances, 13,586 triangles, 18 draw calls, 621 server instances, plus audio/animation/unparented counts. Script memory was blocked by a missing Studio flag, and capacity/soak performance was not inferred from the lightweight single-player scene.

## Results

### Improvements delivered

- Social chaos counts are now immune to first-surface character/scenery masking.
- Offline/Locked sessions no longer join rounds, earn unsavable rewards, or appear shop-ready.
- Kill-line and eligibility decisions have a reusable pure module and regression tests.
- The build is identifiable and the automated suite is repeatable by another tester.
- The project now has a complete QA portfolio: spec, audit, risk register, test plan, 30 executable cases, traceability, device matrix, security review, performance plan, exploratory charters, playtest kit, release gates, evidence, and verified defect reports.

### Honest limitations

- No 24-player session was executed.
- No Second Chance token was purchased/consumed in QA.
- No lock/outage/shutdown fault injection was executed.
- No sandbox receipt was purchased; Coin products correctly remain disabled.
- No physical mobile or Xbox hardware was used.
- The live Luau source is not represented in Git, so Studio place history is still the gameplay rollback mechanism.

## Release decision

The development update is **NO-GO** pending the P1 human and multiplayer gates. This is a confidence decision, not a claim that the automated build is currently broken. The tested code paths are green and no executed P0/P1 defect remains; the remaining risk is concentrated in high-impact scenarios that one local client cannot prove.

The safest next move is to save the Studio changes as a distinct place version, keep outfits and Robux Coin products disabled, run the provided Second Chance/data/device/24-player/soak checklists on test accounts, and publish only after zero P0/P1 issues remain.

## What this demonstrates

This case study demonstrates source-of-truth discovery, risk-based Roblox QA, server-authority review, DataStore/session-lock reasoning, receipt safety analysis, reproducible defect isolation, targeted refactoring for testability, Luau automation, runtime remote abuse checks, device-simulator measurement, performance baseline collection, traceability, and clear separation between evidence and assumptions.

It deliberately does not claim full launch certification. The value of the work is that the remaining uncertainty is now explicit, executable, prioritized, and contained behind safe feature flags.
