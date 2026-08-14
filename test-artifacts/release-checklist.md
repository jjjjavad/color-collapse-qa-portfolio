# Release Checklist

## Current decision

**NO-GO for publishing development build `CC-QA-2026.08.13-dev.1`.** Automated and simulator evidence is green, but the P1 human/multiplayer/data gates are not complete.

## Build integrity

- [x] Existing local assets checkpointed before changes.
- [x] Development build ID recorded in Studio and portfolio.
- [x] Targeted fixes are narrowly scoped.
- [x] Two clean automated runs passed 32/32.
- [x] UnitTestRunner disabled by default.
- [ ] Studio place saved/versioned after final review.
- [ ] Export/Rojo rollback snapshot created for live Luau source.

## P0/P1 quality gate

- [x] No known open P0/P1 from executed automated/integration probes.
- [x] Verified social-count ray defect fixed and retested.
- [x] Verified nonpersistent reward eligibility defect fixed and unit-tested.
- [ ] Complete every P1 item in the [human execution checklist](human-execution-checklist.md).
- [ ] Zero open P0/P1 defects after the full run.
- [ ] Product owner explicitly accepts Y-only hover/teleport risk and color-only accessibility risk, or changes the product policy.

## Economy and data

- [x] Coin products disabled.
- [x] Outfits disabled.
- [x] Hostile shop probes caused no currency/ownership mutation.
- [ ] Second Chance cap/use/failure/shutdown matrix passes.
- [ ] Lock/outage/reconnect/reward durability matrix passes.
- [ ] Every Developer Product receipt passes exactly-once sandbox validation before any enablement.

## Multiplayer and devices

- [x] Phone/tablet simulator layouts pass measured bounds and touch-size scans.
- [x] Xbox simulator Button Y shop open and initial focus pass.
- [ ] 24-player repeated round/stress run passes.
- [ ] Physical low-end Android/notched iPhone/tablet/desktop/Xbox matrix passes.
- [ ] Real Xbox full navigation/purchase/equip/close passes.
- [ ] 30-minute soak passes.

## Configuration and publish

- [ ] Verify Console enabled and VR disabled in Creator Dashboard.
- [ ] Verify max players 24 and intended audience/access settings.
- [ ] Review all pending Studio changes; save to a new version.
- [ ] Run a Limited published-session smoke test against that exact version.
- [ ] Review Output, DataStore, and error signals from the smoke test.
- [ ] Obtain QA, engineering, and product-owner sign-off.
- [ ] Publish only the signed build; do not enable monetization flags in the same change.

## Rollback

- Record last known-good place version:
- Record new published place version:
- Rollback owner:
- Rollback trigger (P0/P1/data/receipt/server failure):
- Player communication plan:
- Post-rollback verification owner:
