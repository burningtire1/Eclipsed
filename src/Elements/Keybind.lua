--[[
	Keybind
	Section:AddKeybind("Flag", {
		Title = "Dash",
		Default = Enum.KeyCode.Q,          -- KeyCode, "Q", "MouseButton2" or nil
		Mode = "Toggle" | "Hold" | "Always",
		HideFromList = false,              -- hide from the keybind list overlay
		Callback = function(state) end,    -- fires on press (and release in Hold mode)
		ChangedCallback = function(key) end, -- fires when the key is rebound
	})

	Click the chip to rebind. Escape / Backspace clears it. Right-click cycles the mode.
	keybind:GetState() -> boolean, keybind:Set(key, mode?), keybind:SetMode(mode)
]]

local Library = require("Library")
local Theme = require("Theme")
local Util = require("Util")
local Base = require("Elements/Base")

local Create = Util.Create
local Mixin = Base.Mixin

local MODES = { "Toggle", "Hold", "Always" }

function Base.SetupKeybind(element, parent, options, order)
	element.Value = Util.NormalizeKey(options.Default)
	element.Mode = table.find(MODES, options.Mode) and options.Mode or "Toggle"
	element.State = element.Mode == "Always"
	element.PressCallback = options.Callback
	element.Callback = options.ChangedCallback
	element.HideFromList = options.HideFromList or options.NoList

	local chip = Create("TextButton", {
		Name = "Keybind",
		Text = Util.KeyName(element.Value),
		TextSize = 12,
		Size = UDim2.fromOffset(0, 22),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = order or 1,
		Theme = { BackgroundColor3 = "Element", TextColor3 = "SubText" },
		Parent = parent,
	}, {
		Util.Corner("Small"),
		Util.Stroke("Border"),
		Util.Padding(0, 0, 8, 8),
		Create("UISizeConstraint", { MinSize = Vector2.new(36, 0) }),
	})
	element.Chip = chip
	if not element.Root then
		element.Root = chip
	end
	local stroke = chip:FindFirstChildOfClass("UIStroke")
	local flashToken = 0

	local function Display()
		chip.Text = Util.KeyName(element.Value)
	end

	function element:_StartListening()
		if Library._listening and Library._listening ~= self then
			Library._listening:_StopListening()
		end
		Library._listening = self
		chip.Text = "..."
		Theme.Set(stroke, "Color", "Accent", 0.12)
		Theme.Set(chip, "TextColor3", "Accent", 0.12)
	end

	function element:_StopListening()
		if Library._listening == self then
			Library._listening = nil
		end
		Display()
		Theme.Set(stroke, "Color", "Border", 0.12)
		Theme.Set(chip, "TextColor3", "SubText", 0.12)
	end

	function element:Get()
		return self.Value
	end

	function element:GetState()
		if self.Toggle and self.Mode == "Toggle" then
			return self.Toggle.Value
		end
		return self.State
	end

	function element:Set(key, mode)
		self.Value = Util.NormalizeKey(key)
		if mode and table.find(MODES, mode) then
			self.Mode = mode
			self.State = mode == "Always"
		end
		Display()
		self:_Emit(self.Value)
		if self.Window then
			self.Window:_RefreshKeybindList()
		end
		return self
	end

	function element:SetMode(mode)
		if not table.find(MODES, mode) then
			return self
		end
		self.Mode = mode
		self.State = mode == "Always"
		self:_Emit(self.Value, true)
		if self.Window then
			self.Window:_RefreshKeybindList()
		end
		return self
	end

	-- Called by the global input handler.
	function element:_Press(down)
		if self.Locked or self.Value == "None" then
			return
		end
		if self.Mode == "Toggle" then
			if not down then
				return
			end
			self.State = not self.State
			if self.Toggle then
				self.Toggle:Set(not self.Toggle.Value)
			end
		elseif self.Mode == "Hold" then
			if self.State == down then
				return
			end
			self.State = down
			if self.Toggle then
				self.Toggle:Set(down)
			end
		else
			return
		end
		Library:_SafeCall(self.PressCallback, self:GetState())
		if self.Window then
			self.Window:_RefreshKeybindList()
		end
	end

	function element:Serialize()
		return { Key = self.Value, Mode = self.Mode }
	end

	function element:Deserialize(value)
		if typeof(value) == "string" then
			self:Set(value)
		elseif typeof(value) == "table" then
			self:Set(value.Key or "None", value.Mode)
		end
	end

	chip.MouseButton1Click:Connect(function()
		if not element.Locked then
			element:_StartListening()
		end
	end)

	chip.MouseButton2Click:Connect(function()
		if element.Locked then
			return
		end
		local index = table.find(MODES, element.Mode) or 1
		element:SetMode(MODES[index % #MODES + 1])
		flashToken = flashToken + 1
		local token = flashToken
		chip.Text = element.Mode
		task.delay(0.8, function()
			if token == flashToken and Library._listening ~= element then
				Display()
			end
		end)
	end)

	table.insert(Library._keybinds, element)
end

function Mixin:AddKeybind(a, b)
	local flag, options = Base.ParseArgs(a, b)
	local element = Base.New(self, "Keybind", flag, options)
	local row, addons = Base.Row(element, 0)
	Base.SetupKeybind(element, addons, options, 1)
	row.MouseButton1Click:Connect(function()
		if not element.Locked then
			element:_StartListening()
		end
	end)
	return element:_Finish()
end

return true
