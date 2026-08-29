--!strict

local UI = {}
UI.__index = UI

local COLORS = {
	background = Color3.fromRGB(24, 27, 34),
	panel = Color3.fromRGB(33, 37, 46),
	panelRaised = Color3.fromRGB(43, 48, 59),
	border = Color3.fromRGB(67, 74, 89),
	text = Color3.fromRGB(238, 241, 247),
	muted = Color3.fromRGB(165, 173, 190),
	accent = Color3.fromRGB(82, 156, 255),
	pass = Color3.fromRGB(65, 190, 116),
	warn = Color3.fromRGB(232, 176, 64),
	fail = Color3.fromRGB(232, 82, 91),
	info = Color3.fromRGB(104, 171, 255),
}

local function addCorner(parent: Instance, radius: number?)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or 6)
	corner.Parent = parent
end

local function addStroke(parent: Instance, color: Color3?)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color or COLORS.border
	stroke.Thickness = 1
	stroke.Parent = parent
end

local function createLabel(parent: Instance, text: string, size: UDim2, bold: boolean?): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = size
	label.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
	label.Text = text
	label.TextColor3 = COLORS.text
	label.TextSize = 13
	label.TextWrapped = true
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextYAlignment = Enum.TextYAlignment.Center
	label.Parent = parent
	return label
end

local function createButton(parent: Instance, text: string, size: UDim2, color: Color3?): TextButton
	local button = Instance.new("TextButton")
	button.AutoButtonColor = true
	button.BackgroundColor3 = color or COLORS.panelRaised
	button.Size = size
	button.Font = Enum.Font.GothamBold
	button.Text = text
	button.TextColor3 = COLORS.text
	button.TextSize = 12
	button.Parent = parent
	addCorner(button, 6)
	addStroke(button)
	return button
end

local function statusColor(status: string): Color3
	if status == "PASS" or status == "READY" then
		return COLORS.pass
	elseif status == "FAIL" or status == "NO-GO" then
		return COLORS.fail
	elseif status == "WARN" or status == "HOLD" or status == "NOT_RUN" then
		return COLORS.warn
	end
	return COLORS.info
end

local function clearGenerated(parent: Instance)
	for _, child in ipairs(parent:GetChildren()) do
		if child:GetAttribute("LaunchGateGenerated") then
			child:Destroy()
		end
	end
end

local function createScrollingPage(parent: Instance): ScrollingFrame
	local page = Instance.new("ScrollingFrame")
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.Size = UDim2.fromScale(1, 1)
	page.CanvasSize = UDim2.fromOffset(0, 0)
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.ScrollBarThickness = 5
	page.ScrollBarImageColor3 = COLORS.border
	page.Visible = false
	page.Parent = parent

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 10)
	padding.PaddingBottom = UDim.new(0, 10)
	padding.PaddingLeft = UDim.new(0, 10)
	padding.PaddingRight = UDim.new(0, 10)
	padding.Parent = page

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = page
	return page
end

function UI.new(widget: DockWidgetPluginGui, callbacks: any): any
	local self = setmetatable({}, UI)
	self.callbacks = callbacks
	self.pages = {}
	self.tabButtons = {}

	local root = Instance.new("Frame")
	root.Name = "LaunchGateRoot"
	root.BackgroundColor3 = COLORS.background
	root.BorderSizePixel = 0
	root.Size = UDim2.fromScale(1, 1)
	root.Parent = widget

	local header = Instance.new("Frame")
	header.BackgroundColor3 = COLORS.panel
	header.BorderSizePixel = 0
	header.Size = UDim2.new(1, 0, 0, 58)
	header.Parent = root

	local title = createLabel(header, "LaunchGate QA", UDim2.new(1, -128, 0, 26), true)
	title.Position = UDim2.fromOffset(12, 7)
	title.TextSize = 16

	local subtitle = createLabel(header, "Release readiness without false confidence", UDim2.new(1, -128, 0, 18), false)
	subtitle.Position = UDim2.fromOffset(12, 32)
	subtitle.TextColor3 = COLORS.muted
	subtitle.TextSize = 11

	self.statusBadge = createLabel(header, "NOT SCANNED", UDim2.fromOffset(108, 30), true)
	self.statusBadge.AnchorPoint = Vector2.new(1, 0.5)
	self.statusBadge.Position = UDim2.new(1, -10, 0.5, 0)
	self.statusBadge.BackgroundColor3 = COLORS.panelRaised
	self.statusBadge.BackgroundTransparency = 0
	self.statusBadge.TextXAlignment = Enum.TextXAlignment.Center
	self.statusBadge.TextSize = 11
	addCorner(self.statusBadge, 6)

	local tabs = Instance.new("Frame")
	tabs.BackgroundColor3 = COLORS.panel
	tabs.BorderSizePixel = 0
	tabs.Position = UDim2.fromOffset(0, 58)
	tabs.Size = UDim2.new(1, 0, 0, 38)
	tabs.Parent = root

	local tabLayout = Instance.new("UIListLayout")
	tabLayout.FillDirection = Enum.FillDirection.Horizontal
	tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	tabLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	tabLayout.Padding = UDim.new(0, 4)
	tabLayout.Parent = tabs

	local content = Instance.new("Frame")
	content.BackgroundTransparency = 1
	content.Position = UDim2.fromOffset(0, 96)
	content.Size = UDim2.new(1, 0, 1, -96)
	content.Parent = root

	local tabNames = { "Scan", "Checks", "Gates", "Report" }
	for _, name in ipairs(tabNames) do
		local button = createButton(tabs, name, UDim2.new(0.24, -4, 0, 28))
		self.tabButtons[name] = button
		button.Activated:Connect(function()
			self:showPage(name)
		end)
	end

	self.pages.Scan = createScrollingPage(content)
	self.pages.Checks = createScrollingPage(content)
	self.pages.Gates = createScrollingPage(content)
	self.pages.Report = createScrollingPage(content)

	local intro = createLabel(self.pages.Scan, "Run a read-only scan, then complete every required manual gate before release.", UDim2.new(1, 0, 0, 48), false)
	intro.LayoutOrder = 1
	intro.TextColor3 = COLORS.muted

	self.runButton = createButton(self.pages.Scan, "Run read-only scan", UDim2.new(1, 0, 0, 38), COLORS.accent)
	self.runButton.LayoutOrder = 2
	self.runButton.Activated:Connect(function()
		self.callbacks.onScan()
	end)

	self.progressLabel = createLabel(self.pages.Scan, "No scan has been run.", UDim2.new(1, 0, 0, 34), false)
	self.progressLabel.LayoutOrder = 3
	self.progressLabel.TextColor3 = COLORS.muted

	self.summaryCard = Instance.new("Frame")
	self.summaryCard.BackgroundColor3 = COLORS.panel
	self.summaryCard.Size = UDim2.new(1, 0, 0, 112)
	self.summaryCard.LayoutOrder = 4
	self.summaryCard.Parent = self.pages.Scan
	addCorner(self.summaryCard, 7)
	addStroke(self.summaryCard)

	self.summaryText = createLabel(self.summaryCard, "Automated checks and manual gate counts will appear here.", UDim2.new(1, -20, 1, -20), false)
	self.summaryText.Position = UDim2.fromOffset(10, 10)
	self.summaryText.TextYAlignment = Enum.TextYAlignment.Top

	self.checksEmpty = createLabel(self.pages.Checks, "Run a scan to populate automated checks.", UDim2.new(1, 0, 0, 42), false)
	self.checksEmpty.TextColor3 = COLORS.muted

	self.reportBox = Instance.new("TextBox")
	self.reportBox.BackgroundColor3 = COLORS.panel
	self.reportBox.ClearTextOnFocus = false
	self.reportBox.Font = Enum.Font.Code
	self.reportBox.MultiLine = true
	self.reportBox.PlaceholderText = "Run a scan to generate a report."
	self.reportBox.Size = UDim2.new(1, 0, 0, 420)
	self.reportBox.Text = ""
	self.reportBox.TextColor3 = COLORS.text
	self.reportBox.TextEditable = false
	self.reportBox.TextSize = 12
	self.reportBox.TextWrapped = false
	self.reportBox.TextXAlignment = Enum.TextXAlignment.Left
	self.reportBox.TextYAlignment = Enum.TextYAlignment.Top
	self.reportBox.Parent = self.pages.Report
	addCorner(self.reportBox, 6)
	addStroke(self.reportBox)

	self.exportButton = createButton(self.pages.Report, "Export report to ServerStorage", UDim2.new(1, 0, 0, 38), COLORS.accent)
	self.exportButton.LayoutOrder = 2
	self.exportButton.Activated:Connect(function()
		self.callbacks.onExport()
	end)

	self.reportNotice = createLabel(self.pages.Report, "Export is explicit and creates a StringValue that can be undone.", UDim2.new(1, 0, 0, 38), false)
	self.reportNotice.LayoutOrder = 3
	self.reportNotice.TextColor3 = COLORS.muted
	self.reportNotice.TextSize = 11

	self:showPage("Scan")
	return self
end

function UI:showPage(name: string)
	for pageName, page in pairs(self.pages) do
		page.Visible = pageName == name
		self.tabButtons[pageName].BackgroundColor3 = pageName == name and COLORS.accent or COLORS.panelRaised
	end
end

function UI:setBusy(busy: boolean, message: string?)
	self.runButton.Active = not busy
	self.runButton.AutoButtonColor = not busy
	self.runButton.Text = busy and "Scanning…" or "Run read-only scan"
	if message ~= nil then
		self.progressLabel.Text = message
	end
end

function UI:setStatus(status: string)
	self.statusBadge.Text = status
	self.statusBadge.BackgroundColor3 = statusColor(status)
end

function UI:renderChecks(scan: any)
	clearGenerated(self.pages.Checks)
	self.checksEmpty.Visible = #scan.checks == 0
	for index, check in ipairs(scan.checks) do
		local card = Instance.new("Frame")
		card.Name = "Check_" .. check.id
		card.BackgroundColor3 = COLORS.panel
		card.Size = UDim2.new(1, 0, 0, 82)
		card.LayoutOrder = index + 1
		card:SetAttribute("LaunchGateGenerated", true)
		card.Parent = self.pages.Checks
		addCorner(card, 7)
		addStroke(card, statusColor(check.status))

		local badge = createLabel(card, check.status, UDim2.fromOffset(72, 24), true)
		badge.Position = UDim2.fromOffset(9, 9)
		badge.BackgroundColor3 = statusColor(check.status)
		badge.BackgroundTransparency = 0
		badge.TextXAlignment = Enum.TextXAlignment.Center
		badge.TextSize = 10
		addCorner(badge, 5)

		local label = createLabel(card, check.label, UDim2.new(1, -100, 0, 24), true)
		label.Position = UDim2.fromOffset(90, 9)

		local detail = createLabel(card, check.message, UDim2.new(1, -18, 0, 38), false)
		detail.Position = UDim2.fromOffset(9, 38)
		detail.TextColor3 = COLORS.muted
		detail.TextSize = 11
		detail.TextYAlignment = Enum.TextYAlignment.Top
	end
end

function UI:renderGates(config: any, state: any)
	clearGenerated(self.pages.Gates)
	for index, gate in ipairs(config.manualGates) do
		local gateState = state.gates[gate.id] or { status = "NOT_RUN", note = "" }
		local card = Instance.new("Frame")
		card.Name = "Gate_" .. gate.id
		card.BackgroundColor3 = COLORS.panel
		card.Size = UDim2.new(1, 0, 0, 116)
		card.LayoutOrder = index
		card:SetAttribute("LaunchGateGenerated", true)
		card.Parent = self.pages.Gates
		addCorner(card, 7)
		addStroke(card)

		local title = createLabel(card, gate.label, UDim2.new(1, -120, 0, 28), true)
		title.Position = UDim2.fromOffset(10, 7)
		local meta = createLabel(card, ("%s · %s"):format(gate.severity, gate.required and "required" or "optional"), UDim2.new(1, -20, 0, 20), false)
		meta.Position = UDim2.fromOffset(10, 33)
		meta.TextColor3 = COLORS.muted
		meta.TextSize = 10

		local statusButton = createButton(card, gateState.status, UDim2.fromOffset(102, 30), statusColor(gateState.status))
		statusButton.AnchorPoint = Vector2.new(1, 0)
		statusButton.Position = UDim2.new(1, -9, 0, 9)

		local note = Instance.new("TextBox")
		note.BackgroundColor3 = COLORS.panelRaised
		note.ClearTextOnFocus = false
		note.Font = Enum.Font.Gotham
		note.PlaceholderText = "Evidence note (single line)"
		note.Position = UDim2.fromOffset(9, 67)
		note.Size = UDim2.new(1, -18, 0, 36)
		note.Text = gateState.note
		note.TextColor3 = COLORS.text
		note.TextSize = 11
		note.TextXAlignment = Enum.TextXAlignment.Left
		note.Parent = card
		addCorner(note, 5)
		addStroke(note)

		local function save(status: string)
			self.callbacks.onGateChange(gate.id, status, note.Text)
		end

		statusButton.Activated:Connect(function()
			local nextStatus = statusButton.Text == "NOT_RUN" and "PASS" or (statusButton.Text == "PASS" and "FAIL" or "NOT_RUN")
			statusButton.Text = nextStatus
			statusButton.BackgroundColor3 = statusColor(nextStatus)
			save(nextStatus)
		end)
		note.FocusLost:Connect(function()
			save(statusButton.Text)
		end)
	end
end

function UI:setData(config: any, state: any, scan: any, evaluation: any, report: string, warnings: { string })
	self:setStatus(evaluation.status)
	self:renderChecks(scan)
	self:renderGates(config, state)
	self.reportBox.Text = report
	self.progressLabel.Text = ("Scan completed at %s"):format(scan.generatedAt)
	self.summaryText.Text = ("Release status: %s\nAutomated: %d pass, %d warn, %d fail, %d info\nManual gates not run: %d\nConfiguration warnings: %d"):format(
		evaluation.status,
		evaluation.counts.pass,
		evaluation.counts.warn,
		evaluation.counts.fail,
		evaluation.counts.info,
		evaluation.counts.notRun,
		#warnings
	)
end

return UI
