--[[
	Input
	Section:AddInput("Flag", {
		Title = "Server Code",
		Description = "Your 7 letter code",
		Default = "",
		Placeholder = "ABC1234",
		Numeric = false,               -- only allow numbers; :Get() returns a number
		MaxLength = nil,
		Live = false,                  -- fire on every keystroke instead of on focus lost / enter
		ClearOnFocus = false,
		Callback = function(value) end,
	})
]]

local Theme = require("Theme")
local Style = require("Style")
local Util = require("Util")
local Base = require("Elements/Base")

local Create = Util.Create
local Mixin = Base.Mixin

function Mixin:AddInput(a, b)
	local flag, options = Base.ParseArgs(a, b)
	local element = Base.New(self, "Input", flag, options)

	element.Value = tostring(options.Default or "")
	element.Numeric = options.Numeric == true
	local live = options.Live == true or options.Finished == false

	if element.Title ~= "" and not options.HideTitle then
		Base.Title(element, element.Inner, 1, { TextSize = 13 })
	end

	local box = Create("Frame", {
		Name = "Box",
		Size = UDim2.new(1, 0, 0, options.Height or Style.ElementHeight),
		LayoutOrder = 2,
		Theme = { BackgroundColor3 = "Element" },
		Parent = element.Inner,
	}, { Util.Corner("Element"), Util.Stroke("Border") })
	local stroke = box:FindFirstChildOfClass("UIStroke")
	local textBox = Create("TextBox", {
		Name = "Input",
		Text = element.Value,
		PlaceholderText = options.Placeholder or "",
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ClearTextOnFocus = options.ClearOnFocus == true,
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -20, 1, 0),
		Theme = { TextColor3 = "Text", PlaceholderColor3 = "Placeholder" },
		Parent = box,
	})
	Base.Desc(element, element.Inner, 3)
	element.TextBox = textBox

	local lastValid = element.Value
	local setting = false

	textBox:GetPropertyChangedSignal("Text"):Connect(function()
		if setting then
			return
		end
		local text = textBox.Text
		if options.MaxLength and #text > options.MaxLength then
			textBox.Text = string.sub(text, 1, options.MaxLength)
			return
		end
		if element.Numeric and text ~= "" and text ~= "-" and text ~= "." and text ~= "-." and not tonumber(text) then
			textBox.Text = lastValid
			return
		end
		lastValid = text
		if live and not element.Locked then
			element.Value = text
			element:_Emit(element:Get())
		end
	end)

	textBox.Focused:Connect(function()
		Theme.Set(stroke, "Color", "Accent", 0.12)
	end)
	textBox.FocusLost:Connect(function()
		Theme.Set(stroke, "Color", "Border", 0.12)
		if element.Locked then
			setting = true
			textBox.Text = element.Value
			setting = false
			return
		end
		if not live and textBox.Text ~= element.Value then
			element.Value = textBox.Text
			element:_Emit(element:Get())
		end
	end)

	function element:Get()
		if self.Numeric then
			return tonumber(self.Value)
		end
		return self.Value
	end

	function element:Set(value, silent)
		self.Value = tostring(value == nil and "" or value)
		lastValid = self.Value
		setting = true
		textBox.Text = self.Value
		setting = false
		self:_Emit(self:Get(), silent)
		return self
	end

	function element:Serialize()
		return self.Value
	end

	function element:Deserialize(value)
		if value ~= nil then
			self:Set(value)
		end
	end

	return element:_Finish()
end
Mixin.AddTextbox = Mixin.AddInput
Mixin.AddTextBox = Mixin.AddInput

return true
