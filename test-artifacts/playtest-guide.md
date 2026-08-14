# Human Playtest Guide

Use dedicated test accounts and a Limited/private test environment. Never use live Robux. Record every result using the structure in the [executed session report](../evidence/playtest-session-report.md) and keep unresolved P0/P1 defects out of a publish build.

## 1. Prepare

1. Save the place as a new version; record place version and `BuildInfo.Id`.
2. Confirm Outfits and Coin products are disabled.
3. Confirm `UnitTestRunner.Disabled = true`.
4. Open Output and Developer Console logs.
5. Prepare test accounts with Second Chance counts 0/1/2/3 and sufficient earned Coins.
6. Prepare player-count sessions: 0, 1, 2, 8, and 24.
7. Assign one observer to record timestamps, rewards, states, and evidence.

## 2. Automated gate

Run the 32-test suite twice from clean Play sessions. Stop immediately if either run has a failure, timeout, or new script error.

## 3. Basic lifecycle

1. Join with a Ready persistent profile.
2. Complete or explicitly skip the tutorial; reconnect and verify it stays dismissed.
3. Observe 18-second intermission and top-safe prompt.
4. Keep shop closed and enter the round.
5. Confirm unique tile-center spawn and no ForceField.
6. Complete standard, math/ingredient, arena, and social collapses.
7. Verify 2 Coins only for passed stages and correct winner reward.
8. Confirm return to elevated `LobbySpawn` and arena visibility.

Record each RoundState transition and any unexpected prompt/music sent to spectators.

## 4. Kill-line and collapse fairness

For every tile color, test center, four edges, and four corners. Repeat standing, jumping, dashing, pushed, and overlapping another character.

- Root above kill line: must survive the server check.
- Root exactly at/below kill line: must die.
- Unsafe tile must fall far enough before reward evaluation.
- Seam/void/scenery cases above the line survive under the selected policy; document this explicitly.
- Void touch must still kill as backup.

Use a Studio debug display or server log to record actual root Y and computed kill Y. Do not estimate visually.

## 5. Social rule verification

1. Place known player counts on each color.
2. Put another character/effect directly above a counted player.
3. Trigger every social rule mode.
4. Compare displayed count, expected resolution, collapsed colors, and player outcomes.
5. Repeat with simultaneous movement at countdown zero.

The tile-only ray must ignore characters and scenery.

## 6. Dash and push

1. Verify ground and single air dash; confirm cooldown.
2. Try backward/sideways, huge, rapid, and malformed requests from a controlled test client.
3. Push active Participant→Participant with clear line of sight.
4. Try Lobby/Spectator→Participant and Participant→Spectator.
5. Test walls/obstructions, edge crowding, latency, and simultaneous pushes.
6. Confirm reset is disabled in Participant/Reviving and restored outside the round.

## 7. Second Chance

Use disposable/purpose-built profiles.

### Purchase and cap

1. Record Coins and count at zero.
2. Buy three times; expect exactly 750 Coins deducted each time.
3. Attempt a fourth purchase; expect rejection and no deduction.
4. Reconnect and confirm exact count/balance.

### Use

1. Die during an active collapse with one token.
2. Confirm `Reviving`, pending-contender behavior, and no failed-stage Coins.
3. After restore, confirm successful character load/place, no ForceField, prominent effect, then one-token deduction.
4. Die again; expect normal elimination without another token.

### Failure matrix

Repeat with solo, simultaneous deaths, stage 16, overtime, Void, push, disconnect, failed `LoadCharacterAsync`, lobby/post-round death, reset attempt, and shutdown during load/place/persist. A token must not be lost unless successful placement and persistence complete.

## 8. Shop and persistence

1. Confirm five tabs and no Outfit/Buy Coins.
2. Purchase/equip one item from Trail, Push Effect, Victory Effect, and Title.
3. Preview push/victory items repeatedly; verify visible result and rate limit.
4. Reach Second Chance cap and verify `OWNED ×3`.
5. Send direct Outfit purchase/equip/preview; expect `invalid_item` and no delta.
6. Leave/reconnect twice; confirm Coins, ownership, equipment, and counts.
7. Open shop before intermission ends; verify the player spectates. Close it and join the following round.

## 9. Data adversity

Use a test harness or controlled two-server setup.

1. Hold a fresh lock in server A; join server B.
2. Verify DataStatus Locked, shop unavailable, and spectator state.
3. Simulate UpdateAsync outage and repeat for Offline.
4. Restore service/release lock; reconnect and confirm Ready with original stored data.
5. Test stale-lock timeout, heartbeat, leave, and shutdown release.
6. Earn stage/win rewards, then leave/shutdown at save boundaries; reconnect and verify no loss/duplication.

## 10. Receipt sandbox

Only in an isolated test build and supported sandbox environment:

1. Keep production/live products disabled.
2. Enable the flag only for the isolated test.
3. Purchase each configured product with a sandbox/test account.
4. Redeliver each receipt and interrupt/reconnect around persistence.
5. Confirm one Coin grant per receipt and durable processed receipt ID.
6. Restore the disabled flag until the evidence is reviewed and approved.

## 11. Device matrix

Execute on physical low-end Android, notched iPhone, tablet, desktop, and Xbox. Verify HUD, prompt, tutorial, movement, dash/jump spacing, shop, five tabs, scrolling, purchase/equip, controller focus, safe insets, TV overscan, couch readability, audio comfort, and reconnect.

## 12. Capacity and soak

Run 24 clients through several full rounds, including social rules, crowded pushing, simultaneous deaths, revival, disconnect, and player churn. Then run a 30-minute soak and compare baseline/15/30-minute performance and retained instances.

## Stop conditions

Stop the release test immediately for data loss/corruption, duplicate grant/charge, unauthorized economy mutation, false winner/revival/token consumption, server-wide round failure, or repeatable unfair elimination.
