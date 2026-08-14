# Project Audit

## Source of truth and safety checkpoint

The local repository initially contained `assets/` and `tools/` only. It had no Rojo project, exported scripts, package manifest, or `AGENTS.md`. The connected Roblox Studio DataModel was therefore treated as gameplay source of truth. A repository checkpoint was created before gameplay changes:

- Commit: `37abd08`
- Message: `checkpoint: preserve existing Color Collapse assets`
- Branch: `master`

The audit did not publish the place or change Creator Dashboard settings.

## Baseline

- Published place version observed: 145.
- New development build identifier: `CC-QA-2026.08.13-dev.1`.
- Total edit-time DataModel instances observed: 2,394.
- Runtime client composition observed: 868 instances.
- Runtime server composition observed: 621 instances.

Creator identity, private product IDs, and private asset IDs are intentionally omitted.

## DataModel inventory

### Workspace

`Workspace.ColorCollapse` contains:

- `ArenaTiles`: 64 BaseParts and 64 PointLights.
- `Geometry`: raised lobby platform/top/glow/sign, four pylons, four pylon glows.
- `Decor`: neon orb scenery.
- `Void`: lower kill plane and `VoidController`.
- `LobbySpawn`: authoritative lobby teleport/spawn transform.

Verified: 64 tiles, 16 per color, zero `TileSymbolGui`, and zero collidable pylon/pylon-glow parts.

### ReplicatedStorage

- `ShopCatalog` ModuleScript.
- `MonetizationConfig` ModuleScript.
- `BuildInfo` ModuleScript added by this audit.
- `ColorCollapseRemotes` with edit-time `StateEvent`, `ChaosCountEvent`, `AudioEvent`, `TutorialEvent`, and `DashEvent`.
- Runtime `ShopFunction` and `ShopEvent` are created by `ShopService`.

### ServerScriptService

- `GameController` — round loop and collapse/revival flow.
- `ChaosRules` — 100-rule catalog.
- `PlayerData` — profile schema 3 and persistence.
- `DashService` — dash/push authority.
- `CosmeticService` — effects and dormant outfits.
- `ShopService` — shop authority and receipts.
- `RoundRules` — added deterministic decisions.
- `UnitTestRunner` — added, disabled by default.

### ServerStorage

Previously empty. It now contains the isolated `UnitTest` harness and four case modules. Nothing under this folder replicates to clients.

### StarterPlayerScripts

- `ColorCollapseUI`
- `AudioController`
- `DashController`
- `ShopController`

StarterGui is empty because UI is generated at runtime.

### Sound and lighting

`SoundService.ColorCollapseAudio` contains six sounds. Lighting contains Atmosphere, Bloom, and ColorCorrection effects. Streaming is enabled.

## Verified defect findings and fixes

### BUG-001 — Social color counts could hit non-tile surfaces

`GameController.colorCounts()` passed an undefined `raycastParams` global after the old survivor-ray validator had been removed. Roblox treated the nil third argument as an unfiltered ray. A temporary blocker placed six studs above a real tile reproduced the failure: the unfiltered ray hit the blocker and returned no `ColorName`; an ArenaTiles Include filter hit the intended green tile.

Fix: added dedicated `tileRaycastParams` restricted to `ArenaTiles`. This does not change Y-only death verification.

### BUG-002 — Read-only/offline profiles could earn unsavable rewards

Round readiness and `CanUseShop` used `PlayerData.IsLoaded()`. `Load()` intentionally creates a loaded read-only profile when the session lock is held elsewhere and a loaded session-only default when DataStore access fails. `Increment()` updates those local profiles, but `Save()` correctly refuses them. The result was a demonstrable code path where Coins/Wins appeared during the session but could never persist.

Fix: round readiness now requires both `IsLoaded()` and `CanPersist()`, and shop availability uses `CanPersist()`. Nonpersistent sessions receive the stable data-unavailable spectator state.

## Functional audit results

- Round states, participant-only audience, unique/maximally spaced spawn logic, 24-player cap, Y-only elimination, pending revival contender logic, failed-stage reward exclusion, and winner flow are present.
- Second Chance purchase/consume operations are server-authoritative and persist before success.
- Shop exposes five categories; outfits are disabled and hidden; Robux products are disabled.
- Client prompt word-coloring uses word frontiers, preventing the prior `INGREDIENT` fragment coloring.
- Dash validation includes finite/magnitude checks, cooldown, participant state, corridor, line of sight, and a server velocity cap.
- Shop validation includes request shape, ID length, category, lobby state, data persistence, ownership/capacity, and rate limits.
- Session-lock heartbeats, save retries, bounded shutdown, and atomic receipt grants are implemented.
- No analytics or gameplay telemetry integration was found.

## Runtime validation performed

- Automated suite: 32/32 passed twice.
- Malformed shop request, unknown action, oversized ID, wrong category, and dormant outfit request were rejected; Coins and ownership count remained unchanged.
- Malformed/oversized/lobby DashEvent attempts caused no movement and no death.
- iPhone 17 Pro, Galaxy A06, and iPad Pro M5 simulator screenshots showed the lobby and shop without panel overflow or sub-44px buttons.
- Xbox simulator accepted Button Y, opened the shop, and set controller selection to the first category.
- One-player local round smoke reached live prompts/collapse without new console errors.
- Scene health was measured on client and server; details are in the [performance test plan](../test-artifacts/performance-test-plan.md).

## Audit limitations

- No 24-client Studio server was run.
- No real mobile or console hardware was used.
- No sandbox Developer Product purchase was performed.
- No DataStore outage, competing session lock, shutdown-mid-consume, or failed character load was forcibly injected.
- No Second Chance token was purchased or consumed because doing so would mutate the tester’s persistent profile.
- Studio’s ScriptMemory scene query was unavailable because the required Studio flag was not enabled.
- Live Studio scripts are not mirrored into this repository, so the Git commit cannot capture the Luau changes. The place must be saved to preserve them and should be exported/Rojo-managed later.

## Publish assessment

No tested P0/P1 defect remains in the changed code paths. Nevertheless, the development update is **NO-GO** until the outstanding P1 human/multiplayer/data tests are executed. The current safety flags—disabled Robux Coin products and disabled outfits—must remain unchanged meanwhile.
