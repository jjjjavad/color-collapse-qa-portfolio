# Color Collapse — Reconstructed Game Specification

## Product summary

Color Collapse is a round-based survival game. Up to 24 participants move across an 8×8 arena of red, blue, green, and yellow tiles. A prompt announces which tiles are dangerous. Dangerous tiles fall, and a player is eliminated when their `HumanoidRootPart` reaches the vertical kill line. Later stages introduce 100 color, math/logic, arena, and social chaos rules. Players can dash into other active participants to push them.

Spectators remain in the elevated lobby and join the next eligible round. The current launch shop spends earned Coins only. Outfits and Robux Coin products are dormant.

## Round state machine

1. **Lobby** — 18-second intermission; eligible players may browse the shop.
2. **Participant** — player is one of at most 24 round contenders and can dash/push.
3. **Reviving** — an eligible first death is pending automatic Second Chance restoration.
4. **Spectator** — player is eliminated, joined late, kept the shop open, lacked persistent data, or was excluded by capacity.

Participants are selected only when their profile is loaded, owns the active session lock, can persist, is not browsing the shop, and has a healthy character with a root part.

## Round timing and win rules

- Intermission: 18 seconds.
- Standard warning: 4 seconds.
- Collapse duration: 2.25 seconds.
- Standard stages: 16.
- Overtime continues with higher-tier rules while multiple contenders remain.
- A multiplayer round may end after at least one stage when only one contender remains.
- A surviving stage awards 2 Coins.
- A winner receives 1 Win and 25 additional Coins.
- A player queued for revival receives no Coins for the failed stage.

## Elimination contract

- Arena surface Y is calculated from restored tile top faces.
- Kill depth is 6 studs below that surface.
- A root exactly on or below the kill line is eliminated.
- A root above the line survives the post-collapse check; color, horizontal position, grounding, support rays, and hover height are intentionally ignored.
- The lower `Void` touch plane remains a backup kill surface.
- This policy prioritizes avoiding false eliminations over teleport/hover exploit resistance.

## Arena

- 64 anchored arena tiles in an 8×8 grid.
- Four colors, 16 tiles each.
- Tiles carry `ColorName` and `HomeCFrame` attributes.
- Dangerous tiles become noncollidable and tween down 14 studs, then restore.
- Decorative pylons and glows are noncollidable.
- All `TileSymbolGui` instances are removed; identification is color-only in this build.
- Participants spawn on unique, maximally spaced tile centers.
- The complete lobby assembly is elevated 20 studs and all lobby teleports use `LobbySpawn.CFrame`.

## Rules

The `ChaosRules` module contains exactly 100 unique rule IDs and prompts across three tiers. Categories include Color Math/Logic, Arena Logic, and Social Logic. Social rules count the color directly below each active participant using an ArenaTiles-only raycast.

## Movement and pushing

- Dash inputs: keyboard Shift, gamepad B, or the touch Dash button.
- Dash cooldown: 2.5 seconds.
- One air dash is allowed before landing.
- Only `Participant` attackers can push `Participant` targets.
- Server validates direction, finite magnitude, cooldown, corridor, line of sight, and target state.
- Server push speed: 62.4 studs/second; velocity cap: 73.6.
- Lobby and spectator push attempts are rejected.
- Character reset is disabled while `Participant` or `Reviving`.

## Second Chance

- Catalog ID: `second_chance`.
- Category: Power Ups.
- Price: 750 earned Coins.
- Consumable; maximum held: 3; automatic use.
- Maximum one successful use per round.
- An eligible death queues revival after tile restoration.
- Pending revivals remain contenders to prevent premature winner declaration.
- The character must load and be placed successfully before the token is consumed.
- Failed respawn, lobby/post-round death, nonpersistent data, or disconnect does not consume a token.
- A second death in the same round eliminates normally.

## Shop and monetization

Visible categories:

1. Dash Trails
2. Push Effects
3. Victory Effects
4. Titles
5. Power Ups

Outfit definitions and artwork remain dormant behind `ShopCatalog.OutfitsEnabled = false`. Direct outfit purchase, equip, and preview requests are rejected. `MonetizationConfig.CoinProductsEnabled = false`, so no Buy Coins tab or Robux prompt is available. Server-authoritative purchase paths validate lobby state, data persistence, item ID/category, ownership, price, consumable capacity, and rate limits.

## Data

Profile schema 3 stores Wins, Coins, tutorial completion, permanent cosmetic ownership, equipped item IDs including dormant Outfit, Second Chance inventory, durable processed receipt IDs, and session-lock metadata. Session locks use a per-server ID, a heartbeat, and a stale-lock timeout. Locked or unavailable profiles are read-only/session-only and now spectate instead of earning unsavable rewards.

Receipt grants use `UpdateAsync` to persist Coins and receipt ID together before `PurchaseGranted`. The product feature flag remains off until sandbox exactly-once tests are complete.

## Client presentation

- Runtime-generated HUD, tutorial, dash controls, and shop.
- ScreenGuis use device-safe insets.
- Desktop/tablet/console prompt is aligned to the top of the safe region; compact mobile layout remains responsive.
- Prompt RichText colors complete color words rather than matching fragments such as `RED` inside `INGREDIENT`.
- Participant-only round prompts/music; spectators receive a stable join-next-round state and lobby music.
- Reduced configured audio: lobby 0.07, round A 0.065, round B 0.075, overtime 0.09, collapse 0.10, victory 0.35.

## Architecture map

- `Workspace.ColorCollapse` — arena, lobby geometry, decorations, Void, and lobby spawn.
- `ReplicatedStorage.ShopCatalog` — items, categories, defaults, dormant outfits.
- `ReplicatedStorage.MonetizationConfig` — disabled Coin product configuration.
- `ReplicatedStorage.BuildInfo` — non-secret development build identity.
- `ReplicatedStorage.ColorCollapseRemotes` — state, audio, tutorial, dash, shop, and chaos-count channels.
- `ServerScriptService.GameController` — round orchestration, prompts, collapse, rewards, revival.
- `ServerScriptService.RoundRules` — pure kill-line and round-entry decisions.
- `ServerScriptService.PlayerData` — schema, locking, persistence, transactions, receipts.
- `ServerScriptService.DashService` — dash/push validation and physics.
- `ServerScriptService.ShopService` — shop remotes and receipt handler.
- `ServerScriptService.CosmeticService` — cosmetic application and previews.
- `StarterPlayerScripts` — HUD, shop, dash, and audio controllers.
- `ServerStorage.UnitTest` — nonreplicated automated validation.
