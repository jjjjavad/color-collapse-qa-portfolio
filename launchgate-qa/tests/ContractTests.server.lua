--!strict

-- Studio contract tests. Put this script beside a copy of the Modules folder
-- in ServerScriptService, then run a local server session.
local Modules = script.Parent.Modules
local Config = require(Modules.Config)
local Report = require(Modules.Report)
local Status = require(Modules.Status)

local passed = 0
local failed = 0

local function expect(condition: boolean, message: string)
	if condition then
		passed += 1
	else
		failed += 1
		warn("[LaunchGate test] " .. message)
	end
end

local config, warnings = Config.normalize({
	schemaVersion = 1,
	thresholds = { maxInstances = 1234 },
	requiredInstances = {
		{ id = "folder", path = "ReplicatedStorage.Remotes", className = "Folder" },
	},
})

expect(config.thresholds.maxInstances == 1234, "valid thresholds should override defaults")
expect(config.thresholds.maxActiveSounds == 100, "omitted thresholds should keep defaults")
expect(#config.requiredInstances == 1, "valid required-instance rules should be retained")
expect(#config.manualGates == 7, "omitting manual gates should preserve defaults")
expect(#warnings == 0, "valid configuration should not produce warnings")

local state = { gates = {} }
for _, gate in ipairs(config.manualGates) do
	state.gates[gate.id] = { status = "NOT_RUN", note = "" }
end

local scan = {
	generatedAt = "2026-01-01T00:00:00Z",
	checks = {
		{ id = "published", label = "Published", status = "PASS", message = "ok", required = true },
	},
	stats = { instances = 1 },
}

local evaluation = Status.evaluate(scan, config, state)
expect(evaluation.status == "HOLD", "required NOT_RUN manual gates should hold release")

for _, gateState in pairs(state.gates) do
	gateState.status = "PASS"
end
evaluation = Status.evaluate(scan, config, state)
expect(evaluation.status == "READY", "all required checks and gates should produce READY")

state.gates.security.status = "FAIL"
evaluation = Status.evaluate(scan, config, state)
expect(evaluation.status == "NO-GO", "a required failed gate should produce NO-GO")

local report = Report.build(scan, config, state, evaluation, {})
expect(string.find(report, "Release status: NO-GO", 1, true) ~= nil, "report should include release status")
expect(string.find(report, "A READY result", 1, true) ~= nil, "report should include the non-guarantee disclaimer")

print(("[LaunchGate tests] %d passed, %d failed"):format(passed, failed))
assert(failed == 0, "LaunchGate contract tests failed")
