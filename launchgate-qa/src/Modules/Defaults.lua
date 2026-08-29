--!strict

local Defaults = {
	schemaVersion = 1,
	thresholds = {
		maxInstances = 50000,
		maxUnanchoredParts = 500,
		maxParticleEmitters = 500,
		maxActiveSounds = 100,
	},
	requiredInstances = {},
	propertyChecks = {},
	manualGates = {
		{ id = "multiplayer", label = "Multiplayer and concurrency", severity = "blocker", required = true },
		{ id = "persistence", label = "Persistence and reconnects", severity = "blocker", required = true },
		{ id = "commerce", label = "Commerce and receipts", severity = "blocker", required = true },
		{ id = "mobile", label = "Physical mobile device", severity = "major", required = true },
		{ id = "console", label = "Controller and console", severity = "major", required = true },
		{ id = "performance", label = "Performance and long session", severity = "major", required = true },
		{ id = "security", label = "Remote and server-authority review", severity = "blocker", required = true },
	},
}

return Defaults
