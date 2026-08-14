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
| [Arena and lobby](screenshots/arena-lobby-overlook.svg) | Data-backed rendering of the connected Studio arena/lobby configuration; not presented as a raw gameplay screenshot. |
| [Five-category shop](screenshots/shop-five-categories.svg) | Rendering of the verified launch catalog and disabled outfit/Robux paths. |
| [Device matrix](screenshots/device-matrix.svg) | Rendering of recorded Studio simulator measurements; physical-device coverage is not claimed. |
| [Automation result](screenshots/automation-result.svg) | Rendering of the committed 32/32 raw output. |

The earlier in-session capture tool did not persist raw image files. The visual cards in this repository therefore use verified measurements and recorded observations, clearly labeled as data-backed renderings. They are durable supporting visuals, while the raw log, JSON, and device notes remain the source of truth.

## Evidence policy

`PASS` describes only executed behavior or a deterministic inspected invariant. Multiplayer, physical-hardware, persistence-fault, soak, and commerce items remain `NOT RUN`; none is implied to have passed.
