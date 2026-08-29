--!strict

return function(t: any)
	local Status = require(game:GetService("ServerStorage").UnitTest.Subjects.Status)
	local expect = t.expect

	local config = {
		manualGates = {
			{ id = "security", required = true },
			{ id = "optional", required = false },
		},
	}
	local cleanScan = {
		checks = {
			{ status = "PASS", required = true },
			{ status = "WARN", required = false },
		},
	}

	-- Required gates that have not run must block READY without claiming a failure.
	t.test("holds release when a required gate is not run", function()
		local state = { gates = { security = { status = "NOT_RUN" }, optional = { status = "PASS" } } }
		local result = Status.evaluate(cleanScan, config, state)
		expect.equal(result.status, "HOLD")
	end)

	-- All required evidence passing permits READY even when an advisory warning exists.
	t.test("reports ready when required evidence passes", function()
		local state = { gates = { security = { status = "PASS" }, optional = { status = "NOT_RUN" } } }
		local result = Status.evaluate(cleanScan, config, state)
		expect.equal(result.status, "READY")
	end)

	-- A required automated failure takes precedence over incomplete manual work.
	t.test("reports no-go for a required automated failure", function()
		local scan = { checks = { { status = "FAIL", required = true } } }
		local state = { gates = { security = { status = "NOT_RUN" }, optional = { status = "PASS" } } }
		local result = Status.evaluate(scan, config, state)
		expect.equal(result.status, "NO-GO")
	end)

	-- A required manual failure produces NO-GO.
	t.test("reports no-go for a required manual failure", function()
		local state = { gates = { security = { status = "FAIL" }, optional = { status = "PASS" } } }
		local result = Status.evaluate(cleanScan, config, state)
		expect.equal(result.status, "NO-GO")
	end)
end
