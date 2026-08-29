--!strict

return function(t: any)
	local Persistence = require(game:GetService("ServerStorage").UnitTest.Subjects.Persistence)
	local expect = t.expect

	-- Gate updates preserve a valid state and sanitize settings-hostile text.
	t.test("sanitizes persisted evidence notes", function()
		local state = { gates = {} }
		Persistence.updateGate(state, "security", "PASS", "line one\\path\nline two \"quoted\"")
		expect.equal(state.gates.security.status, "PASS")
		expect.falsy(string.find(state.gates.security.note, "\\", 1, true))
		expect.falsy(string.find(state.gates.security.note, "\n", 1, true))
	end)

	-- Unknown statuses cannot be persisted as an accidental pass.
	t.test("coerces unknown status to not-run", function()
		local state = { gates = {} }
		Persistence.updateGate(state, "security", "MAYBE", "")
		expect.equal(state.gates.security.status, "NOT_RUN")
	end)

	-- Evidence notes are bounded to keep plugin settings compact.
	t.test("limits evidence note length", function()
		local state = { gates = {} }
		Persistence.updateGate(state, "security", "PASS", string.rep("x", 600))
		expect.equal(#state.gates.security.note, 300)
	end)
end
