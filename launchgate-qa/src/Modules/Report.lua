--!strict

local Report = {}

local function lineForCheck(check: any): string
	local required = check.required and " [REQUIRED]" or ""
	return ("[%s]%s %s — %s"):format(check.status, required, check.label, check.message)
end

function Report.build(scan: any, config: any, state: any, evaluation: any, configWarnings: { string }): string
	local lines = {
		"LaunchGate QA — Release Readiness Report",
		("Generated: %s"):format(scan.generatedAt),
		("Release status: %s"):format(evaluation.status),
		"",
		"AUTOMATED CHECKS",
	}

	for _, check in ipairs(scan.checks) do
		table.insert(lines, lineForCheck(check))
	end

	table.insert(lines, "")
	table.insert(lines, "MANUAL RELEASE GATES")
	for _, gate in ipairs(config.manualGates) do
		local gateState = state.gates[gate.id] or { status = "NOT_RUN", note = "" }
		local required = gate.required and " [REQUIRED]" or ""
		local note = gateState.note ~= "" and (" — " .. gateState.note) or ""
		table.insert(lines, ("[%s]%s %s (%s)%s"):format(gateState.status, required, gate.label, gate.severity, note))
	end

	table.insert(lines, "")
	table.insert(lines, "SCENE STATISTICS")
	local keys = {}
	for key in pairs(scan.stats) do
		table.insert(keys, key)
	end
	table.sort(keys)
	for _, key in ipairs(keys) do
		table.insert(lines, ("%s: %s"):format(key, tostring(scan.stats[key])))
	end

	if #configWarnings > 0 then
		table.insert(lines, "")
		table.insert(lines, "CONFIGURATION WARNINGS")
		for _, warning in ipairs(configWarnings) do
			table.insert(lines, "- " .. warning)
		end
	end

	table.insert(lines, "")
	table.insert(lines, "A READY result means configured checks passed. It is not a guarantee that the experience is defect-free.")
	return table.concat(lines, "\n")
end

return Report
