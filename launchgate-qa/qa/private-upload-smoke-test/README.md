# LaunchGate QA private-upload smoke-test kit

Use this kit to test a **private Roblox plugin upload** from a clean Studio profile without exposing the plugin or the sample experience publicly.

The test proves this release path:

```text
private upload -> clean install -> HOLD -> NO-GO -> READY -> report export
```

## Kit contents

| File | Purpose |
| --- | --- |
| `PRIVATE_UPLOAD.md` | Producer steps for creating and sharing the private QA upload. |
| `CLEAN_PROFILE_TEST.md` | Exact clean-profile smoke-test procedure and expected results. |
| `SCREENSHOT_CHECKLIST.md` | Required evidence, framing, filenames, and acceptance criteria. |
| `RESULTS_TEMPLATE.md` | One-page session record for the tester. |
| `sample/LaunchGateSmokeTest.rbxlx` | Minimal Studio place to open and publish privately before scanning. |
| `sample/LaunchGateConfig.lua` | Human-readable copy of the config embedded in the place. |
| `validate_kit.py` | Offline structural validation for this kit. |

## Scope and pass condition

Run this test against a newly uploaded **private** plugin asset and a newly published **private** copy of the sample place. The smoke test passes only when:

- the plugin installs from the QA account's private Inventory or Creations view;
- the first scan is `HOLD` with seven required manual gates at `NOT_RUN`;
- one required manual failure changes the result to `NO-GO`;
- passing all seven required manual gates changes the result to `READY`;
- export creates a dated `StringValue` under `ServerStorage.LaunchGateReports` whose `ReleaseStatus` attribute and report body both say `READY`;
- the required screenshots in `SCREENSHOT_CHECKLIST.md` are captured; and
- no public distribution toggle is enabled for either the plugin or sample experience.

Do not use a production place. Manual gate values in this smoke test are state-transition inputs, not claims that real multiplayer, commerce, device, performance, or security testing occurred.

## Before handing the kit to QA

From the `launchgate-qa` directory, run:

```powershell
python tools/package_plugin.py
python tools/validate_package.py
python qa/private-upload-smoke-test/validate_kit.py
```

All three commands must finish successfully. Then follow `PRIVATE_UPLOAD.md`.

## Current Roblox references

- [Studio plugins: upload a plugin to Inventory/Creations](https://create.roblox.com/docs/studio/plugins#upload-plugins)
- [Toolbox: install plugins and use Inventory/Creations](https://create.roblox.com/docs/projects/assets/toolbox)
- [Creator Store: asset distribution and direct sharing](https://create.roblox.com/docs/production/creator-store)
- [Publish a Studio experience](https://create.roblox.com/docs/tutorials/curriculums/building/test-and-save#publish-to-roblox)
- [Roblox place files (`.rbxl` and `.rbxlx`)](https://create.roblox.com/docs/projects/place-files)

These links were checked on 2026-08-28. Roblox may rename menu items; preserve the intent if the UI wording changes.
