# Performance Test Plan and Baseline

## Goals

Measure join cost, steady-state client/server frame time, render load, memory, network/physics behavior, and retained temporary instances from 1 through 24 players. Performance is a release criterion because collapse physics, particles, UI, and crowded pushing can behave differently at capacity.

## Short-run baseline actually measured

SceneAnalysisService was run during a one-player local Play session.

### Client

| Metric | Observed |
|---|---:|
| Runtime instances | 868 |
| Triangles | 13,586 |
| Draw calls | 18 |
| Opaque | 12,502 triangles / 10 draws |
| UI | 46 triangles / 1 draw |
| Sky | 1,038 triangles / 7 draws |
| Audio memory | 4,774,842 bytes |
| Animation memory | 139,261 bytes |
| Unparented instances | 42 |

Client unparented instances were attributed to standard Freecam/PlayerModule paths and the avatar `Animate` script. A small snapshot alone does not establish accumulation.

### Server

| Metric | Observed |
|---|---:|
| Runtime instances | 621 |
| Audio memory | 0 bytes in server query |
| Animation memory | 495,207 bytes |
| Unparented instances | 4 |

The four server items were attributed evenly to DashService and GameController. They require trend comparison during a soak before classification; short-lived unparented instances can be normal.

### Limitation

`GetScriptMemoryAsync()` returned `ScriptMemory requires STUDIOPLAT37936 flag` on client and server. This is recorded as an environment limitation, not a pass.

The render baseline is far below the scene-analysis contextual reference of roughly 800k triangles/600 draw calls, but that does not prove device frame rate, script cost, network cost, or 24-player performance.

## Required load matrix

Run 0, 1, 2, 8, and 24 clients. For each, capture:

- Server heartbeat/frame time and memory.
- Client frame rate, CPU/GPU frame time, memory, and ping on representative desktop/mobile hardware.
- Instance composition and custom-script unparented counts.
- Network receive/send and physics ownership behavior.
- Join time until interactive lobby.
- Collapse start/end frame spikes.
- Dash/push crowd spikes.
- Second Chance character-load/persist stalls.
- Victory effects and shop preview bursts.

## Scenarios

1. Empty server idle for 10 minutes.
2. One player: full 16-stage round plus overtime if reachable.
3. Eight players: crowded pushes and repeated effects.
4. Twenty-four players: spawn, social rule, simultaneous fall, revival, mass return to lobby.
5. Thirty-minute soak: repeated rounds, respawns, previews, shop open/close, and player churn.
6. Low-end Android: auto graphics and low graphics comparison.
7. Xbox: shop open plus active round at TV resolution.

## Provisional thresholds

Thresholds should be confirmed against the product’s target devices. Until then:

- No repeatable client freeze over 250 ms caused by custom gameplay.
- No server frame degradation that changes collapse/reward ordering.
- No monotonic custom-script retained-instance growth across repeated identical rounds.
- No material memory growth after a full round returns to lobby and cleanup settles.
- No visible control/input latency under the intended player count.
- 95% of join attempts reach an interactive lobby without script errors in the test sample.

## Capture procedure

1. Record build, Studio/client version, device, graphics, player count, and network conditions.
2. Capture baseline after lobby settles.
3. Mark timestamps for intermission, warning, collapse, revival, victory, and respawn.
4. Capture at 15 and 30 minutes.
5. Compare custom-script instance counts and top frame spikes.
6. Save MicroProfiler/Developer Console exports where available and redact player identifiers.

## Current verdict

The scene itself is lightweight in the measured view. Capacity, soak, low-end hardware, and script-memory evidence are **NOT RUN**, so performance is not fully signed off.
