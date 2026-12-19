--[[
	Toggle
	Section:AddToggle("Flag", {
		Title = "Auto Play",
		Description = "Joins a server for you",
		Default = false,
		Style = "Checkbox" | "Switch",   -- defaults to the window's ToggleStyle
		Risky = false,                     -- red title
		Callback = function(value) end,
	})

	toggle:AddKeybind({ Default = Enum.KeyCode.F, Mode = "Toggle" | "Hold" | "Always" })
	toggle:AddColorPicker({ Default = Color3.new(1, 0, 0), Transparency = 0 })
]]

local Theme = require("Theme")
local Style = require("Style")
local Util = require("Util")
local Icons = require("Icons")
local Base = require("Elements/Base")

local Create, Tween = Util.Create, Util.Tween
local Mixin = Base.Mixin

function Mixin:AddToggle(a, b)
	local flag, options = Base.ParseArgs(a, b)
	local element = Base.New(self, "Toggle", flag, options)
	local window = self.Window
	local style = options.Style or (window and window.ToggleStyle) or "Checkbox"

	element.Value = options.Default == true
	element.Style = style
	element._children = {}

	local row, addons = Base.Row(element, style == "Checkbox" and 26 or 0)
	local box, check, checkIsImage, switch, knob

	if style == "Checkbox" then
		box = Create("Frame", {
			Name = "Checkbox",
			Position = UDim2.fromOffset(0, 1),
			Size = UDim2.fromOffset(16, 16),
			Theme = { BackgroundColor3 = "Element" },
			Parent = row,
		}, { Util.Corner("Small"), Util.Stroke("Border") })
		local found
		check, found = Icons.Create(Style.Icons.Check, 12, "AccentText", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Parent = box,
		})
		checkIsImage = found
		if not found then
			check:Destroy()
			check = Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(8, 8),
				Theme = { BackgroundColor3 = "AccentText" },
				Parent = box,
			}, { Util.Corner(2) })
		end
	else
		switch = Create("Frame", {
			Name = "Switch",
			Size = UDim2.fromOffset(34, 18),
			LayoutOrder = 100,
			Theme = { BackgroundColor3 = "Element" },
			Parent = addons,
		}, { Util.Round(), Util.Stroke("Border") })
		knob = Create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 3, 0.5, 0),
			Size = UDim2.fromOffset(12, 12),
			Theme = { BackgroundColor3 = "SubText" },
			Parent = switch,
		}, { Util.Round() })
	end

	local target = box or switch
	local stroke = target:FindFirstChildOfClass("UIStroke")
	local hovering = false

	local function Render(instant)
		local duration = instant and 0 or 0.15
		local on = element.Value
		Theme.Set(target, "BackgroundColor3", on and "Accent" or "Element", duration)
		Theme.Set(stroke, "Color", on and "Accent" or (hovering and "SubText" or "Border"), duration)
		if box then
			if checkIsImage then
				Tween(check, { ImageTransparency = on and 0 or 1 }, duration)
			else
				Tween(check, { BackgroundTransparency = on and 0 or 1 }, duration)
			end
		else
			Theme.Set(knob, "BackgroundColor3", on and "AccentText" or "SubText", duration)
			Tween(knob, { Position = on and UDim2.new(1, -15, 0.5, 0) or UDim2.new(0, 3, 0.5, 0) }, duration)
		end
	end

	row.MouseEnter:Connect(function()
		hovering = true
		Render()
	end)
	row.MouseLeave:Connect(function()
		hovering = false
		Render()
	end)
	row.MouseButton1Click:Connect(function()
		if not element.Locked then
			element:Set(not element.Value)
		end
	end)

	function element:Get()
		return self.Value
	end

	function element:Set(value, silent)
		self.Value = value == true
		Render()
		self:_Emit(self.Value, silent)
		if self.Keybind and window then
			window:_RefreshKeybindList()
		end
		return self
	end

	function element:Toggle()
		return self:Set(not self.Value)
	end

	function element:Serialize()
		return self.Value
	end

	function element:Deserialize(value)
		if typeof(value) == "boolean" then
			self:Set(value)
		end
	end

	-- Keybind chip inside the toggle row. Pressing it flips (Toggle) or holds (Hold) the toggle.
	function element:AddKeybind(keybindOptions)
		keybindOptions = keybindOptions or {}
		local keybindFlag = keybindOptions.Flag or (self.Flag and (self.Flag .. "_Keybind"))
		local keybind = Base.Detached(self, "Keybind", keybindFlag, keybindOptions)
		keybind.Title = keybindOptions.Title or self.Title
		keybind.Toggle = self
		Base.SetupKeybind(keybind, addons, keybindOptions, 50)
		self.Keybind = keybind
		table.insert(self._children, keybind)
		return keybind:_Finish()
	end

	-- Colour swatch inside the toggle row; the picker expands under it.
	function element:AddColorPicker(pickerOptions)
		pickerOptions = pickerOptions or {}
		local pickerFlag = pickerOptions.Flag or (self.Flag and (self.Flag .. "_Color"))
		local picker = Base.Detached(self, "ColorPicker", pickerFlag, pickerOptions)
		picker.Title = pickerOptions.Title or self.Title
		Base.SetupColorPicker(picker, addons, self.Inner, pickerOptions, 40)
		self.ColorPicker = picker
		table.insert(self._children, picker)
		return picker:_Finish()
	end
	element.AddColorpicker = element.AddColorPicker

	Render(true)
	return element:_Finish()
end

return true
