--!strict

-- This source is embedded in LaunchGateSmokeTest.rbxlx as
-- ReplicatedStorage.LaunchGateConfig.
return {
	schemaVersion = 1,

	thresholds = {
		maxInstances = 250,
		maxUnanchoredParts = 0,
		maxParticleEmitters = 0,
		maxActiveSounds = 0,
	},

	requiredInstances = {
		{
			id = "smoke_remotes",
			label = "Smoke fixture remotes folder",
			path = "ReplicatedStorage.Remotes",
			className = "Folder",
			required = true,
		},
	},

	propertyChecks = {
		{
			id = "smoke_baseplate_anchored",
			label = "Smoke fixture baseplate is anchored",
			path = "Workspace.Baseplate",
			property = "Anchored",
			expected = true,
			required = true,
		},
	},

	-- Omitted on purpose: LaunchGate supplies its seven default manual gates.
}
