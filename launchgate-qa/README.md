# LaunchGate QA

LaunchGate QA is a Roblox Studio release-readiness plugin. It combines objective, read-only scene checks with explicit manual release gates so unexecuted testing is never presented as a pass.

## Core behavior

- Scanning is read-only and does not insert scripts or change game settings.
- Required manual gates begin as `NOT_RUN`.
- A required failure produces `NO-GO`; incomplete required testing produces `HOLD`; all required checks passing produces `READY`.
- Gate state is stored per place using plugin settings.
- Report export is an explicit action that inserts a dated `StringValue` under `ServerStorage.LaunchGateReports` and creates undo waypoints.
- The plugin contains no telemetry, outbound HTTP, obfuscated code, or remote asset loading.

## Install from the packaged model

1. Run `python tools/package_plugin.py`.
2. In Roblox Studio, open a disposable test place and insert `build/LaunchGateQA.rbxmx` using **Asset Manager → Bulk Import** or drag the file into Studio.
3. Select the `LaunchGateQA` model in Explorer.
4. Use **Plugins → Save as Local Plugin**.
5. Remove the imported model from the test place; the saved local plugin is separate.
6. Open LaunchGate from the Studio toolbar and run a scan.

The generated RBXMX is an install carrier. Do not leave it inside a production game's DataModel.

## Optional configuration

Copy `examples/LaunchGateConfig.lua` into a ModuleScript named `LaunchGateConfig` under `ReplicatedStorage`. The public schema supports:

- `thresholds`: advisory numeric scene budgets.
- `requiredInstances`: path/class checks.
- `propertyChecks`: primitive property-value checks.
- `manualGates`: optional replacement for the seven default gates.

Configuration is loaded only after the user clicks **Run read-only scan**. Invalid fields are ignored with visible report warnings.

## Validate

```powershell
python tools/package_plugin.py
python tools/validate_package.py
```

For Roblox-runtime contract tests, put `tests/ContractTests.server.lua` and a copy of `src/Modules` under the same container in `ServerScriptService`, then run a local server session.

## Seller notes

- Working product name: **LaunchGate QA – Release Readiness**.
- Initial price: **$9.99 USD**.
- Paid source remains readable and self-contained to satisfy Creator Store safety expectations.
- A `READY` result is not a warranty or guarantee that an experience is defect-free.
