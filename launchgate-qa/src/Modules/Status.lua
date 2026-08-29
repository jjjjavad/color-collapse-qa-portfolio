--!strict

local Status = {}

function Status.evaluate(scan: any, config: any, state: any): any
	local counts = {
		pass = 0,
		warn = 0,
		fail = 0,
		info = 0,
		notRun = 0,
	}
	local hasRequiredFailure = false
	local hasRequiredNotRun = false

	for _, check in ipairs(scan.checks) do
		local key = string.lower(check.status == "NOT_RUN" and "notRun" or check.status)
		if key == "not_run" then
			key = "notRun"
		end
		if counts[key] ~= nil then
			counts[key] += 1
		end
		if check.required and check.status == "FAIL" then
			hasRequiredFailure = true
		end
	end

	for _, gate in ipairs(config.manualGates) do
		local gateState = state.gates[gate.id]
		local gateStatus = gateState ~= nil and gateState.status or "NOT_RUN"
		if gateStatus == "PASS" then
			counts.pass += 1
		elseif gateStatus == "FAIL" then
			counts.fail += 1
			if gate.required then
				hasRequiredFailure = true
			end
		else
			counts.notRun += 1
			if gate.required then
				hasRequiredNotRun = true
			end
		end
	end

	local releaseStatus = "READY"
	if hasRequiredFailure then
		releaseStatus = "NO-GO"
	elseif hasRequiredNotRun then
		releaseStatus = "HOLD"
	end

	return {
		status = releaseStatus,
		counts = counts,
	}
end

return Status
