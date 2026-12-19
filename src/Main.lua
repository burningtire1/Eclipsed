--[[
	Eclipsed UI Library - entry point
	Loads every module and exposes the public API.
]]

local Library = require("Library")
local Services = require("Services")
local Theme = require("Theme")
local Style = require("Style")
local Util = require("Util")
local Icons = require("Icons")
require("Config")
require("Classes")

-- Elements (each adds constructors to the Section / Panel mixin)
require("Elements/Base")
require("Elements/Toggle")
require("Elements/Keybind")
require("Elements/ColorPicker")
require("Elements/Button")
require("Elements/Slider")
require("Elements/Dropdown")
require("Elements/Chipset")
require("Elements/Input")
require("Elements/Display")

-- Window pieces
require("Notifications")
require("Window/Window")
require("Window/Tab")
require("Window/Extras")
require("Settings")

local UserInputService = Services.UserInputService

Library._elevate = Services.Elevate
Library._guard = Services.Guard
Library.Icons = Icons
Library.Util = Util
Library.Style = Style

--// Global input --------------------------------------------------------------------------

local function InputName(input)
	if input.KeyCode ~= Enum.KeyCode.Unknown then
		return input.KeyCode.Name
	end
	return input.UserInputType.Name
end

function Library:_Init()
	if self._inited then
		return
	end
	self._inited = true
	Util.InitInput()

	self:_Connect(UserInputService.InputBegan, function(input)
		local inputType = input.UserInputType

		-- A keybind chip is waiting for a key.
		local listening = self._listening
		if listening then
			if inputType == Enum.UserInputType.Keyboard or string.find(inputType.Name, "Gamepad", 1, true) then
				local key = input.KeyCode.Name
				if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
					key = "None"
				end
				listening:_StopListening()
				listening:Set(key)
			elseif inputType == Enum.UserInputType.MouseButton2 or inputType == Enum.UserInputType.MouseButton3 then
				listening:_StopListening()
				listening:Set(inputType.Name)
			elseif inputType == Enum.UserInputType.MouseButton1 or inputType == Enum.UserInputType.Touch then
				task.defer(function()
					if self._listening == listening then
						listening:_StopListening()
					end
				end)
			end
			return
		end

		if UserInputService:GetFocusedTextBox() then
			return
		end

		local name = InputName(input)
		for _, window in ipairs(self.Windows) do
			if window.ToggleKey == name then
				window:Toggle()
			end
		end
		for _, keybind in ipairs(table.clone(self._keybinds)) do
			if keybind.Value == name then
				keybind:_Press(true)
			end
		end
	end)

	self:_Connect(UserInputService.InputEnded, function(input)
		if self._listening then
			return
		end
		local name = InputName(input)
		for _, keybind in ipairs(table.clone(self._keybinds)) do
			if keybind.Value == name then
				keybind:_Press(false)
			end
		end
	end)
end

--// Public API ----------------------------------------------------------------------------

-- Change any Style.lua field. Call before CreateWindow (sizes are read when things are built).
function Library:SetStyle(overrides)
	Style.Apply(overrides)
	if overrides and overrides.Font then
		Util.BuildFonts(overrides.Font)
	end
	return Style
end

function Library:GetTheme()
	return table.clone(Theme.Current), Theme.Name
end

function Library:SetTheme(theme)
	return Theme.Apply(theme)
end

function Library:AddTheme(name, colors)
	return Theme.Add(name, colors)
end

function Library:GetThemes()
	return Theme.List()
end

function Library:SetAccent(color)
	Theme.SetColor("Accent", color)
end

function Library:SetThemeColor(key, color)
	Theme.SetColor(key, color)
end

-- Re-checks every DependsOn / Condition (for function conditions that read non-flag state).
function Library:RefreshConditions()
	require("Elements/Base").RefreshConditions()
end

function Library:GetFPS()
	return self.FPS
end

function Library:GetPing()
	return Util.Ping()
end

function Library:Unload()
	if self.Unloaded then
		return
	end
	self.Unloaded = true
	Services.Elevate()
	for _, fn in ipairs(self._onUnload) do
		local ok, err = pcall(fn)
		if not ok then
			warn("[Eclipsed] OnUnload error: " .. tostring(err))
		end
	end
	for _, window in ipairs(table.clone(self.Windows)) do
		pcall(window.Destroy, window)
	end
	for _, connection in ipairs(self._connections) do
		pcall(function()
			connection:Disconnect()
		end)
	end
	self._connections = {}
	self._keybinds = {}
	self._listening = nil
	if self._overlay then
		Services.SafeDestroy(self._overlay)
		self._overlay = nil
		self._notifyHolder = nil
	end
end
Library.Destroy = Library.Unload

return Library
