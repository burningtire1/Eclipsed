--[[
	Slider
	Section:AddSlider("Flag", {
		Title = "Walk Speed",
		Min = 16, Max = 200, Default = 16,
		Increment = 1,                 -- or Rounding = <decimal places>
		Prefix = "", Suffix = " studs",
		CallbackOnRelease = false,     -- only fire the callback when the mouse is released
		Callback = function(value) end,
	})

	Click the value box to type an exact number.
	slider:Set(n), slider:SetMin(n), slider:SetMax(n)
]]

local Theme = require("Theme")
local Util = require("Util")
local Base = require("Elements/Base")

local Create, Tween = Util.Create, Util.Tween
local Mixin = Base.Mixin

function Mixin:AddSlider(a, b)
	local flag, options = Base.ParseArgs(a, b)
	local element = Base.New(self, "Slider", flag, options)

	element.Min = options.Min or 0
	element.Max = options.Max or 100
	if options.Rounding then
		element.Increment = 1 / (10 ^ options.Rounding)
	else
		element.Increment = options.Increment or 1
	end
	element.Prefix = options.Prefix or ""
	element.Suffix = options.Suffix or ""
	local decimals = Util.Decimals(element.Increment)

	local function Clean(value)
		return math.clamp(Util.Snap(value, element.Increment, element.Min), element.Min, element.Max)
	end
	element.Value = Clean(options.Default or element.Min)

	local top = Create("Frame", {
		Name = "Top",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 20),
		LayoutOrder = 1,
		Parent = element.Inner,
	})
	Base.Title(element, top, 1, {
		Size = UDim2.new(1, -80, 1, 0),
		AutomaticSize = Enum.AutomaticSize.None,
		TextWrapped = false,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local valueBox = Create("TextBox", {
		Name = "Value",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(0, 20),
		AutomaticSize = Enum.AutomaticSize.X,
		TextSize = 12,
		Theme = { BackgroundColor3 = "Element", TextColor3 = "Text" },
		Parent = top,
	}, { Util.Corner("Small"), Util.Padding(0, 0, 6, 6), Create("UISizeConstraint", { MinSize = Vector2.new(34, 0) }) })

	local bar = Create("TextButton", {
		Name = "Bar",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 14),
		LayoutOrder = 2,
		Parent = element.Inner,
	})
	local track = Create("Frame", {
		Name = "Track",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(1, 0, 0, 6),
		Theme = { BackgroundColor3 = "Element" },
		Parent = bar,
	}, { Util.Round() })
	local fill = Create("Frame", {
		Name = "Fill",
		Size = UDim2.fromScale(0, 1),
		Theme = { BackgroundColor3 = "Accent" },
		Parent = track,
	}, { Util.Round() })
	local knob = Create("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(12, 12),
		ZIndex = 2,
		Theme = { BackgroundColor3 = "Text" },
		Parent = track,
	}, { Util.Round(), Util.Stroke("Accent", 2) })
	Base.Desc(element, element.Inner, 3)

	local function Format(value)
		return element.Prefix .. string.format("%." .. decimals .. "f", value) .. element.Suffix
	end

	local function Render(instant)
		local range = element.Max - element.Min
		local alpha = range == 0 and 0 or (element.Value - element.Min) / range
		local duration = instant and 0 or 0.08
		Tween(fill, { Size = UDim2.fromScale(alpha, 1) }, duration)
		Tween(knob, { Position = UDim2.new(alpha, 0, 0.5, 0) }, duration)
		if not valueBox:IsFocused() then
			valueBox.Text = Format(element.Value)
		end
	end

	function element:Get()
		return self.Value
	end

	function element:Set(value, silent)
		value = tonumber(value)
		if not value then
			return self
		end
		self.Value = Clean(value)
		Render()
		self:_Emit(self.Value, silent)
		return self
	end

	function element:SetMin(value)
		self.Min = value
		return self:Set(self.Value)
	end

	function element:SetMax(value)
		self.Max = value
		return self:Set(self.Value)
	end

	function element:Serialize()
		return self.Value
	end

	function element:Deserialize(value)
		if typeof(value) == "number" then
			self:Set(value)
		end
	end

	local hovering, dragging = false, false
	local function KnobSize()
		local big = hovering or dragging
		Tween(knob, { Size = big and UDim2.fromOffset(14, 14) or UDim2.fromOffset(12, 12) }, 0.1)
	end
	bar.MouseEnter:Connect(function()
		hovering = true
		KnobSize()
	end)
	bar.MouseLeave:Connect(function()
		hovering = false
		KnobSize()
	end)

	Util.BindDrag(bar, function(pointer)
		if element.Locked then
			return
		end
		if not dragging then
			dragging = true
			KnobSize()
		end
		local alpha = math.clamp((pointer.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		local value = Clean(element.Min + (element.Max - element.Min) * alpha)
		if value ~= element.Value then
			element.Value = value
			Render()
			if options.CallbackOnRelease then
				valueBox.Text = Format(value)
			else
				element:_Emit(value)
			end
		end
	end, function()
		dragging = false
		KnobSize()
		if options.CallbackOnRelease and not element.Locked then
			element:_Emit(element.Value)
		end
	end)

	valueBox.Focused:Connect(function()
		valueBox.Text = string.format("%." .. decimals .. "f", element.Value)
	end)
	valueBox.FocusLost:Connect(function()
		local number = tonumber(string.match(valueBox.Text, "%-?%d*%.?%d+"))
		if number and not element.Locked then
			element:Set(number)
		else
			Render()
		end
	end)

	Render(true)
	return element:_Finish()
end

return true
