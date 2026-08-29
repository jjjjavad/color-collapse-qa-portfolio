--!strict

-- Built-in unit-test runner for LaunchGate QA Studio contract tests.
local ServerStorage = game:GetService("ServerStorage")

local function formatValue(value: any): string
	if type(value) == "string" then
		return string.format("%q", value)
	end
	return tostring(value)
end

local expect = {}

function expect.equal(actual: any, expected: any)
	if actual ~= expected then
		error(("expected %s, got %s"):format(formatValue(expected), formatValue(actual)), 2)
	end
end

function expect.truthy(value: any)
	if not value then
		error(("expected truthy, got %s"):format(formatValue(value)), 2)
	end
end

function expect.falsy(value: any)
	if value then
		error(("expected falsy, got %s"):format(formatValue(value)), 2)
	end
end

local function runOne(callback: () -> (), timeout: number): (string, number, string?)
	local done = false
	local ok = false
	local failure: any = nil
	local started = os.clock()
	task.spawn(function()
		ok, failure = pcall(callback)
		done = true
	end)

	while not done and os.clock() - started < timeout do
		task.wait()
	end
	local elapsed = os.clock() - started
	if not done then
		return "timeout", elapsed, ("exceeded %.1fs"):format(timeout)
	elseif ok then
		return "pass", elapsed, nil
	end
	return "fail", elapsed, tostring(failure)
end

return function(filter: string?, timeout: number?): any
	local perTestTimeout = timeout or 5
	local totals = { run = 0, passed = 0, failed = 0 }
	local sessionStart = os.clock()

	for _, caseModule in ipairs(ServerStorage.UnitTest.Cases:GetChildren()) do
		if caseModule:IsA("ModuleScript") and (filter == nil or string.find(caseModule.Name, filter, 1, true)) then
			local required, register = pcall(require, caseModule)
			if not required or type(register) ~= "function" then
				totals.run += 1
				totals.failed += 1
				warn(("[FAIL] %s | case did not return a function: %s"):format(caseModule.Name, tostring(register)))
			else
				local context = { expect = expect }
				function context.test(name: string, callback: () -> ())
					totals.run += 1
					local status, elapsed, message = runOne(callback, perTestTimeout)
					if status == "pass" then
						totals.passed += 1
						print(("[PASS] %s > %s (%.3fs)"):format(caseModule.Name, name, elapsed))
					else
						totals.failed += 1
						warn(("[%s] %s > %s (%.3fs) | %s"):format(string.upper(status), caseModule.Name, name, elapsed, message))
					end
				end

				local built, buildError = pcall(register, context)
				if not built then
					totals.run += 1
					totals.failed += 1
					warn(("[FAIL] %s | error while building cases: %s"):format(caseModule.Name, tostring(buildError)))
				end
			end
		end
	end

	print(("[SUMMARY] %d run, %d passed, %d failed, %.3fs"):format(totals.run, totals.passed, totals.failed, os.clock() - sessionStart))
	return totals
end
