# Prepare the private QA upload

Owner action only. This procedure creates a separate, non-public QA asset. It does not publish the sellable Creator Store listing.

## 1. Build and validate the upload carrier

From `launchgate-qa`:

```powershell
python tools/package_plugin.py
python tools/validate_package.py
python qa/private-upload-smoke-test/validate_kit.py
```

Expected package validation output ends with:

```text
OK: ...\launchgate-qa\build\LaunchGateQA.rbxmx
```

Record the exact carrier hash before uploading:

```powershell
Get-FileHash build/LaunchGateQA.rbxmx -Algorithm SHA256
```

Stop if any command fails. Copy the SHA-256 value into `RESULTS_TEMPLATE.md` so the private asset can be traced to the tested carrier.

## 2. Upload a private QA plugin asset

1. Open a disposable empty place in Roblox Studio. Do not use the sample place or a production place as the upload carrier.
2. Drag `build/LaunchGateQA.rbxmx` into Studio, or import it with Asset Manager.
3. In Explorer, expand `LaunchGateQA` and confirm it contains `Main` plus the `Modules` folder. The folder must contain `Config`, `Defaults`, `Persistence`, `Report`, `Scanner`, `Status`, and `UI`.
4. Select the root `LaunchGateQA` model.
5. Open Studio's **Plugins** menu and choose **Publish as Plugin**.
6. Create a new asset named `LaunchGate QA - Private QA <build>` and choose the intended owner. Use a build identifier such as the short commit or date; do not overwrite a live public asset for this test.
7. Submit the upload. Record the asset ID, owner, build identifier, carrier SHA-256, and upload time in `RESULTS_TEMPLATE.md`.
8. Remove the imported `LaunchGateQA` model from the disposable place. It is an upload carrier and must not remain inside a game DataModel.

Roblox makes an uploaded plugin available to its owner through Toolbox **Inventory** and **Creations**. Uploading it does not require public Creator Store distribution.

## 3. Keep it private and grant only test access

1. Open the new plugin under Creator Dashboard **Development Items**.
2. Verify **Distribute on Creator Store** is off. Do not enable pricing or public distribution.
3. If QA uses another Roblox account, grant that creator explicit access from the asset's permissions page. Record the QA account only in the private session record, not in screenshots intended for wider circulation.
4. If the dashboard does not offer the required direct permission for this plugin asset, use the owner account in a clean OS profile or clean VM. Do not make the asset public as a workaround.

Private assets remain permission-checked. A QA account without ownership or explicit access should be unable to install the asset.

## 4. Send QA the handoff values

Provide these values out of band:

- plugin asset ID and direct Creator Dashboard or Toolbox link;
- asset owner;
- build identifier or commit;
- authorized QA account;
- this `private-upload-smoke-test` folder.

Do not send account cookies, local plugin files, or production credentials.
