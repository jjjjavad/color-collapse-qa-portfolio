--!strict

return function(t: any)
	local ServerStorage = game:GetService("ServerStorage")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local Config = require(ServerStorage.UnitTest.Subjects.Config)
	local Scanner = require(ServerStorage.UnitTest.Subjects.Scanner)
	local expect = t.expect

	local function findCheck(scan: any, id: string): any
		for _, check in ipairs(scan.checks) do
			if check.id == id then
				return check
			end
		end
		return nil
	end

	-- A required path with the expected class passes against the live DataModel.
	t.test("passes a matching required-instance rule", function()
		local folder = Instance.new("Folder")
		folder.Name = "LaunchGateTestFolder"
		folder.Parent = ReplicatedStorage

		local config = Config.normalize({
			requiredInstances = {
				{ id = "test_folder", path = "ReplicatedStorage.LaunchGateTestFolder", className = "Folder", required = true },
			},
		})
		local scan = Scanner.scan(game, config)
		folder:Destroy()

		local check = findCheck(scan, "test_folder")
		expect.truthy(check)
		expect.equal(check.status, "PASS")
	end)

	-- A missing required path is a failure rather than an advisory warning.
	t.test("fails a missing required-instance rule", function()
		local config = Config.normalize({
			requiredInstances = {
				{ id = "missing", path = "ReplicatedStorage.ThisDoesNotExist", required = true },
			},
		})
		local scan = Scanner.scan(game, config)
		local check = findCheck(scan, "missing")
		expect.equal(check.status, "FAIL")
		expect.truthy(check.required)
	end)

	-- Primitive property rules compare the configured expected value.
	t.test("evaluates a primitive property rule", function()
		local folder = Instance.new("Folder")
		folder.Name = "LaunchGatePropertyFolder"
		folder.Archivable = false
		folder.Parent = ReplicatedStorage

		local config = Config.normalize({
			propertyChecks = {
				{ id = "archivable", path = "ReplicatedStorage.LaunchGatePropertyFolder", property = "Archivable", expected = false, required = true },
			},
		})
		local scan = Scanner.scan(game, config)
		folder:Destroy()
		expect.equal(findCheck(scan, "archivable").status, "PASS")
	end)
end
