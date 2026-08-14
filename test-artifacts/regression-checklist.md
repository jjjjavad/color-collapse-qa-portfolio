# Regression Checklist

Run after any launch-code change. Check a box only when executed on the stated build.

## Automated

- [ ] BuildInfo ID matches the test record.
- [ ] `UnitTestRunner.Disabled = true` before Play.
- [ ] All 32 automated tests pass from a clean Play session.
- [ ] Re-run a second clean session; 32/32 passes again.
- [ ] Output contains no new script error or infinite-yield warning.

## Round and arena

- [ ] 64 tiles restore to HomeCFrame with ColorName intact.
- [ ] Standard color prompt collapses intended tiles.
- [ ] Color math/ingredient prompt collapses intended tiles.
- [ ] Arena geometry rule collapses intended region.
- [ ] Social rule counts the ArenaTiles beneath active players even with characters/effects overhead.
- [ ] Root above kill line survives; root at/below it dies.
- [ ] Edge, corner, seam, jump, dash, and push positions do not cause a false forced death.
- [ ] Void remains a backup death surface.
- [ ] Failed stage awards no Coins; successful stage awards 2.
- [ ] Winner receives 1 Win and 25 bonus Coins once.
- [ ] Restored tiles have no active `SafeThisCollapse` state.

## Player state and multiplayer

- [ ] Loaded/persistent/non-browsing players become Participants.
- [ ] Offline or Locked profiles remain Spectators and cannot shop.
- [ ] Late joiners receive stable join-next-round state.
- [ ] Shop browsers skip the next round until closing.
- [ ] Participant spawns are unique and maximally spaced.
- [ ] Lobby/spectator players cannot push participants.
- [ ] Participant reset is disabled and restored in Lobby/Spectator.
- [ ] 0, 1, 2, 8, and 24-player lifecycles complete.

## Second Chance

- [ ] Purchases 0→1→2→3 succeed with exact 750-Coin deductions.
- [ ] Fourth purchase rejects with no balance change.
- [ ] First eligible death queues revival and prevents premature winner.
- [ ] Token consumes only after successful character load and placement.
- [ ] Failed stage grants no survival Coins.
- [ ] Second death in the round eliminates without another token.
- [ ] Lobby/post-round/offline/failed respawn does not consume.
- [ ] Disconnect and shutdown during activation preserve correct inventory.

## Shop, UI, and cosmetics

- [ ] Exactly five tabs; no Outfit or Buy Coins tab.
- [ ] Purchase/equip one item from each cosmetic category and reconnect.
- [ ] Direct outfit purchase/equip/preview returns `invalid_item` with no mutation.
- [ ] Push and victory previews are visible and rate-limited.
- [ ] Consumable card displays `OWNED ×N`.
- [ ] Tutorial requires explicit completion/skip and explains push/Second Chance.
- [ ] Prompt word coloring does not color `RED` inside another word.
- [ ] Prompt is top-aligned within safe insets.
- [ ] Lobby overlook and spawn/return teleports remain aligned.

## Devices and audio

- [ ] Small Android, notched iPhone, tablet, desktop, and Xbox hardware pass.
- [ ] All touch targets are at least 44×44; Shop/Dash/Jump do not overlap.
- [ ] Xbox opens, cycles tabs, navigates cards, previews, purchases/equips, and closes.
- [ ] Lobby/round/overtime music is comfortable and collapse sting is not overpowering.

## Persistence and monetization

- [ ] Version-2 profile migrates to version 3 without loss.
- [ ] Session lock, heartbeat, stale lock, retry, leave, and shutdown behavior pass.
- [ ] Receipt Coins and receipt ID persist atomically.
- [ ] Duplicate receipt delivery grants exactly once.
- [ ] CoinProductsEnabled remains false until every receipt case passes.
