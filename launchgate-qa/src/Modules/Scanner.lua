--!strict

local Scanner = {}

local function addCheck(checks: { any }, id: string, label: string, status: string, message: string, required: boolean?)
	table.insert(checks, {
		id = id,
		label = label,
		status = status,
		message = message,
		required = required == true,
	})
end

local function findByPath(dataModel: DataModel, rawPath: string): Instance?
	local path = rawPath:gsub("^game%.", ""):gsub("^Game%.", "")
	local current: Instance = dataModel
	for segment in path:gmatch("[^%.]+") do
		local nextInstance: Instance? = nil
		if current == dataModel then
			local ok, service = pcall(function()
				return dataModel:GetService(segment)
			end)
			if ok then
				nextInstance = service
			else
				nextInstance = current:FindFirstChild(segment)
			end
		else
			nextInstance = current:FindFirstChild(segment)
		end
		if nextInstance == nil then
			return nil
		end
		current = nextInstance
	end
	return current
end

local function isCharacterOrTool(instance: Instance): boolean
	local current = instance.Parent
	while current ~= nil and current ~= game.Workspace do
		if current:IsA("Tool") then
			return true
		end
		if current:IsA("Model") and current:FindFirstChildOfClass("Humanoid") ~= nil then
			return true
		end
		current = current.Parent
	end
	return false
end

local function thresholdCheck(checks: { any }, id: string, label: string, value: number, limit: number)
	if value > limit then
		addCheck(checks, id, label, "WARN", ("%d exceeds configured advisory limit %d"):format(value, limit), false)
	else
		addCheck(checks, id, label, "PASS", ("%d of %d advisory limit"):format(value, limit), false)
	end
end

function Scanner.scan(dataModel: DataModel, config: any, yieldCallback: ((number, number) -> ())?): any
	local checks = {}
	local stats = {
		instances = 0,
		disabledScripts = 0,
		unanchoredParts = 0,
		particleEmitters = 0,
		activeSounds = 0,
		activeLights = 0,
		remotes = 0,
	}
	local disabledSamples = {}

	local published = dataModel.PlaceId > 0 and dataModel.GameId > 0
	addCheck(
		checks,
		"place_published",
		"Published place identity",
		published and "PASS" or "FAIL",
		published and ("PlaceId %d / GameId %d"):format(dataModel.PlaceId, dataModel.GameId) or "This file is not associated with a published place",
		true
	)

	local descendants = dataModel:GetDescendants()
	stats.instances = #descendants
	for index, instance in ipairs(descendants) do
		if instance:IsA("BaseScript") and instance.Disabled then
			stats.disabledScripts += 1
			if #disabledSamples < 5 then
				table.insert(disabledSamples, instance:GetFullName())
			end
		elseif instance:IsA("BasePart") and not instance.Anchored and instance:IsDescendantOf(dataModel.Workspace) and not isCharacterOrTool(instance) then
			stats.unanchoredParts += 1
		elseif instance:IsA("ParticleEmitter") and instance.Enabled then
			stats.particleEmitters += 1
		elseif instance:IsA("Sound") and instance.Playing then
			stats.activeSounds += 1
		elseif instance:IsA("Light") and instance.Enabled then
			stats.activeLights += 1
		elseif instance:IsA("RemoteEvent") or instance:IsA("RemoteFunction") then
			stats.remotes += 1
		end

		if yieldCallback ~= nil and index % 1000 == 0 then
			yieldCallback(index, #descendants)
		end
	end

	if stats.disabledScripts > 0 then
		local sampleText = #disabledSamples > 0 and (" Examples: " .. table.concat(disabledSamples, "; ")) or ""
		addCheck(checks, "disabled_scripts", "Disabled scripts", "WARN", ("Found %d disabled scripts.%s"):format(stats.disabledScripts, sampleText), false)
	else
		addCheck(checks, "disabled_scripts", "Disabled scripts", "PASS", "No disabled scripts found", false)
	end

	addCheck(checks, "remote_inventory", "Remote inventory", "INFO", ("Found %d RemoteEvent/RemoteFunction instances; complete the manual security gate"):format(stats.remotes), false)
	thresholdCheck(checks, "instance_budget", "Scene instance budget", stats.instances, config.thresholds.maxInstances)
	thresholdCheck(checks, "unanchored_budget", "Unanchored workspace parts", stats.unanchoredParts, config.thresholds.maxUnanchoredParts)
	thresholdCheck(checks, "particle_budget", "Enabled particle emitters", stats.particleEmitters, config.thresholds.maxParticleEmitters)
	thresholdCheck(checks, "sound_budget", "Playing sounds", stats.activeSounds, config.thresholds.maxActiveSounds)

	for _, rule in ipairs(config.requiredInstances) do
		local instance = findByPath(dataModel, rule.path)
		if instance == nil then
			addCheck(checks, rule.id, rule.label, rule.required and "FAIL" or "WARN", ("Missing %s"):format(rule.path), rule.required)
		elseif rule.className ~= nil and not instance:IsA(rule.className) then
			addCheck(checks, rule.id, rule.label, rule.required and "FAIL" or "WARN", ("%s is %s, expected %s"):format(rule.path, instance.ClassName, rule.className), rule.required)
		else
			addCheck(checks, rule.id, rule.label, "PASS", ("Found %s (%s)"):format(rule.path, instance.ClassName), rule.required)
		end
	end

	for _, rule in ipairs(config.propertyChecks) do
		local instance = findByPath(dataModel, rule.path)
		if instance == nil then
			addCheck(checks, rule.id, rule.label, rule.required and "FAIL" or "WARN", ("Missing %s"):format(rule.path), rule.required)
		else
			local ok, actual = pcall(function()
				return (instance :: any)[rule.property]
			end)
			if not ok then
				addCheck(checks, rule.id, rule.label, rule.required and "FAIL" or "WARN", ("%s has no readable property %s"):format(rule.path, rule.property), rule.required)
			elseif actual ~= rule.expected then
				addCheck(checks, rule.id, rule.label, rule.required and "FAIL" or "WARN", ("Expected %s, found %s"):format(tostring(rule.expected), tostring(actual)), rule.required)
			else
				addCheck(checks, rule.id, rule.label, "PASS", ("%s.%s = %s"):format(rule.path, rule.property, tostring(actual)), rule.required)
			end
		end
	end

	return {
		generatedAt = os.date("!%Y-%m-%dT%H:%M:%SZ"),
		checks = checks,
		stats = stats,
	}
end

return Scanner
