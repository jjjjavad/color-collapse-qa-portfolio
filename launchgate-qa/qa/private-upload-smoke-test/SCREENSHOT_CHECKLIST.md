# Screenshot checklist

Use PNG at the host's native resolution. Keep the Studio window large enough that status text is legible. Do not crop away context needed to identify the LaunchGate panel, but redact unrelated usernames, asset IDs, notifications, and private project names before wider sharing.

Session filename prefix: `LG-PU-<sequence>-<state>.png`.

## Required evidence

| Done | Filename | Must show | Reject when |
| --- | --- | --- | --- |
| [ ] | `LG-PU-02-hold.png` | LaunchGate **Scan** tab, header badge `HOLD`, completed-scan timestamp, summary with `Manual gates not run: 7`. | Badge or manual count is hidden; scan is still running; image is from a local-file NO-GO. |
| [ ] | `LG-PU-03-nogo.png` | LaunchGate **Gates** tab, header badge `NO-GO`, `Multiplayer and concurrency`, its `FAIL` button, and required/blocker metadata. | The failing gate or header badge is off-screen; failure belongs only to an automated fixture. |
| [ ] | `LG-PU-04-ready.png` | LaunchGate **Scan** tab, header badge `READY`, completed-scan summary, and `Manual gates not run: 0`. | Any required gate remains incomplete; READY is not readable. |
| [ ] | `LG-PU-05-report.png` | LaunchGate **Report** tab, report title, `Release status: READY`, generated UTC timestamp, and the **Export report to ServerStorage** button. | Status line is hidden or the report predates the READY transition. |
| [ ] | `LG-PU-06-exported-report.png` | Studio Explorer expanded to `ServerStorage > LaunchGateReports > Report_...`; selected StringValue; Properties showing `LaunchGateVersion`, `ReleaseStatus = READY`, and enough of `Value` to identify the report. | Only the folder is shown; selected value is ambiguous; release attribute/body is not visible. |

If the Properties panel cannot show the attributes and report body together at a readable size, take a second image named `LG-PU-06b-exported-report-value.png`. Treat it as part of required item 06, not as a substitute for the Explorer-path image.

## Optional but useful evidence

| Done | Filename | Must show |
| --- | --- | --- |
| [ ] | `LG-PU-01-private-install.png` | Toolbox Inventory/Creations plugin details with the expected private QA name, owner, and install state. Redact the asset ID if evidence leaves the team. |
| [ ] | `LG-PU-02b-required-checks.png` | Checks tab with all three required automated checks passing. |
| [ ] | `LG-PU-07-undo.png` | Explorer after Undo showing that the just-exported StringValue is gone. |

## Evidence review

Before marking the smoke test passed, confirm:

- HOLD, NO-GO, and READY are from the same newly published private place and test session;
- the NO-GO image visibly ties the decision to a required manual gate failure;
- the READY report was generated after every gate reached PASS;
- the exported object's attribute and body agree on `READY`;
- no screenshot exposes credentials, cookies, personal information, unpublished asset IDs outside the approved audience, or unrelated workspace content; and
- filenames in `RESULTS_TEMPLATE.md` exactly match the delivered files.
