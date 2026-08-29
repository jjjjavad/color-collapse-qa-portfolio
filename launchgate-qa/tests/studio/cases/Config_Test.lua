--!strict

return function(t: any)
	local Config = require(game:GetService("ServerStorage").UnitTest.Subjects.Config)
	local expect = t.expect

	-- Valid overrides replace only the named threshold and preserve defaults.
	t.test("merges valid threshold overrides", function()
		local config, warnings = Config.normalize({ thresholds = { maxInstances = 1234 } })
		expect.equal(config.thresholds.maxInstances, 1234)
		expect.equal(config.thresholds.maxActiveSounds, 100)
		expect.equal(#warnings, 0)
	end)

	-- Negative thresholds are rejected instead of silently disabling a guard.
	t.test("rejects negative thresholds", function()
		local config, warnings = Config.normalize({ thresholds = { maxInstances = -1 } })
		expect.equal(config.thresholds.maxInstances, 50000)
		expect.truthy(#warnings > 0)
	end)

	-- Invalid property checks are ignored and produce a visible warning.
	t.test("ignores malformed property checks", function()
		local config, warnings = Config.normalize({ propertyChecks = { { path = "Workspace" } } })
		expect.equal(#config.propertyChecks, 0)
		expect.truthy(#warnings > 0)
	end)

	-- Duplicate manual-gate ids cannot overwrite each other's persisted state.
	t.test("keeps manual gate ids unique", function()
		local config, warnings = Config.normalize({
			manualGates = {
				{ id = "security", label = "First" },
				{ id = "security", label = "Duplicate" },
			},
		})
		expect.equal(#config.manualGates, 1)
		expect.equal(config.manualGates[1].label, "First")
		expect.truthy(#warnings > 0)
	end)
end
