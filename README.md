# Color Collapse — Launch QA Case Study

![Color Collapse QA portfolio banner](assets/qa-portfolio-banner.svg)

[![Portfolio validation](https://github.com/jjjjavad/color-collapse-qa-portfolio/actions/workflows/portfolio-validation.yml/badge.svg)](https://github.com/jjjjavad/color-collapse-qa-portfolio/actions/workflows/portfolio-validation.yml)

An end-to-end QA audit of a live Roblox multiplayer experience, covering requirements reconstruction, risk-based testing, server-authoritative security review, deterministic automation, responsive-device checks, defect reporting, and release gating.

## 60-second summary

| | |
|---|---|
| **Role** | Independent QA engineer and test automation contributor |
| **Build under test** | Published place version `145` → development build `CC-QA-2026.08.13-dev.1` |
| **Verified output** | 32 automated checks passed in three clean sessions; 30 documented test cases; 25 traced requirements |
| **Defects** | Two P1 defects identified, documented, fixed, and retested |
| **Release decision** | Hold the development update until high-risk multiplayer, persistence, hardware, and commerce gates are executed |

The release hold is a risk decision, not a failed automation result. Tested deterministic paths are green; scenarios requiring 24 clients, physical devices, fault injection, or sandbox commerce remain explicitly `NOT RUN`.

## What I tested

- Round lifecycle, participant eligibility, Y-axis elimination boundaries, and revival rules.
- Earned-Coin shop catalog, disabled monetization paths, consumable caps, and hostile remote requests.
- Profile session states, reward persistence risks, and server-authoritative validation.
- Desktop, phone, tablet, and console-simulator layouts and controller entry behavior.
- Arena configuration, audio ceilings, tile restoration, and scene-health baselines.

Techniques used: specification reconstruction, equivalence and boundary testing, risk analysis, traceability, exploratory charters, abuse-case testing, device simulation, regression design, and Luau unit/integration automation.

## Measurable results

| Metric | Result | Evidence |
|---|---:|---|
| Automated checks | **32/32 passed** on three clean runs | [Automation report](test-artifacts/automation-report.md) · [raw output](evidence/automated-test-run-2026-08-13.txt) |
| Documented test cases | **30** | [Test cases](test-artifacts/test-cases.csv) |
| Requirements traced | **25** | [Traceability matrix](test-artifacts/traceability-matrix.csv) |
| P1 defects | **2 fixed** | [Defect index](defects/README.md) |
| Executed portfolio cases | **16 PASS, 0 FAIL** | [Final release summary](case-study/final-release-summary.md) |

## Featured defects

### P1 — Social color counts could be masked by non-tile surfaces

An unfiltered downward ray could hit a character, effect, or scenery before reaching the ArenaTile, corrupting social-rule color counts. The fix constrains the query to `Workspace.ColorCollapse.ArenaTiles`; the obstruction reproduction and retest passed.

[Read BUG-001](defects/BUG-001-social-count-ray-filter.md) · [Reproduction evidence](evidence/ray-filter-reproduction.json)

### P1 — Offline or locked profiles could receive rewards that could not persist

Profiles without a writable data session could still enter rounds and receive local rewards. The fix excludes those sessions from rounds and the shop. Unit retest passed; runtime outage and lock fault injection remain a release gate.

[Read BUG-002](defects/BUG-002-nonpersistent-round-rewards.md) · [Security review](test-artifacts/security-review.md)

## Evidence gallery

| Arena and lobby | Desktop shop |
|---|---|
| ![Connected Roblox Studio capture of the elevated lobby and Color Collapse arena](evidence/screenshots/arena-lobby-overlook.jpg) | ![Sanitized desktop runtime capture of the five-category Color Collapse shop](evidence/screenshots/shop-desktop-runtime-sanitized.jpg) |
| Connected Studio Edit capture documents the elevated overlook and 64-tile arena in build `CC-QA-2026.08.13-dev.1`. | Local Play capture verifies five visible launch categories, no Outfit or Buy Coins tab, and the responsive two-pane layout. |

| iPhone 17 Pro simulator | Xbox One simulator |
|---|---|
| ![Sanitized iPhone 17 Pro simulator capture of the five-category shop](evidence/screenshots/shop-iphone17-runtime-sanitized.jpg) | ![Sanitized Xbox One simulator capture after Button Y opened the shop](evidence/screenshots/shop-xbox-runtime-sanitized.jpg) |
| The 874×402 landscape simulation keeps all five categories and the close control inside the viewport. Physical touch, notch hardware, and thermals are not claimed. | Button Y opened the shop and established initial category focus. Full controller purchasing and television overscan remain `NOT RUN`. |

| Device measurements | Automated result |
|---|---|
| ![Responsive QA viewport measurements for phone, tablet, desktop, and console simulator](evidence/screenshots/device-matrix.svg) | ![Thirty-two automated checks passing](evidence/screenshots/automation-result.svg) |
| Recorded phone, tablet, desktop, and console-simulator measurements preserve the exact claim boundaries. | The committed raw log remains the source of truth for the 32/32 result across three clean sessions. |

Private test balances and win values were replaced in the running client with the visible `PRIVATE TEST DATA REDACTED` label before capture; no persistent data was changed. Exact measurements and limitations are preserved in the [device evidence](evidence/device-observations.md) and [session report](evidence/playtest-session-report.md).

## Artifact map

| Area | Start here | Includes |
|---|---|---|
| Case study | [Project narrative](case-study/overview.md) | Game specification, project audit, and release summary |
| Test design | [Test plan](test-artifacts/test-plan.md) | Cases, traceability, risk, exploratory, regression, device, performance, and security artifacts |
| Defects | [Defect index](defects/README.md) | Two completed P1 reports and one reusable report template |
| Evidence | [Evidence index](evidence/README.md) | Raw test output, sanitized JSON, device observations, session report, and visual evidence |
| Automation | [Validator](tools/validate_portfolio.py) | Link, CSV, JSON, traceability, evidence, defect, and metric checks |

## Release decision and limitations

Recommendation for the audited development update: **HOLD / NO-GO pending P1 release gates**.

The remaining risk is concentrated in 24-player timing, Second Chance failure paths, DataStore shutdown/reconnect behavior, physical Xbox and mobile hardware, long-session soak behavior, and exactly-once sandbox receipts. Robux Coin products remain disabled, containing the highest-commerce risk. See the [final release summary](case-study/final-release-summary.md) for the complete decision.

## Reproduce the automated suite

1. Open the intended place in Roblox Studio.
2. Confirm `ServerScriptService.UnitTestRunner.Disabled` is `true`.
3. Start a local Play session.
4. In the **Server** Command Bar run:

```lua
require(game.ServerStorage.UnitTest.RunUnitTest)(nil, 5)
```

5. Require `[SUMMARY] 32 run, 32 passed, 0 failed` in Output.
6. Stop Play and continue with the [human execution checklist](test-artifacts/human-execution-checklist.md).

## Evidence policy

`PASS` means the behavior was executed or a deterministic invariant was inspected. `NOT RUN` means the environment required additional clients, hardware, fault injection, or sandbox commerce. No unexecuted result is presented as a pass, and evidence is sanitized to exclude private creator, product, receipt, account, and balance data.
