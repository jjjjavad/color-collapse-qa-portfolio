# BUG-001 — Social color counts can be masked by non-tile surfaces

## Classification

- Status: Fixed; retest passed
- Severity: P1
- Build found: published place version 145
- Build fixed: `CC-QA-2026.08.13-dev.1`
- Environment: Roblox Studio Edit and Play code path
- Frequency: Deterministic when another queryable surface is first below the root

## Summary

Social chaos rules could omit or miscount a participant’s color when a character, scenery, or temporary effect intercepted the unfiltered downward ray.

## Reproduction

1. Inspect `GameController.colorCounts()` in the baseline.
2. Observe it calls `workspace:Raycast(..., raycastParams)` while no local `raycastParams` is declared after the prior survivor validator removal.
3. Place a temporary anchored blocker six studs above an arena tile.
4. Cast from 12 studs above the tile using no filter.
5. Cast again using an Include filter containing only `ArenaTiles`.

## Expected

The social count identifies the ArenaTile below the participant, regardless of queryable characters/scenery/effects above it.

## Actual

The unfiltered ray hit `Workspace.QA_TemporaryRayBlocker` and returned no ColorName. The filtered ray hit the intended green ArenaTile. The temporary blocker was destroyed at the end of the reproduction.

## Root cause

The old post-collapse survivor ray validator and its RaycastParams were removed for the Y-only policy. `colorCounts()` retained the old variable reference. An undeclared Luau global evaluates nil, and a nil third Raycast argument means no filter rather than an error.

## Fix

Added `tileRaycastParams` with `Enum.RaycastFilterType.Include`, `FilterDescendantsInstances = {tilesFolder}`, and `IgnoreWater = true`. Only social color counting uses it. Death verification remains Y-only.

## Retest

- Temporary blocker reproduction: filtered result was the green arena tile.
- Static source check: zero `raycastParams` references; expected `tileRaycastParams` references present.
- Automated arena/rule suite: 32/32 passed twice.

## Regression

Keep TC-009 and the 24-player social-rule charter. Add a first-surface obstruction to future social-count tests.
