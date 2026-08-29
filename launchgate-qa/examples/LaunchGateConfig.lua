--!strict

-- Optional configuration. Place this ModuleScript in ReplicatedStorage and
-- name it exactly "LaunchGateConfig".
return {
	schemaVersion = 1,

	thresholds = {
		maxInstances = 50000,
		maxUnanchoredParts = 500,
		maxParticleEmitters = 500,
		maxActiveSounds = 100,
	},

	requiredInstances = {
		{
			id = "remotes_folder",
			label = "ReplicatedStorage remotes folder",
			path = "ReplicatedStorage.Remotes",
			className = "Folder",
			required = true,
		},
	},

	propertyChecks = {
		{
			id = "streaming_enabled",
			label = "Workspace streaming enabled",
			path = "Workspace",
			property = "StreamingEnabled",
			expected = true,
			required = false,
		},
	},

	-- Omit manualGates to use LaunchGate's seven default release gates.
}
