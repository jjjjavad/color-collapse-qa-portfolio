# Security and Abuse Review

## Threat model

Assume clients can call any replicated RemoteEvent/RemoteFunction at arbitrary frequency with malformed types, extreme values, stale state, forged item IDs/categories, and replayed actions. Clients cannot be trusted for Coins, ownership, equipped items, participant state, dash cooldown, push targets, Second Chance inventory, receipt completion, or session locks.

## Remote inventory

| Remote | Direction | Purpose | Server controls reviewed |
|---|---|---|---|
| StateEvent | Server→Client | HUD phase/prompt | No client handler |
| ChaosCountEvent | Server→Client | Social counts | No client authority |
| AudioEvent | Server→Client | Music/stingers | Participant audience enforced by server |
| TutorialEvent | Both | Tutorial cards/completion | Completion only marks loaded profile; no reward grant |
| DashEvent | Both | Dash request/result | Type, finite values, magnitude, cooldown, state, target corridor/LOS, velocity cap |
| ShopFunction | Client→Server | Snapshot, browsing, purchase/equip/preview | Shape, length, item/category, lobby, persistence, cap/ownership, rate limits |
| ShopEvent | Both | Async browsing/preview/sync | Same server validation; rate-limited |

## Shop and economy

- Item definitions and prices come from server-required `ShopCatalog`.
- Purchase/equip/consume operations live in `PlayerData` and require an active persistence session.
- Consumable cap is enforced before deduction and the mutation is persisted atomically or rolled back.
- Disabled/hidden outfit IDs are rejected before any profile mutation.
- Robux Coin prompts and receipt grants are feature-flagged off.
- Rate limits exist for general shop request, preview, and browsing changes.

Actual hostile probes rejected malformed, unknown, oversized, wrong-category, and outfit requests. Coins and ownership count were unchanged.

## Receipts

`ProcessReceipt` declines unknown products, disabled products, missing/offline players, unloaded data, or nonpersistent sessions with `NotProcessedYet`. For enabled known products, `GrantCoinsFromReceipt` uses a durable processed-receipt map and a single `UpdateAsync` mutation for receipt ID and Coin grant before returning success.

This design is appropriate, but exactly-once sandbox execution was **NOT RUN**. The disabled feature flag is the required containment. Do not enable Coin products based on code review alone.

## Persistence and locking

- Version-3 profiles are sanitized on load.
- Session lock includes server job/session ID and heartbeat.
- Fresh foreign lock yields a read-only session.
- DataStore failure yields a session-only Offline profile.
- Saves verify ownership of the active lock.
- Retry count is bounded; shutdown saving is bounded to 25 seconds.
- Receipt IDs are not pruned to the old 100-item window.

The audit fixed a trust/UX gap: loaded read-only/offline profiles could previously enter rounds and gain local-only rewards. They are now excluded by `CanPersist()`.

## Dash and push

- Request must be a table containing a finite Vector3 direction within magnitude limits.
- Server owns dash cooldown and one-air-dash state.
- Only active Participant attackers and targets can interact.
- Target must be in a forward corridor with clear line of sight.
- Server clamps push velocity.
- Rate/state maps are cleaned when players leave.

Actual Lobby probes with malformed and extreme payloads caused zero displacement.

## Gameplay exploit exposure

The current elimination policy intentionally has no horizontal, surface, color, support, or hover validation. A client capable of maintaining or teleporting a root above the kill line may survive. This is not a hidden code defect; it is a documented fairness-over-exploit-resistance product decision. It remains a High risk requiring explicit owner acceptance or a future server movement/arena-bounds control.

## Information handling

No secret/API key was found in the reviewed scripts. Private creator, product, receipt, and asset IDs are excluded from this portfolio. Test evidence should redact usernames, balances, and IDs before external use.

## Remaining security tests

- Fault-injected session lock/outage and stale-lock recovery.
- Duplicate/late receipts and shutdown during receipt persistence.
- Remote flood under 24 clients.
- Second Chance disconnect/shutdown/failure timing.
- NaN/Infinity coverage where Roblox value construction permits it.
- Movement/teleport exploitation under the accepted Y-only policy.

## Assessment

No tested client request produced unauthorized state. The main contained P0 risk is unverified receipts, safely disabled. The main open gameplay-security risk is intentional Y-only survival.
