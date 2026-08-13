# Color Collapse QA Portfolio

This package documents a launch-focused audit of the existing Roblox experience **Color Collapse**. The live Roblox Studio DataModel was the gameplay source of truth because this repository contained art assets and an asset-generation tool, but no Rojo project or exported Luau source tree.

## Build under test

- Baseline published place version: `145`
- Development build: `CC-QA-2026.08.13-dev.1`
- Profile schema: `3`
- Audit date: 2026-08-13
- Studio mode used: Edit and local Play
- Automated result: **32 passed, 0 failed** on two runs
- Current release verdict: **NO-GO for publishing this development update** until the P1 human and multiplayer gates in [RELEASE_CHECKLIST.md](RELEASE_CHECKLIST.md) are completed.

The verdict is not caused by a known P0 in the tested code. It reflects missing evidence for 24-player behavior, full Second Chance failure paths, shutdown/reconnect persistence, real Xbox navigation, and receipt exactly-once behavior. Robux Coin products remain disabled, which contains the receipt risk.

## What changed

- Fixed social-rule color counting so its downward ray can only hit `Workspace.ColorCollapse.ArenaTiles`.
- Prevented `Offline` or session-`Locked` profiles from entering rounds or seeing the shop as available. This prevents rewards that cannot persist.
- Extracted deterministic kill-line and round-eligibility decisions into `ServerScriptService.RoundRules`.
- Added public, non-secret build metadata in `ReplicatedStorage.BuildInfo`.
- Added an isolated test harness under `ServerStorage.UnitTest` and a disabled manual runner at `ServerScriptService.UnitTestRunner`.
- Preserved the selected Y-only elimination policy, five-category earned-Coin shop, disabled outfits, disabled Robux Coin products, removed tile symbols, reduced audio, and 24-player cap.

No experience was published, no live product was purchased, no Creator Dashboard setting was changed, and no currency or inventory was intentionally modified during this audit.

## Package map

- [GAME_SPEC.md](GAME_SPEC.md) — reconstructed gameplay and architecture specification.
- [PROJECT_AUDIT.md](PROJECT_AUDIT.md) — source-of-truth inventory and findings.
- [TEST_PLAN.md](TEST_PLAN.md) and [TEST_CASES.csv](TEST_CASES.csv) — strategy and executable cases.
- [TRACEABILITY_MATRIX.csv](TRACEABILITY_MATRIX.csv) — requirement-to-test mapping.
- [AUTOMATION_REPORT.md](AUTOMATION_REPORT.md) — test implementation, commands, and actual output.
- [SECURITY_REVIEW.md](SECURITY_REVIEW.md) — remote, persistence, and abuse review.
- [PERFORMANCE_TEST_PLAN.md](PERFORMANCE_TEST_PLAN.md) — measured scene health and remaining load tests.
- [DEVICE_MATRIX.md](DEVICE_MATRIX.md) — simulator evidence and physical-device gaps.
- [EXPLORATORY_CHARTERS.md](EXPLORATORY_CHARTERS.md) — focused human exploration missions.
- [PLAYTEST_GUIDE.md](PLAYTEST_GUIDE.md) and [PLAYTEST_RESULTS_TEMPLATE.md](PLAYTEST_RESULTS_TEMPLATE.md) — manual execution kit.
- [REGRESSION_CHECKLIST.md](REGRESSION_CHECKLIST.md), [HUMAN_EXECUTION_CHECKLIST.md](HUMAN_EXECUTION_CHECKLIST.md), and [RELEASE_CHECKLIST.md](RELEASE_CHECKLIST.md) — release gates.
- [RISK_REGISTER.md](RISK_REGISTER.md) — open and contained risk.
- [bugs/README.md](bugs/README.md) — verified defects only.
- [evidence/README.md](evidence/README.md) — evidence index and limitations.
- [PORTFOLIO_CASE_STUDY.md](PORTFOLIO_CASE_STUDY.md) — honest case-study narrative.

## Fast verification

1. Open the intended place in Roblox Studio.
2. Confirm `ServerScriptService.UnitTestRunner.Disabled` is `true`.
3. Press **Play**.
4. In the **Server** Command Bar run:

```lua
require(game.ServerStorage.UnitTest.RunUnitTest)(nil, 5)
```

5. Require `[SUMMARY] 32 run, 32 passed, 0 failed` in Output.
6. Stop Play. Continue with [HUMAN_EXECUTION_CHECKLIST.md](HUMAN_EXECUTION_CHECKLIST.md).

## Evidence policy

`PASS` means the behavior was actually executed or inspected against a deterministic invariant. `NOT RUN` means it needs a human, multiple clients, hardware, DataStore fault injection, or a sandbox purchase. No `NOT RUN` item should be interpreted as passed.
