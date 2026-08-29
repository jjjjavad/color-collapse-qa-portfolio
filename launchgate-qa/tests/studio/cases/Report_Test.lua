--!strict

return function(t: any)
	local Report = require(game:GetService("ServerStorage").UnitTest.Subjects.Report)
	local expect = t.expect

	-- Reports include the release decision, evidence state, and non-warranty boundary.
	t.test("renders release evidence and disclaimer", function()
		local scan = {
			generatedAt = "2026-01-01T00:00:00Z",
			checks = { { status = "FAIL", required = true, label = "Published", message = "missing" } },
			stats = { instances = 10 },
		}
		local config = { manualGates = { { id = "security", label = "Security", severity = "blocker", required = true } } }
		local state = { gates = { security = { status = "NOT_RUN", note = "Needs review" } } }
		local evaluation = { status = "NO-GO" }
		local report = Report.build(scan, config, state, evaluation, { "Example warning" })

		expect.truthy(string.find(report, "Release status: NO-GO", 1, true))
		expect.truthy(string.find(report, "[NOT_RUN] [REQUIRED] Security", 1, true))
		expect.truthy(string.find(report, "A READY result means configured checks passed", 1, true))
		expect.truthy(string.find(report, "Example warning", 1, true))
	end)
end
