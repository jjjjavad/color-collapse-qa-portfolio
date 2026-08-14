# BUG-002 — Read-only/offline profiles can earn rewards that cannot persist

## Classification

- Status: Fixed; unit retest passed; runtime fault injection pending
- Severity: P1
- Build found: published place version 145
- Build fixed: `CC-QA-2026.08.13-dev.1`
- Environment: Conclusive server code path for Locked/Offline PlayerData sessions

## Summary

A profile marked loaded but unable to persist could enter a round, gain visible Coins/Wins locally, and then lose them because saving correctly refused the session.

## Reproduction

This defect was established through the following conclusive server code path; live DataStore fault injection was intentionally deferred.

1. `PlayerData.Load()` creates a profile and sets `DataLoaded=true` for three outcomes: Ready, Locked, and Offline.
2. In Locked/Offline outcomes, `canPersist=false`.
3. Baseline GameController selected players using only `PlayerData.IsLoaded()` and set CanUseShop from the same predicate.
4. `PlayerData.Increment()` mutates the local profile and leaderstats without requiring persistence.
5. `PlayerData.Save()` returns false when `canPersist` is not true.

## Expected

Players who cannot safely save must spectate and must not shop or earn a misleading transient balance.

## Actual

The baseline predicates admitted them to the round/reward path even though the save path rejected them.

## Root cause

GameController treated “a profile object exists” as equivalent to “this server owns a writable profile session.” PlayerData correctly distinguishes those states through `CanPersist()`.

## Fix

- Added `RoundRules.CanEnterRound(isLoaded, canPersist, isBrowsingShop)`.
- Ready selection now requires loaded and persistent data plus a closed shop.
- All lobby/spectator CanUseShop assignments now use `PlayerData.CanPersist()`.
- Data-unavailable sessions receive the stable spectator message.

## Retest

- Unit: loaded=true, canPersist=false returns false.
- Unit: loaded=true, canPersist=true, browsing=false returns true.
- Static GameController scan: zero `CanUseShop` assignments from `IsLoaded`; five from `CanPersist`.
- Full automated suite: 32/32 passed twice.
- Runtime forced Locked/Offline fault injection: NOT RUN and remains a release gate.

## Regression

Retain TC-003 and TC-023. A future PlayerData test seam should inject fake lock/outage states without touching production data.
