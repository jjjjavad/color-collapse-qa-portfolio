--!strict

local Persistence = {}

local VALID_STATUSES = {
	NOT_RUN = true,
	PASS = true,
	FAIL = true,
}

local function sanitizeNote(value: any): string
	local note = type(value) == "string" and value or ""
	note = note:gsub("\\", "/"):gsub("[\r\n]", " "):gsub('"', "'")
	if #note > 300 then
		note = string.sub(note, 1, 300)
	end
	return note
end

local function keyFor(dataModel: DataModel): string
	local gameId = dataModel.GameId > 0 and tostring(dataModel.GameId) or "local"
	local placeId = dataModel.PlaceId > 0 and tostring(dataModel.PlaceId) or "file"
	return ("LaunchGateState_%s_%s"):format(gameId, placeId)
end

local function normalizeState(raw: any, config: any): any
	local state = {
		schemaVersion = 1,
		gates = {},
	}
	for _, gate in ipairs(config.manualGates) do
		local rawGate = type(raw) == "table" and type(raw.gates) == "table" and raw.gates[gate.id] or nil
		local status = type(rawGate) == "table" and rawGate.status or "NOT_RUN"
		if not VALID_STATUSES[status] then
			status = "NOT_RUN"
		end
		state.gates[gate.id] = {
			status = status,
			note = sanitizeNote(type(rawGate) == "table" and rawGate.note or ""),
			updatedAt = type(rawGate) == "table" and tonumber(rawGate.updatedAt) or nil,
		}
	end
	return state
end

function Persistence.load(pluginRef: Plugin, dataModel: DataModel, config: any): any
	local ok, raw = pcall(function()
		return pluginRef:GetSetting(keyFor(dataModel))
	end)
	return normalizeState(ok and raw or nil, config)
end

function Persistence.save(pluginRef: Plugin, dataModel: DataModel, state: any): (boolean, string?)
	local key = keyFor(dataModel)
	local ok, message = pcall(function()
		pluginRef:SetSetting(key, state)
	end)
	if not ok then
		return false, tostring(message)
	end
	return true, nil
end

function Persistence.updateGate(state: any, gateId: string, status: string, note: string): any
	if not VALID_STATUSES[status] then
		status = "NOT_RUN"
	end
	state.gates[gateId] = {
		status = status,
		note = sanitizeNote(note),
		updatedAt = os.time(),
	}
	return state
end

return Persistence
