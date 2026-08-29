# Clean-profile smoke test

Estimated hands-on time: 20-30 minutes.

## Preconditions

- Use a fresh OS user profile or a clean disposable VM with a current Roblox Studio install. This avoids a local plugin copy and old plugin settings.
- Sign in to the Roblox account that owns the private upload or has explicit permission to it.
- Have the private plugin asset ID, asset owner, build identifier, and this kit available.
- Keep both the plugin asset and the sample experience private throughout the run.
- Turn on Studio **Explorer**, **Properties**, **Output**, and **Toolbox** panels before capturing evidence.

Do not clear an existing developer's Studio folders to simulate a clean profile. A separate OS profile or disposable VM is safer and produces better evidence.

## A. Install only from the private upload

1. Start Studio in the clean profile and open an empty local place.
2. Confirm LaunchGate is not already present in the Plugins toolbar or plugin-management view.
3. Open **Toolbox** from Studio's **Window** menu or **Home** toolbar.
4. Open **Inventory** or **Creations**, filter to plugins, and locate the exact private asset ID supplied by the owner.
5. Open its details, verify the expected name, owner, and build, then click **Install**.
6. Confirm a `LaunchGate` button appears in the **LaunchGate QA** toolbar section. Restart Studio once if the toolbar does not refresh after a successful install.
7. Capture the optional install-source screenshot described in `SCREENSHOT_CHECKLIST.md`.

Fail the run if installation required `build/LaunchGateQA.rbxmx`, **Save as Local Plugin**, or public Creator Store distribution. The purpose of this run is to test the private uploaded artifact.

## B. Open and privately publish the sample

1. Open `sample/LaunchGateSmokeTest.rbxlx` directly in Studio.
2. In Explorer, verify:
   - `Workspace.Baseplate` exists and is anchored;
   - `ReplicatedStorage.Remotes.Ping` exists; and
   - `ReplicatedStorage.LaunchGateConfig` is a ModuleScript.
3. Use **File > Publish to Roblox** and create a new experience named `LaunchGate QA Smoke <date-time>`.
4. Leave the new experience private. New experiences are private by default, but verify its access setting before continuing.
5. If the current Studio session still shows the place as a local file after publishing, close it and reopen the newly published private experience from **My Experiences**.
6. Do not enter Play mode. LaunchGate is a Studio plugin and this test runs in edit mode.

Publishing is required because `Published place identity` is a required automated check. An unassociated local file correctly produces `NO-GO`, which would invalidate the intended starting state.

## C. Prove HOLD

1. Click the Studio toolbar's **LaunchGate** button.
2. On the **Scan** tab, click **Run read-only scan** and wait for the button to return from `Scanning...` to `Run read-only scan`.
3. Confirm the header badge says `HOLD`.
4. Confirm the summary says `Manual gates not run: 7` and reports no required automated failure.
5. Open **Checks** and verify:
   - `Published place identity` is `PASS`;
   - `Smoke fixture remotes folder` is `PASS`;
   - `Smoke fixture baseplate is anchored` is `PASS`; and
   - no check marked `[REQUIRED]` has status `FAIL`.
6. Return to **Scan** and capture `LG-PU-02-hold.png`.

Expected result: automated required checks pass, all seven required manual gates remain `NOT_RUN`, and the release decision is `HOLD`.

## D. Prove NO-GO

Gate buttons cycle in this order:

```text
NOT_RUN -> PASS -> FAIL -> NOT_RUN
```

1. Open **Gates**.
2. On `Multiplayer and concurrency`, click the `NOT_RUN` button once to reach `PASS`, then click it again to reach `FAIL`.
3. Leave the other six gates at `NOT_RUN`.
4. Confirm the header badge changes immediately to `NO-GO`.
5. Capture `LG-PU-03-nogo.png` with both the `NO-GO` badge and the failing required gate visible.

Expected result: a required failure takes precedence over incomplete required gates, so the decision is `NO-GO`.

## E. Prove READY

1. On `Multiplayer and concurrency`, click `FAIL` once to return to `NOT_RUN`, then once more to reach `PASS`.
2. Click each of the other six gate buttons exactly once so every required gate reads `PASS`.
3. Confirm the header badge changes to `READY`.
4. On **Scan**, confirm `Manual gates not run: 0` and capture `LG-PU-04-ready.png`.

The manual PASS values here only exercise release-state behavior. They are not evidence that the seven real test disciplines were executed against a production game.

## F. Review and export the report

1. Open **Report**.
2. Confirm the first lines contain `LaunchGate QA — Release Readiness Report` and `Release status: READY`.
3. Confirm the manual release section lists all seven gates as `[PASS] [REQUIRED]`.
4. Capture `LG-PU-05-report.png` before export.
5. Click **Export report to ServerStorage** exactly once.
6. In Explorer, expand `ServerStorage.LaunchGateReports` and select the single `Report_YYYYMMDD_HHMMSS` StringValue.
7. In Properties, confirm:
   - `LaunchGateVersion` is the tested plugin version;
   - `ReleaseStatus` is `READY`; and
   - `Value` begins with the report title and contains `Release status: READY`.
8. Capture `LG-PU-06-exported-report.png` with Explorer and Properties visible.
9. Press Undo once and verify the exported report value is removed. Redo once and verify it returns. Record both observations; no additional screenshot is required unless either behavior is unclear.

Expected result: the scan and gate edits do not insert anything into the place. Only the explicit export creates `ServerStorage.LaunchGateReports` and its dated StringValue.

## G. Finish the run

1. Complete `RESULTS_TEMPLATE.md` with actual values, evidence filenames, and any defect IDs.
2. Confirm all required images in `SCREENSHOT_CHECKLIST.md` are present and readable.
3. Save a local copy only if your evidence policy requires it.
4. Keep the uploaded plugin asset and experience private. The owner can archive or delete the disposable QA assets after evidence review under the team's retention policy.

## Fast troubleshooting

| Symptom | Check |
| --- | --- |
| Plugin is absent from Inventory/Creations | Confirm the signed-in account owns the private asset or has explicit permission, and confirm the exact asset ID. |
| Toolbar button is absent after install | Confirm Studio reported a successful install, then restart Studio once and check plugin management for an enabled state. |
| First scan is `NO-GO` | In **Checks**, inspect `Published place identity`. Publish or reopen the private experience until it has nonzero place and game IDs. |
| Smoke fixture check fails | Reopen the untouched sample and verify `ReplicatedStorage.Remotes` is a Folder and `Workspace.Baseplate.Anchored` is true. |
| First scan is already `READY` or a gate is not `NOT_RUN` | The profile/place is not clean for this persistence key. Publish a new private sample experience, or restart from a genuinely clean Studio profile. |
| Export button does nothing | Run a scan first, return to **Report**, export once, and inspect Studio Output for `[LaunchGate QA]` warnings. |
