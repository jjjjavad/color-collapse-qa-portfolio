# Minimal Roblox smoke place

`LaunchGateSmokeTest.rbxlx` is a directly openable, dependency-free Studio place. It contains only:

- one anchored `Workspace.Baseplate`;
- `ReplicatedStorage.Remotes.Ping` as a minimal RemoteEvent inventory fixture;
- `ReplicatedStorage.LaunchGateConfig` with one required instance check and one required property check; and
- empty `ServerStorage`, where LaunchGate creates the explicit report export.

The config uses LaunchGate's normal seven default manual gates. `LaunchGateConfig.lua` is the readable source embedded in the place and is included for review; testers do not need to copy or run it.

Open the `.rbxlx` file, publish it as a **new private experience**, and scan only after Studio is associated with that published place. Do not insert the plugin's `.rbxmx` carrier into this sample; install the private uploaded plugin through Toolbox instead.

The smoke flow deliberately changes only LaunchGate's plugin-setting state and the explicit report export. It does not need Play mode, HTTP access, DataStore access, third-party assets, or external packages.
