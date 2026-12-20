--[[
	Window extras: tooltip, watermark, keybind list, mobile toggle button,
	floating panels and modal dialogs.

	Window:SetWatermarkVisible(bool), Window:SetWatermarkText(text)
	Window:SetKeybindListVisible(bool)

	local Features = Window:AddPanel({
		Title = "Features", Icon = "list-checks",
		Position = UDim2.fromOffset(20, 200), Width = 210,
		Closable = true, Collapsed = false, HideWithWindow = false,
	})
	Features:AddToggle("ShowLevel", { Title = "Show Level", Default = true })   -- any element works

	Window:Dialog({
		Title = "Are you sure?", Content = "This can't be undone.",
		Buttons = { { Title = "Cancel" }, { Title = "Confirm", Style = "Primary", Callback = fn } },
	})
]]

local Library = require("Library")
local Services = require("Services")
local Theme = require("Theme")
local Style = require("Style")
local Util = require("Util")
local Icons = require("Icons")
local Classes = require("Classes")

local Create, Text, Tween = Util.Create, Util.Text, Util.Tween
local Window, Panel = Classes.Window, Classes.Panel
local UserInputService = Services.UserInputService
local RunService = Services.RunService

local function AddScale(window, frame)
	local uiScale = Create("UIScale", { Scale = window._scale or 1, Parent = frame })
	table.insert(window._scales, uiScale)
	return uiScale
end

--// Tooltip -------------------------------------------------------------------------------

function Window:_BuildTooltip()
	local frame = Create("Frame", {
		Name = "Tooltip",
		Visible = false,
		Size = UDim2.new(),
		AutomaticSize = Enum.AutomaticSize.XY,
		ZIndex = 100,
		Theme = { BackgroundColor3 = "Sidebar" },
		Parent = self.Gui,
	}, { Util.Corner("Small"), Util.Stroke("Border"), Util.Padding(5, 5, 8, 8) })
	local label = Text({
		TextSize = 12,
		FontFace = Util.Fonts.Regular,
		Size = UDim2.new(),
		AutomaticSize = Enum.AutomaticSize.XY,
		ZIndex = 101,
		Theme = { TextColor3 = "SubText" },
		Parent = frame,
	})
	self._tip = { Frame = frame, Label = label }
	self:_Track(RunService.RenderStepped:Connect(Services.Guard(function()
		if frame.Visible then
			local mouse = UserInputService:GetMouseLocation()
			frame.Position = UDim2.fromOffset(mouse.X + 14, mouse.Y + 10)
		end
	end, "Tooltip")))
end

function Window:_AttachTooltip(object, text)
	-- Hover tooltips stick after a tap on touch screens, so phones skip them.
	if self.Mobile or (UserInputService.TouchEnabled and not UserInputService.MouseEnabled) then
		return
	end
	object.MouseEnter:Connect(function()
		if not self._tip then
			return
		end
		self._tipOwner = object
		self._tip.Label.Text = tostring(text)
		self._tip.Frame.Visible = true
	end)
	object.MouseLeave:Connect(function()
		if self._tip and self._tipOwner == object then
			self._tipOwner = nil
			self._tip.Frame.Visible = false
		end
	end)
end

--// Watermark -----------------------------------------------------------------------------

function Window:_BuildWatermark(option)
	-- Watermark = true | { Enabled, Text, Game = true, FPS = true, Ping = true, Time = true, TimeFormat = "%H:%M" }
	local enabled, title = false, self.Title
	local show = { Game = true, FPS = true, Ping = true, Time = true }
	local timeFormat = "%H:%M"
	if typeof(option) == "table" then
		enabled = option.Enabled ~= false
		title = option.Text or title
		timeFormat = option.TimeFormat or timeFormat
		for key in pairs(show) do
			if option[key] == false then
				show[key] = false
			end
		end
	elseif option == true then
		enabled = true
	end

	local frame = Create("Frame", {
		Name = "Watermark",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 8),
		Size = UDim2.fromOffset(0, 26),
		AutomaticSize = Enum.AutomaticSize.X,
		Visible = enabled,
		Theme = { BackgroundColor3 = "Sidebar" },
		Parent = self.Gui,
	}, { Util.Corner("Element"), Util.Stroke("Border"), Util.Padding(0, 0, 10, 10), Util.List("Horizontal", 8, "Left", "Center") })

	local order = 0
	local function Segment(text, themeKey, font, visible)
		if visible == false then
			return Text({ Text = text, Visible = false, Parent = frame })
		end
		order = order + 1
		if order > 1 then
			Create("Frame", {
				Size = UDim2.fromOffset(1, 12),
				LayoutOrder = order,
				Theme = { BackgroundColor3 = "Border" },
				Parent = frame,
			})
			order = order + 1
		end
		return Text({
			Text = text,
			TextSize = 12,
			FontFace = font or Util.Fonts.Medium,
			Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			LayoutOrder = order,
			Theme = { TextColor3 = themeKey or "SubText" },
			Parent = frame,
		})
	end

	local titleLabel = Segment(title, "Accent", Util.Fonts.SemiBold)
	local gameLabel = Segment("Roblox", nil, nil, show.Game)
	local fpsLabel = Segment("0 fps", nil, nil, show.FPS)
	local pingLabel = Segment("0 ms", nil, nil, show.Ping)
	local timeLabel = Segment(os.date(timeFormat), nil, nil, show.Time)

	task.spawn(function()
		local ok, info = pcall(Services.MarketplaceService.GetProductInfo, Services.MarketplaceService, game.PlaceId)
		if ok and typeof(info) == "table" and info.Name and gameLabel.Parent then
			local name = tostring(info.Name)
			if #name > 28 then
				name = string.sub(name, 1, 26) .. "..."
			end
			gameLabel.Text = name
		end
	end)

	Util.MakeDraggable(frame, frame)

	local frames, last = 0, os.clock()
	self:_Track(RunService.RenderStepped:Connect(Services.Guard(function()
		frames = frames + 1
		local now = os.clock()
		if now - last >= 0.5 then
			Library.FPS = math.floor(frames / (now - last) + 0.5)
			frames, last = 0, now
			if frame.Visible then
				fpsLabel.Text = Library.FPS .. " fps"
				pingLabel.Text = Util.Ping() .. " ms"
				timeLabel.Text = os.date(timeFormat)
			end
		end
	end, "Watermark")))

	self._watermark = { Frame = frame, Title = titleLabel }
end

function Window:SetWatermarkVisible(visible)
	self._watermark.Frame.Visible = visible ~= false
	return self
end

function Window:IsWatermarkVisible()
	return self._watermark.Frame.Visible
end

function Window:SetWatermarkText(text)
	self._watermark.Title.Text = text
	return self
end

--// Keybind list --------------------------------------------------------------------------

function Window:_BuildKeybindList(enabled)
	local frame = Create("Frame", {
		Name = "Keybinds",
		Position = UDim2.new(0, 16, 0.5, -80),
		Size = UDim2.fromOffset(190, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Visible = enabled,
		Theme = { BackgroundColor3 = "Sidebar" },
		Parent = self.Gui,
	}, { Util.Corner("Section"), Util.Stroke("Border"), Util.List("Vertical", 0) })
	AddScale(self, frame)

	local header = Create("Frame", {
		Name = "Header",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 32),
		LayoutOrder = 1,
		Parent = frame,
	})
	local _, hasIcon = Icons.Create(Style.Icons.Keybinds, 14, "Accent", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 12, 0.5, 0),
		Parent = header,
	})
	Text({
		Text = Style.Strings.Keybinds,
		FontFace = Util.Fonts.SemiBold,
		TextSize = 13,
		Position = UDim2.fromOffset(hasIcon and 32 or 12, 0),
		Size = UDim2.new(1, -40, 1, 0),
		Parent = header,
	})
	local rows = Create("Frame", {
		Name = "Rows",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 2,
		Parent = frame,
	}, { Util.List("Vertical", 2), Util.Padding(0, 10, 12, 12) })
	Util.MakeDraggable(header, frame)

	self._keybindList = { Frame = frame, Rows = rows }
	self:_RefreshKeybindList()
end

function Window:_RefreshKeybindList()
	local list = self._keybindList
	if not list or self._keybindPending then
		return
	end
	self._keybindPending = true
	task.defer(function()
		self._keybindPending = false
		if not list.Frame.Parent then
			return
		end
		for _, child in ipairs(list.Rows:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		local count = 0
		for _, keybind in ipairs(Library._keybinds) do
			if keybind.Window == self and not keybind.HideFromList and keybind.Value ~= "None" and not keybind._destroyed then
				count = count + 1
				local active = keybind:GetState()
				local row = Create("Frame", {
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, 20),
					LayoutOrder = count,
					Parent = list.Rows,
				})
				Text({
					Text = tostring(keybind.Title),
					TextSize = 13,
					TextTruncate = Enum.TextTruncate.AtEnd,
					Size = UDim2.new(1, -64, 1, 0),
					Theme = { TextColor3 = active and "Text" or "SubText" },
					Parent = row,
				})
				Text({
					Text = "[" .. Util.KeyName(keybind.Value) .. "]",
					TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Right,
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.fromScale(1, 0),
					Size = UDim2.new(0, 64, 1, 0),
					Theme = { TextColor3 = active and "Accent" or "SubText" },
					Parent = row,
				})
			end
		end
		if count == 0 then
			Text({
				Text = Style.Strings.NoKeybinds,
				TextSize = 12,
				FontFace = Util.Fonts.Regular,
				Size = UDim2.new(1, 0, 0, 18),
				Theme = { TextColor3 = "SubText" },
				Parent = list.Rows,
			})
		end
	end)
end

function Window:SetKeybindListVisible(visible)
	self._keybindList.Frame.Visible = visible ~= false
	return self
end

function Window:IsKeybindListVisible()
	return self._keybindList.Frame.Visible
end

--// Mobile toggle button ------------------------------------------------------------------

function Window:_BuildMobileButton(options)
	local show = options.MobileButton
	if show == nil then
		show = self.Mobile or (UserInputService.TouchEnabled and not UserInputService.MouseEnabled)
	end
	if not show then
		return
	end
	local button = Create("TextButton", {
		Name = "MobileToggle",
		Position = UDim2.fromOffset(20, 90),
		Size = UDim2.fromOffset(46, 46),
		FontFace = Util.Fonts.Bold,
		TextSize = 20,
		Theme = { BackgroundColor3 = "Sidebar", TextColor3 = "Accent" },
		Parent = self.Gui,
	}, { Util.Round(), Util.Stroke("Accent", 1.5) })
	local found = self:_CreateLogo(button, Style.MobileLogoSize, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
	})
	if not found then
		button.Text = string.sub(self.Title, 1, 1)
	end
	local pressPosition
	button.InputBegan:Connect(function(input)
		if Util.IsPress(input) then
			pressPosition = button.Position
		end
	end)
	Util.MakeDraggable(button, button)
	button.Activated:Connect(function()
		if pressPosition then
			local dx = button.Position.X.Offset - pressPosition.X.Offset
			local dy = button.Position.Y.Offset - pressPosition.Y.Offset
			if dx * dx + dy * dy > 36 then
				return
			end
		end
		self:Toggle()
	end)
	self._mobileButton = button
end

--// Panels --------------------------------------------------------------------------------

function Window:AddPanel(options)
	options = options or {}
	local panel = setmetatable({}, Panel)
	panel.Window = self
	panel.Title = options.Title or "Panel"
	panel.Elements = {}
	panel.Visible = options.Visible ~= false
	panel.HideWithWindow = options.HideWithWindow == true
	panel.Collapsed = false
	panel._order = 0

	local frame = Create("Frame", {
		Name = "Panel_" .. panel.Title,
		Position = options.Position or UDim2.fromOffset(20, 200),
		Size = UDim2.fromOffset(options.Width or 210, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Visible = panel.Visible,
		Theme = { BackgroundColor3 = "Sidebar" },
		Parent = self.Gui,
	}, { Util.Corner("Section"), Util.Stroke("Border"), Util.List("Vertical", 0) })
	AddScale(self, frame)

	local header = Create("Frame", {
		Name = "Header",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 36),
		LayoutOrder = 1,
		Parent = frame,
	})
	local _, hasIcon = Icons.Create(options.Icon or Style.Icons.Panel, 15, "Text", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 12, 0.5, 0),
		Parent = header,
	})
	panel.TitleLabel = Text({
		Text = panel.Title,
		FontFace = Util.Fonts.SemiBold,
		TextSize = 14,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.fromOffset(hasIcon and 34 or 12, 0),
		Size = UDim2.new(1, -(hasIcon and 34 or 12) - 60, 1, 0),
		Parent = header,
	})
	local buttons = Create("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -6, 0.5, 0),
		Size = UDim2.fromOffset(0, 24),
		AutomaticSize = Enum.AutomaticSize.X,
		Parent = header,
	}, { Util.List("Horizontal", 2, "Right", "Center") })
	if options.Closable ~= false then
		local close = Icons.Button(Style.Icons.Close, "X", buttons, 1, 24)
		close.MouseButton1Click:Connect(function()
			panel:SetVisible(false)
		end)
	end
	local collapse, collapseIcon = Icons.Button(Style.Icons.Chevron, "v", buttons, 2, 24)
	collapse.MouseButton1Click:Connect(function()
		panel:SetCollapsed(not panel.Collapsed)
	end)

	panel.Content = Create("Frame", {
		Name = "Content",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 2,
		Parent = frame,
	}, { Util.List("Vertical", 8), Util.Padding(2, 12, 12, 12) })
	panel.Frame = frame
	panel._collapseIcon = collapseIcon
	Util.MakeDraggable(header, frame)

	if options.Collapsed then
		panel:SetCollapsed(true)
	end
	table.insert(self.Panels, panel)
	return panel
end

function Panel:SetVisible(visible)
	self.Visible = visible ~= false
	self.Frame.Visible = self.Visible and (not self.HideWithWindow or self.Window.Visible)
	return self
end

function Panel:Toggle()
	return self:SetVisible(not self.Visible)
end

function Panel:SetCollapsed(collapsed)
	self.Collapsed = collapsed == true
	self.Content.Visible = not self.Collapsed
	Tween(self._collapseIcon, { Rotation = self.Collapsed and 180 or 0 }, 0.15)
	return self
end

function Panel:SetTitle(text)
	self.Title = text
	self.TitleLabel.Text = text
	return self
end

function Panel:Destroy()
	for index = #self.Elements, 1, -1 do
		self.Elements[index]:Destroy()
	end
	self.Frame:Destroy()
	local index = table.find(self.Window.Panels, self)
	if index then
		table.remove(self.Window.Panels, index)
	end
end

--// Dialog --------------------------------------------------------------------------------

function Window:Dialog(options)
	options = options or {}
	local overlay = Create("TextButton", {
		Name = "Dialog",
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 50,
		Parent = self.Main,
	}, { Util.Corner("Window") })
	-- a TextButton so clicks on the card don't fall through and close the dialog
	local card = Create("TextButton", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 10),
		Size = UDim2.fromOffset(options.Width or 320, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Theme = { BackgroundColor3 = "Section" },
		Parent = overlay,
	}, { Util.Corner("Window"), Util.Stroke("Border"), Util.Padding(18), Util.List("Vertical", 10) })
	Text({
		Text = tostring(options.Title or "Dialog"),
		FontFace = Util.Fonts.Bold,
		TextSize = 16,
		TextWrapped = true,
		Size = UDim2.new(1, 0, 0, 18),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1,
		Parent = card,
	})
	if options.Content then
		Text({
			Text = tostring(options.Content),
			FontFace = Util.Fonts.Regular,
			TextSize = 13,
			TextWrapped = true,
			RichText = true,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 2,
			Theme = { TextColor3 = "SubText" },
			Parent = card,
		})
	end
	local row = Create("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 30),
		LayoutOrder = 3,
		Parent = card,
	}, { Util.List("Horizontal", 8, "Right", "Center") })

	local closed = false
	local function Close()
		if closed then
			return
		end
		closed = true
		Tween(overlay, { BackgroundTransparency = 1 }, 0.15)
		task.delay(0.15, function()
			overlay:Destroy()
		end)
	end

	local buttons = options.Buttons or { { Title = "OK", Style = "Primary" } }
	for index, info in ipairs(buttons) do
		local primary = info.Style == "Primary"
		local button = Create("TextButton", {
			Text = tostring(info.Title or "OK"),
			TextSize = 13,
			Size = UDim2.fromOffset(0, 30),
			AutomaticSize = Enum.AutomaticSize.X,
			LayoutOrder = index,
			Theme = {
				BackgroundColor3 = primary and "Accent" or "Element",
				TextColor3 = primary and "AccentText" or "Text",
			},
			Parent = row,
		}, { Util.Corner("Element"), Util.Stroke(primary and "Accent" or "Border"), Util.Padding(0, 0, 14, 14) })
		button.MouseButton1Click:Connect(function()
			Close()
			Library:_SafeCall(info.Callback)
		end)
	end

	if options.Dismissable ~= false then
		overlay.MouseButton1Click:Connect(Close)
	end
	Tween(overlay, { BackgroundTransparency = 0.45 }, 0.15)
	Tween(card, { Position = UDim2.fromScale(0.5, 0.5) }, 0.25)
	return { Close = Close }
end

return true
