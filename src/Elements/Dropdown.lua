--[[
	Dropdown
	Section:AddDropdown("Flag", {
		Title = "Slot",
		Description = "Which save to play on",
		Values = { "1", "2", "3" },
		Default = "1",                 -- value, index, or table of values when Multi
		Multi = false,
		AllowNull = false,             -- single mode: clicking the selected value clears it
		Searchable = nil,              -- nil = automatic when more than 8 values
		Placeholder = "--",
		MaxHeight = 170,
		SpecialType = nil,             -- "Player" keeps the list in sync with the server
		IncludeLocal = false,          -- with SpecialType = "Player"
		Callback = function(value) end, -- value, or array of values when Multi
	})

	dropdown:SetValues(list), dropdown:AddValue(v), dropdown:RemoveValue(v)
	dropdown:Open(), dropdown:Close()
]]

local Services = require("Services")
local Theme = require("Theme")
local Style = require("Style")
local Util = require("Util")
local Icons = require("Icons")
local Base = require("Elements/Base")

local Create, Text, Tween = Util.Create, Util.Text, Util.Tween
local Mixin = Base.Mixin
local Players = Services.Players

function Mixin:AddDropdown(a, b)
	local flag, options = Base.ParseArgs(a, b)
	if options.Style == "Chips" then
		return self:AddChipset(flag, options)
	end
	local element = Base.New(self, "Dropdown", flag, options)

	element.Multi = options.Multi == true
	element.AllowNull = options.AllowNull == true
	element.Values = {}
	element.Value = nil
	element.Opened = false
	element._selected = {}
	element._rows = {}
	element._connections = {}
	local maxHeight = options.MaxHeight or 170

	if element.Title ~= "" and not options.HideTitle then
		Base.Title(element, element.Inner, 1, { TextSize = 13 })
	end

	local box = Create("TextButton", {
		Name = "Box",
		Size = UDim2.new(1, 0, 0, options.Height or Style.ElementHeight),
		LayoutOrder = 2,
		Theme = { BackgroundColor3 = "Element" },
		Parent = element.Inner,
	}, { Util.Corner("Element"), Util.Stroke("Border") })
	local boxStroke = box:FindFirstChildOfClass("UIStroke")
	local valueLabel = Text({
		Name = "Value",
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -36, 1, 0),
		TextSize = 13,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = box,
	})
	local chevron = Icons.Create(Style.Icons.Chevron, 14, "SubText", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Parent = box,
	})

	local list = Create("Frame", {
		Name = "List",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Visible = false,
		LayoutOrder = 3,
		Theme = { BackgroundColor3 = "Element" },
		Parent = element.Inner,
	}, { Util.Corner("Element"), Util.Stroke("Border"), Util.List("Vertical", 4), Util.Padding(4) })
	local searchBox = Create("TextBox", {
		Name = "Search",
		PlaceholderText = Style.Strings.DropdownSearch,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, 0, 0, 26),
		Visible = false,
		LayoutOrder = 1,
		Theme = { BackgroundColor3 = "Section", TextColor3 = "Text", PlaceholderColor3 = "Placeholder" },
		Parent = list,
	}, { Util.Corner("Small"), Util.Padding(0, 0, 8, 8) })
	local scroll = Create("ScrollingFrame", {
		Name = "Options",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 2,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		LayoutOrder = 2,
		Theme = { ScrollBarImageColor3 = "Border" },
		Parent = list,
	}, { Util.List("Vertical", 2) })
	Base.Desc(element, element.Inner, 4)

	local function IsSelected(value)
		if element.Multi then
			return element._selected[value] == true
		end
		return element.Value == value
	end

	local function Display()
		if element.Multi then
			local parts = {}
			for _, value in ipairs(element.Values) do
				if element._selected[value] then
					table.insert(parts, tostring(value))
				end
			end
			valueLabel.Text = #parts > 0 and table.concat(parts, ", ") or (options.Placeholder or Style.Strings.MultiEmpty)
		else
			valueLabel.Text = element.Value ~= nil and tostring(element.Value) or (options.Placeholder or Style.Strings.DropdownEmpty)
		end
	end

	local function RefreshRows()
		for value, row in pairs(element._rows) do
			local selected = IsSelected(value)
			Theme.Set(row.Label, "TextColor3", selected and "Accent" or "Text", 0.1)
			row.Check.Visible = selected and row.HasIcon
		end
	end

	local function Resize()
		local count = 0
		for _, row in pairs(element._rows) do
			if row.Button.Visible then
				count = count + 1
			end
		end
		local height = count > 0 and (count * 26 + (count - 1) * 2) or 0
		scroll.Size = UDim2.new(1, 0, 0, math.min(height, maxHeight))
	end

	local function Filter(query)
		query = string.lower(Util.Trim(query))
		for value, row in pairs(element._rows) do
			row.Button.Visible = query == "" or string.find(string.lower(tostring(value)), query, 1, true) ~= nil
		end
		Resize()
	end

	-- Applies a value without firing callbacks.
	local function Apply(value)
		if element.Multi then
			element._selected = {}
			if typeof(value) == "table" then
				for key, item in pairs(value) do
					if typeof(key) == "number" then
						element._selected[item] = true
					elseif item == true then
						element._selected[key] = true
					end
				end
			elseif value ~= nil then
				element._selected[value] = true
			end
		else
			if typeof(value) == "number" and element.Values[value] ~= nil and not table.find(element.Values, value) then
				value = element.Values[value]
			end
			element.Value = value
		end
		RefreshRows()
		Display()
	end

	function element:_Rebuild()
		for _, row in pairs(self._rows) do
			row.Button:Destroy()
		end
		self._rows = {}
		for index, value in ipairs(self.Values) do
			local button = Create("TextButton", {
				Name = tostring(value),
				BackgroundTransparency = 1,
				Size = UDim2.new(1, -4, 0, 26),
				LayoutOrder = index,
				Theme = { BackgroundColor3 = "ElementHover" },
				Parent = scroll,
			}, { Util.Corner("Small") })
			local label = Text({
				Text = tostring(value),
				TextSize = 13,
				Position = UDim2.fromOffset(8, 0),
				Size = UDim2.new(1, -34, 1, 0),
				TextTruncate = Enum.TextTruncate.AtEnd,
				Parent = button,
			})
			local check, found = Icons.Create(Style.Icons.Check, 14, "Accent", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -8, 0.5, 0),
				Parent = button,
			})
			button.MouseEnter:Connect(function()
				Tween(button, { BackgroundTransparency = 0 }, 0.1)
			end)
			button.MouseLeave:Connect(function()
				Tween(button, { BackgroundTransparency = 1 }, 0.1)
			end)
			button.MouseButton1Click:Connect(function()
				self:_Choose(value)
			end)
			self._rows[value] = { Button = button, Label = label, Check = check, HasIcon = found }
		end
		local searchable = options.Searchable
		if searchable == nil then
			searchable = #self.Values > 8
		end
		searchBox.Visible = searchable == true
		Filter(searchBox.Text)
		RefreshRows()
		Display()
	end

	function element:_Choose(value)
		if self.Locked then
			return
		end
		if self.Multi then
			self._selected[value] = (not self._selected[value]) or nil
		else
			if self.Value == value then
				if self.AllowNull then
					self.Value = nil
				end
			else
				self.Value = value
			end
			self:Close()
		end
		RefreshRows()
		Display()
		self:_Emit(self:Get())
	end

	function element:Get()
		if self.Multi then
			local result = {}
			for _, value in ipairs(self.Values) do
				if self._selected[value] then
					table.insert(result, value)
				end
			end
			return result
		end
		return self.Value
	end

	function element:Set(value, silent)
		Apply(value)
		self:_Emit(self:Get(), silent)
		return self
	end

	function element:SetValues(values)
		self.Values = {}
		for _, value in ipairs(values or {}) do
			if not table.find(self.Values, value) then
				table.insert(self.Values, value)
			end
		end
		if not self.Multi and self.Value ~= nil and not table.find(self.Values, self.Value) then
			self.Value = nil
		end
		self:_Rebuild()
		return self
	end
	element.Refresh = element.SetValues

	function element:AddValue(value)
		local values = table.clone(self.Values)
		table.insert(values, value)
		return self:SetValues(values)
	end

	function element:RemoveValue(value)
		local values = table.clone(self.Values)
		local index = table.find(values, value)
		if index then
			table.remove(values, index)
		end
		self._selected[value] = nil
		return self:SetValues(values)
	end

	function element:Open()
		self.Opened = true
		list.Visible = true
		Tween(chevron, { Rotation = 180 }, 0.15)
		Theme.Set(boxStroke, "Color", "Accent", 0.12)
		return self
	end

	function element:Close()
		self.Opened = false
		list.Visible = false
		Tween(chevron, { Rotation = 0 }, 0.15)
		Theme.Set(boxStroke, "Color", "Border", 0.12)
		if searchBox.Text ~= "" then
			searchBox.Text = ""
		end
		return self
	end

	function element:Serialize()
		if self.Multi then
			local result = {}
			for value in pairs(self._selected) do
				table.insert(result, value)
			end
			return result
		end
		return self.Value
	end

	function element:Deserialize(value)
		self:Set(value)
	end

	box.MouseButton1Click:Connect(function()
		if element.Locked then
			return
		end
		if element.Opened then
			element:Close()
		else
			element:Open()
		end
	end)
	box.MouseEnter:Connect(function()
		if not element.Opened then
			Theme.Set(boxStroke, "Color", "SubText", 0.12)
		end
	end)
	box.MouseLeave:Connect(function()
		if not element.Opened then
			Theme.Set(boxStroke, "Color", "Border", 0.12)
		end
	end)
	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		Filter(searchBox.Text)
	end)

	if options.SpecialType == "Player" then
		local function RefreshPlayers()
			local names = {}
			for _, player in ipairs(Players:GetPlayers()) do
				if options.IncludeLocal or player ~= Services.LocalPlayer then
					table.insert(names, player.Name)
				end
			end
			table.sort(names)
			element:SetValues(names)
		end
		RefreshPlayers()
		table.insert(element._connections, Players.PlayerAdded:Connect(RefreshPlayers))
		table.insert(element._connections, Players.PlayerRemoving:Connect(function()
			task.defer(RefreshPlayers)
		end))
		if element.Window then
			for _, connection in ipairs(element._connections) do
				element.Window:_Track(connection)
			end
		end
	else
		element:SetValues(options.Values or {})
	end

	if options.Default ~= nil then
		Apply(options.Default)
	end
	Display()

	return element:_Finish()
end

return true
