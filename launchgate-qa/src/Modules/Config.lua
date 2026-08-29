--!strict

local Defaults = require(script.Parent.Defaults)

local Config = {}

local THRESHOLD_LIMIT = 1000000
local VALID_SEVERITIES = {
	blocker = true,
	major = true,
	minor = true,
	advisory = true,
}

local function deepCopy(value: any): any
	if type(value) ~= "table" then
		return value
	end

	local copy = {}
	for key, child in pairs(value) do
		copy[deepCopy(key)] = deepCopy(child)
	end
	return copy
end

local function addWarning(warnings: { string }, message: string)
	table.insert(warnings, message)
end

local function normalizeThresholds(raw: any, target: { [string]: number }, warnings: { string })
	if raw == nil then
		return
	end
	if type(raw) ~= "table" then
		addWarning(warnings, "thresholds must be a table; defaults were used")
		return
	end

	for key, defaultValue in pairs(target) do
		local candidate = raw[key]
		if candidate ~= nil then
			if type(candidate) == "number" and candidate >= 0 and candidate <= THRESHOLD_LIMIT then
				target[key] = math.floor(candidate)
			else
				addWarning(warnings, ("thresholds.%s must be a number from 0 to %d; default %d was used"):format(key, THRESHOLD_LIMIT, defaultValue))
			end
		end
	end
end

local function normalizeRequiredInstances(raw: any, warnings: { string }): { any }
	if raw == nil then
		return {}
	end
	if type(raw) ~= "table" then
		addWarning(warnings, "requiredInstances must be an array; it was ignored")
		return {}
	end

	local result = {}
	for index, item in ipairs(raw) do
		if type(item) == "table" and type(item.path) == "string" and item.path ~= "" then
			table.insert(result, {
				id = type(item.id) == "string" and item.id or ("required_instance_%d"):format(index),
				label = type(item.label) == "string" and item.label or ("Required: %s"):format(item.path),
				path = item.path,
				className = type(item.className) == "string" and item.className or nil,
				required = item.required ~= false,
			})
		else
			addWarning(warnings, ("requiredInstances[%d] needs a non-empty path; it was ignored"):format(index))
		end
	end
	return result
end

local function normalizePropertyChecks(raw: any, warnings: { string }): { any }
	if raw == nil then
		return {}
	end
	if type(raw) ~= "table" then
		addWarning(warnings, "propertyChecks must be an array; it was ignored")
		return {}
	end

	local result = {}
	for index, item in ipairs(raw) do
		local validExpectedType = type(item) == "table"
			and (type(item.expected) == "string" or type(item.expected) == "number" or type(item.expected) == "boolean")
		if type(item) == "table" and type(item.path) == "string" and item.path ~= ""
			and type(item.property) == "string" and item.property ~= "" and validExpectedType then
			table.insert(result, {
				id = type(item.id) == "string" and item.id or ("property_check_%d"):format(index),
				label = type(item.label) == "string" and item.label or ("%s.%s"):format(item.path, item.property),
				path = item.path,
				property = item.property,
				expected = item.expected,
				required = item.required ~= false,
			})
		else
			addWarning(warnings, ("propertyChecks[%d] is invalid; it was ignored"):format(index))
		end
	end
	return result
end

local function normalizeManualGates(raw: any, defaults: { any }, warnings: { string }): { any }
	if raw == nil then
		return deepCopy(defaults)
	end
	if type(raw) ~= "table" then
		addWarning(warnings, "manualGates must be an array; defaults were used")
		return deepCopy(defaults)
	end

	local result = {}
	local seen = {}
	for index, item in ipairs(raw) do
		if type(item) == "table" and type(item.id) == "string" and item.id:match("^[%w_%-]+$") and not seen[item.id] then
			local severity = type(item.severity) == "string" and string.lower(item.severity) or "major"
			if not VALID_SEVERITIES[severity] then
				severity = "major"
				addWarning(warnings, ("manualGates[%d] had an unknown severity; major was used"):format(index))
			end
			seen[item.id] = true
			table.insert(result, {
				id = item.id,
				label = type(item.label) == "string" and item.label or item.id,
				severity = severity,
				required = item.required ~= false,
			})
		else
			addWarning(warnings, ("manualGates[%d] needs a unique alphanumeric id; it was ignored"):format(index))
		end
	end

	if #result == 0 then
		addWarning(warnings, "manualGates contained no valid gates; defaults were used")
		return deepCopy(defaults)
	end
	return result
end

function Config.normalize(raw: any): (any, { string })
	local warnings = {}
	local config = deepCopy(Defaults)

	if raw ~= nil and type(raw) ~= "table" then
		addWarning(warnings, "LaunchGateConfig must return a table; defaults were used")
		return config, warnings
	end

	if raw == nil then
		return config, warnings
	end

	if raw.schemaVersion ~= nil and raw.schemaVersion ~= Defaults.schemaVersion then
		addWarning(warnings, ("Unsupported schemaVersion %s; compatible fields were loaded as version %d"):format(tostring(raw.schemaVersion), Defaults.schemaVersion))
	end

	normalizeThresholds(raw.thresholds, config.thresholds, warnings)
	config.requiredInstances = normalizeRequiredInstances(raw.requiredInstances, warnings)
	config.propertyChecks = normalizePropertyChecks(raw.propertyChecks, warnings)
	config.manualGates = normalizeManualGates(raw.manualGates, Defaults.manualGates, warnings)
	return config, warnings
end

function Config.load(replicatedStorage: Instance): (any, { string })
	local configModule = replicatedStorage:FindFirstChild("LaunchGateConfig")
	if configModule == nil then
		return Config.normalize(nil)
	end
	if not configModule:IsA("ModuleScript") then
		local config, warnings = Config.normalize(nil)
		table.insert(warnings, "ReplicatedStorage.LaunchGateConfig exists but is not a ModuleScript; defaults were used")
		return config, warnings
	end

	local ok, raw = pcall(require, configModule)
	if not ok then
		local config, warnings = Config.normalize(nil)
		table.insert(warnings, "LaunchGateConfig failed to load: " .. tostring(raw))
		return config, warnings
	end
	return Config.normalize(raw)
end

return Config
