# Evidence Index

Evidence is sanitized: no creator ID, product ID, receipt ID, private asset ID, username, persistent balance, or secret is recorded.

## Executed evidence

| File | What it proves |
|---|---|
| [Executed session report](playtest-session-report.md) | Consolidated environment, scope, results, and limitations for the recorded Studio QA session. |
| [Automation output](automated-test-run-2026-08-13.txt) | Exact 32-test pass output from the first run plus confirmation of two further clean runs. |
| [Ray-filter reproduction](ray-filter-reproduction.json) | A temporary obstruction reproduced the unfiltered social-ray failure and verified filtered success. |
| [Remote validation](remote-validation.json) | Hostile shop and lobby movement requests were rejected without state mutation or movement. |
| [Scene baseline](scene-analysis-summary.json) | Sanitized client/server scene-health baseline and the unavailable ScriptMemory flag. |
| [Device observations](device-observations.md) | Simulator viewports, measured shop bounds, touch-target scans, and the Xbox limitation. |

## Visual evidence

| File | Source and claim boundary |
|---|---|
| [Arena and lobby capture](screenshots/arena-lobby-overlook.jpg) | Connected Studio Edit capture of the elevated lobby and 64-tile arena. |
| [Desktop shop capture](screenshots/shop-desktop-runtime-sanitized.jpg) | Local Play capture of the five-category shop; persistent balance and win values were redacted before capture. |
| [iPhone 17 Pro capture](screenshots/shop-iphone17-runtime-sanitized.jpg) | Landscape Device Simulator runtime capture at the recorded 874×402 simulation. Physical-device behavior is not claimed. |
| [Xbox One capture](screenshots/shop-xbox-runtime-sanitized.jpg) | Runtime simulator capture after Button Y opened the shop and established initial focus. Full controller flow is not claimed. |
| [Arena configuration rendering](screenshots/arena-lobby-overlook.svg) | Data-backed diagram of the raised lobby and preserved arena layout. |
| [Five-category shop rendering](screenshots/shop-five-categories.svg) | Rendering of the verified launch catalog and disabled outfit/Robux paths. |
| [Device matrix](screenshots/device-matrix.svg) | Rendering of recorded Studio simulator measurements; physical-device coverage is not claimed. |
| [Automation result](screenshots/automation-result.svg) | Rendering of the committed 32/32 raw output. |

All JPEG captures are from the connected Color Collapse Studio place. Private test balance and win values were replaced in the running client with an explicit redaction label before the runtime captures; no persistent profile value was changed. Supporting renderings remain clearly labeled, and the raw log, JSON, and device notes remain the source of truth for numeric claims.

## Evidence policy

`PASS` describes only executed behavior or a deterministic inspected invariant. Multiplayer, physical-hardware, persistence-fault, soak, and commerce items remain `NOT RUN`; none is implied to have passed.
