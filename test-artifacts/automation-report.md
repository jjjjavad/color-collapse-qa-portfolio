# Automation Report

## Outcome

Development build `CC-QA-2026.08.13-dev.1` completed two clean Studio Play runs with:

```text
[SUMMARY] 32 run, 32 passed, 0 failed, 0.009s
```

The second clean run also returned `{run = 32, passed = 32, failed = 0}`. A portfolio verification run on 2026-08-14 returned the same result in 0.004 seconds. No failing expectation was weakened or removed.

## Test structure

No Jest-Lua, TestEZ, spec modules, or existing runner was found. The fallback harness follows the Roblox Studio unit-test layout:

```text
ServerStorage
└── UnitTest
    ├── RunUnitTest (ModuleScript)
    └── Cases
        ├── RoundRules_Test (11 tests)
        ├── ShopCatalog_Test (8 tests)
        ├── ChaosRules_Test (5 tests)
        └── LaunchWorld_Test (8 tests)

ServerScriptService
└── UnitTestRunner (Script, Disabled=true)
```

The harness is nonreplicated and does not auto-run in production.

## Coverage

### RoundRules_Test

- Highest restored tile surface calculation.
- Empty tile collection rejection.
- Six-stud kill-line calculation.
- Invalid zero depth rejection.
- Inclusive threshold elimination.
- Below-threshold elimination.
- Above-threshold survival.
- Persistent player round entry.
- Unloaded, nonpersistent, and shop-browsing exclusion.

### ShopCatalog_Test

- Outfits disabled.
- Exactly five launch categories.
- Unique category keys and item IDs.
- Visible items limited to launch categories.
- Second Chance price/cap/automatic/type contract.
- Robux Coin products disabled.
- Every equipped default resolves to the correct category.

### ChaosRules_Test

- Exactly 100 rules.
- Unique, nonempty IDs and prompts.
- Tier limited to 1–3.
- Positive warning time.

### LaunchWorld_Test

- 64 arena tiles and 16 of each color.
- HomeCFrame on every tile.
- Zero TileSymbolGui descendants.
- Noncollidable pylons/glows.
- Expected edit-time RemoteEvents.
- Development build identity.
- Collapse sting volume at or below 0.10.

## How to run

1. Open the development place in Roblox Studio.
2. Confirm `ServerScriptService.UnitTestRunner.Disabled = true` so the suite does not run twice.
3. Press Play.
4. Switch the Command Bar to the **Server** DataModel.
5. Run:

```lua
require(game.ServerStorage.UnitTest.RunUnitTest)(nil, 5)
```

6. Require zero `[FAIL]` and zero `[TIMEOUT]` lines plus the 32/32 summary.
7. Stop and restart Play before a second clean run because ModuleScript results are cached per session.

To run a subset:

```lua
require(game.ServerStorage.UnitTest.RunUnitTest)("RoundRules", 5)
```

## Live integration probes

Additional probes were executed from a Play client with server-authoritative responses:

- Shop rejected a non-table request as `invalid_request`.
- Shop rejected an unknown action, oversized item ID, and disabled outfit as `invalid_item`.
- Shop rejected a valid item paired with the wrong category as `wrong_category`.
- Coins and owned-item count were unchanged after all probes.
- Malformed, oversized, and ordinary Lobby dash requests moved the root by 0 studs; the player remained alive in Lobby.
- Xbox simulator Button Y opened the shop and selected the Trail category.

These probes are repeatable but intentionally are not folded into the 32 unit/invariant count.

## Known automation gaps

- PlayerData is stateful and tied to DataStoreService; no fake-store injection seam currently exists.
- GameController is a long-running Script; only extracted deterministic decisions are unit tested.
- Second Chance character loading, persistence, and shutdown require integration/fault tests.
- Multi-client network/physics tests need a Studio server or Limited published server.
- Console layout depends on real last-input state and needs hardware.
- Developer Product receipts require a sandbox purchase environment.

## Maintenance rule

Any change to the Y kill policy, eligibility, catalog categories, Second Chance contract, chaos rules, arena composition, collision, build ID, remotes, or collapse audio must update the relevant contract test before release.
