--!strict

assert(plugin ~= nil, "LaunchGate QA must run as a Roblox Studio plugin")

local ChangeHistoryService = game:GetService("ChangeHistoryService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Modules = script.Parent.Modules
local Config = require(Modules.Config)
local Persistence = require(Modules.Persistence)
local Report = require(Modules.Report)
local Scanner = require(Modules.Scanner)
local Status = require(Modules.Status)
local UI = require(Modules.UI)

local PLUGIN_VERSION = "1.0.0"
local pluginRef: Plugin = plugin

print(("[LaunchGate QA] Loaded v%s"):format(PLUGIN_VERSION))

local toolbar = pluginRef:CreateToolbar("LaunchGate QA")
local toolbarButton = toolbar:CreateButton(
	"LaunchGateOpen",
	"Open LaunchGate QA release readiness",
	"",
	"LaunchGate"
)
toolbarButton.ClickableWhenViewportHidden = true

local widgetInfo = DockWidgetPluginGuiInfo.new(
	Enum.InitialDockState.Right,
	false,
	false,
	430,
	620,
	340,
	420
)

local widget = pluginRef:CreateDockWidgetPluginGuiAsync("LaunchGateQAWidget_v1", widgetInfo)
widget.Title = "LaunchGate QA"
widget.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local currentConfig: any
local currentConfigWarnings: { string } = {}
local currentState: any
local currentScan: any = nil
local currentEvaluation: any = nil
local currentReport = ""
local controller: any

local function loadContext()
	currentConfig, currentConfigWarnings = Config.load(ReplicatedStorage)
	currentState = Persistence.load(pluginRef, game, currentConfig)
end

local function refreshDerived()
	if currentScan == nil then
		return
	end
	currentEvaluation = Status.evaluate(currentScan, currentConfig, currentState)
	currentReport = Report.build(currentScan, currentConfig, currentState, currentEvaluation, currentConfigWarnings)
	controller:setData(currentConfig, currentState, currentScan, currentEvaluation, currentReport, currentConfigWarnings)
end

local function runScan()
	controller:setBusy(true, "Scanning the current place…")
	task.defer(function()
		loadContext()
		local ok, result = pcall(function()
			return Scanner.scan(game, currentConfig, function(done: number, total: number)
				controller:setBusy(true, ("Scanning instances… %d / %d"):format(done, total))
				task.wait()
			end)
		end)
		if not ok then
			controller:setBusy(false, "Scan failed safely: " .. tostring(result))
			warn("[LaunchGate QA] Scan failed", result)
			return
		end
		currentScan = result
		refreshDerived()
		controller:setBusy(false)
	end)
end

local function updateGate(gateId: string, gateStatus: string, note: string)
	currentState = Persistence.updateGate(currentState, gateId, gateStatus, note)
	local saved, saveError = Persistence.save(pluginRef, game, currentState)
	if not saved then
		warn("[LaunchGate QA] State was not persisted", saveError)
	end
	refreshDerived()
end

local function exportReport()
	if currentReport == "" then
		controller:setBusy(false, "Run a scan before exporting a report.")
		return
	end

	ChangeHistoryService:SetWaypoint("Before LaunchGate report export")
	local reportsFolder = ServerStorage:FindFirstChild("LaunchGateReports")
	if reportsFolder == nil then
		reportsFolder = Instance.new("Folder")
		reportsFolder.Name = "LaunchGateReports"
		reportsFolder.Parent = ServerStorage
	end

	local reportValue = Instance.new("StringValue")
	reportValue.Name = "Report_" .. os.date("!%Y%m%d_%H%M%S")
	reportValue.Value = currentReport
	reportValue:SetAttribute("LaunchGateVersion", PLUGIN_VERSION)
	reportValue:SetAttribute("ReleaseStatus", currentEvaluation.status)
	reportValue.Parent = reportsFolder
	ChangeHistoryService:SetWaypoint("Export LaunchGate report")
	controller:setBusy(false, "Report exported to ServerStorage.LaunchGateReports.")
end

loadContext()
controller = UI.new(widget, {
	onScan = runScan,
	onGateChange = updateGate,
	onExport = exportReport,
})
controller:renderGates(currentConfig, currentState)

toolbarButton.Click:Connect(function()
	widget.Enabled = not widget.Enabled
end)

widget:GetPropertyChangedSignal("Enabled"):Connect(function()
	toolbarButton:SetActive(widget.Enabled)
end)

widget:BindToClose(function()
	widget.Enabled = false
end)

pluginRef.Unloading:Connect(function()
	if currentState ~= nil then
		Persistence.save(pluginRef, game, currentState)
	end
end)
