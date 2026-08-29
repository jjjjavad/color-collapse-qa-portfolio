# LaunchGate QA private-upload smoke-test result

## Session

| Field | Value |
| --- | --- |
| Date/time (UTC) | `<YYYY-MM-DDTHH:MM:SSZ>` |
| Tester | `<name or QA alias>` |
| OS | `<OS and version>` |
| Roblox Studio version | `<version>` |
| Clean environment | `<new OS profile or disposable VM>` |
| Plugin asset ID | `<private record; redact in shared copy if needed>` |
| Plugin owner | `<owner>` |
| Build/commit | `<identifier>` |
| Upload carrier SHA-256 | `<SHA-256 of build/LaunchGateQA.rbxmx>` |
| Private sample experience/place ID | `<private record>` |

## Results

| Check | Expected | Actual | Pass? | Evidence |
| --- | --- | --- | --- | --- |
| Private-upload install | Installs from authorized Inventory/Creations; no local carrier | `<actual>` | `<Y/N>` | `LG-PU-01-private-install.png` or note |
| Initial decision | `HOLD`; seven manual gates `NOT_RUN` | `<actual>` | `<Y/N>` | `LG-PU-02-hold.png` |
| Required failure | `NO-GO` after Multiplayer gate reaches `FAIL` | `<actual>` | `<Y/N>` | `LG-PU-03-nogo.png` |
| All required gates pass | `READY`; zero manual gates not run | `<actual>` | `<Y/N>` | `LG-PU-04-ready.png` |
| Report preview | Report body says `Release status: READY` | `<actual>` | `<Y/N>` | `LG-PU-05-report.png` |
| Explicit export | One dated StringValue under `ServerStorage.LaunchGateReports` | `<actual>` | `<Y/N>` | `LG-PU-06-exported-report.png` |
| Export metadata | `LaunchGateVersion` correct; attribute/body both `READY` | `<actual>` | `<Y/N>` | `LG-PU-06-exported-report.png` |
| Undo/redo | Undo removes latest export; redo restores it | `<actual>` | `<Y/N>` | `<note or optional image>` |
| Privacy | Plugin and sample experience remain private | `<actual>` | `<Y/N>` | `<private dashboard check>` |

## Defects and observations

| ID | Severity | Summary | Reproduction/evidence |
| --- | --- | --- | --- |
| `<none or ID>` | `<severity>` | `<summary>` | `<steps and filename>` |

## Final decision

- [ ] PASS - all required rows passed and required screenshots are acceptable.
- [ ] FAIL - one or more required rows failed; defects are linked above.
- [ ] BLOCKED - the private asset, account permission, Studio service, or environment prevented execution.

Tester sign-off: `<name/alias and UTC timestamp>`

Reviewer sign-off: `<name/alias and UTC timestamp>`
