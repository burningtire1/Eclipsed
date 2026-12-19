--[[
	Chipset
	A row of small pills that toggle with one click. They wrap onto more lines when needed.
	Good for short options like tiers (T1-T9) or pickup lists.

	Section:AddChipset("Flag", {
		Title = "Pickaxe Tiers",
		Description = "...",
		Values = { "T1", "T2", "T3" },
		Default = { "T1" },            -- list when Multi, a single value otherwise
		Multi = true,                  -- false = only one chip can be selected
		AllowNull = true,              -- single mode: clicking the selected chip clears it
		Callback = function(value) end, -- list of selected values (Multi) or a value / nil
	})
	Section:AddDropdown("Flag", { Style = "Chips", ... })  -- same thing

	chipset:Set(list | value), :Get(), :SetValues(list), :AddValue(v), :RemoveValue(v),
	:SelectAll(), :Clear()
]]

local Theme = require("Theme")
local Util = require("Util")
local Base = require("Elements/Base")

local Create = Util.Create
local Mixin = Base.Mixin

function Mixin:AddChipset(a, b)
	local flag, options = Base.ParseArgs(a, b)
	local element = Base.New(self, "Chipset", flag, options)

	element.Multi = options.Multi ~= false
	element.AllowNull = options.AllowNull ~= false
	element.Values = {}
	element.Value = nil
	element._selected = {}
	element._chips = {}

	if element.Title ~= "" and not options.HideTitle then
		Base.Title(element, element.Inner, 1, { TextSize = 13 })
	end
	local holder = Create("Frame", {
		Name = "Chips",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 2,
		Parent = element.Inner,
	}, {
		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Wraps = true,
			Padding = UDim.new(0, options.Gap or 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	Base.Desc(element, element.Inner, 3)

	local function IsSelected(value)
		if element.Multi then
			return element._selected[value] == true
		end
		return element.Value == value
	end

	local function Render(instant)
		local duration = instant and 0 or 0.12
		for value, chip in pairs(element._chips) do
			local on = IsSelected(value)
			Theme.Set(chip, "BackgroundColor3", on and "Accent" or "Element", duration)
			Theme.Set(chip, "TextColor3", on and "AccentText" or "Text", duration)
			Theme.Set(chip:FindFirstChildOfClass("UIStroke"), "Color", on and "Accent" or "Border", duration)
		end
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
			element.Value = value
		end
		Render()
	end

	function element:_Rebuild()
		for _, chip in pairs(self._chips) do
			chip:Destroy()
		end
		self._chips = {}
		for index, value in ipairs(self.Values) do
			local chip = Create("TextButton", {
				Name = tostring(value),
				Text = tostring(value),
				TextSize = 12,
				Size = UDim2.fromOffset(0, options.ChipHeight or 24),
				AutomaticSize = Enum.AutomaticSize.X,
				LayoutOrder = index,
				Theme = { BackgroundColor3 = "Element", TextColor3 = "Text" },
				Parent = holder,
			}, {
				Util.Corner("Small"),
				Util.Stroke("Border"),
				Util.Padding(0, 0, 10, 10),
				Create("UISizeConstraint", { MinSize = Vector2.new(options.MinChipWidth or 34, 0) }),
			})
			chip.MouseEnter:Connect(function()
				if not IsSelected(value) then
					Theme.Set(chip:FindFirstChildOfClass("UIStroke"), "Color", "SubText", 0.1)
				end
			end)
			chip.MouseLeave:Connect(function()
				if not IsSelected(value) then
					Theme.Set(chip:FindFirstChildOfClass("UIStroke"), "Color", "Border", 0.1)
				end
			end)
			chip.MouseButton1Click:Connect(function()
				self:_Choose(value)
			end)
			self._chips[value] = chip
		end
		Render(true)
	end

	function element:_Choose(value)
		if self.Locked then
			return
		end
		if self.Multi then
			self._selected[value] = (not self._selected[value]) or nil
		elseif self.Value == value then
			if self.AllowNull then
				self.Value = nil
			end
		else
			self.Value = value
		end
		Render()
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

	function element:SelectAll()
		if self.Multi then
			return self:Set(table.clone(self.Values))
		end
		return self
	end

	function element:Clear()
		return self:Set(self.Multi and {} or nil)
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

	element:SetValues(options.Values or {})
	if options.Default ~= nil then
		Apply(options.Default)
	end
	return element:_Finish()
end
Mixin.AddChips = Mixin.AddChipset

return true
