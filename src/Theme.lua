--[[
	Theme
	Presets, the active palette, and a registry that recolours every bound
	instance when the theme or a single colour changes.
]]

local Library = require("Library")
local Services = require("Services")
local Style = require("Style")

local TweenService = Services.TweenService

local Theme = {
	Presets = {},
	Order = {},
	Current = {},
	Name = "Onyx",
	Keys = {
		"Background", "Sidebar", "Section", "Element", "ElementHover", "Border",
		"Text", "SubText", "Placeholder", "Accent", "AccentText",
		"Success", "Warning", "Error",
	},
	_registry = {}, -- [Instance] = { [property] = themeKey }
	_tweens = {}, -- [Instance] = { [property] = Tween } running colour tweens
	_listeners = {},
}

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

-- Registers (or replaces) a preset. Missing keys are filled from "Eclipse".
function Theme.Add(name, data)
	local base = Theme.Presets.Eclipse
	local theme = {}
	if base then
		for key, value in pairs(base) do
			theme[key] = value
		end
	end
	for key, value in pairs(data) do
		if typeof(value) == "Color3" then
			theme[key] = value
		end
	end
	if not Theme.Presets[name] then
		table.insert(Theme.Order, name)
	end
	Theme.Presets[name] = theme
	return theme
end

--// Presets ----------------------------------------------------------------

Theme.Add("Eclipse", {
	Background = rgb(16, 16, 21),
	Sidebar = rgb(13, 13, 17),
	Section = rgb(21, 21, 27),
	Element = rgb(29, 29, 37),
	ElementHover = rgb(37, 37, 47),
	Border = rgb(38, 38, 48),
	Text = rgb(236, 236, 241),
	SubText = rgb(138, 138, 154),
	Placeholder = rgb(96, 96, 112),
	Accent = rgb(167, 139, 250),
	AccentText = rgb(255, 255, 255),
	Success = rgb(74, 222, 128),
	Warning = rgb(250, 204, 21),
	Error = rgb(248, 113, 113),
})

Theme.Add("Onyx", {
	Background = rgb(13, 13, 13),
	Sidebar = rgb(10, 10, 10),
	Section = rgb(19, 19, 19),
	Element = rgb(27, 27, 27),
	ElementHover = rgb(35, 35, 35),
	Border = rgb(36, 36, 36),
	Text = rgb(240, 240, 240),
	SubText = rgb(140, 140, 140),
	Placeholder = rgb(90, 90, 90),
	Accent = rgb(240, 240, 240),
	AccentText = rgb(12, 12, 12),
})

Theme.Add("Midnight", {
	Background = rgb(12, 15, 23),
	Sidebar = rgb(9, 12, 19),
	Section = rgb(17, 21, 32),
	Element = rgb(24, 30, 44),
	ElementHover = rgb(31, 38, 56),
	Border = rgb(34, 42, 60),
	Text = rgb(230, 236, 248),
	SubText = rgb(130, 142, 168),
	Placeholder = rgb(88, 98, 122),
	Accent = rgb(96, 165, 250),
})

Theme.Add("Crimson", {
	Background = rgb(18, 13, 15),
	Sidebar = rgb(14, 10, 12),
	Section = rgb(24, 17, 20),
	Element = rgb(33, 24, 28),
	ElementHover = rgb(43, 31, 36),
	Border = rgb(48, 34, 40),
	Text = rgb(242, 234, 236),
	SubText = rgb(158, 134, 141),
	Placeholder = rgb(110, 90, 96),
	Accent = rgb(244, 63, 94),
})

Theme.Add("Emerald", {
	Background = rgb(12, 17, 15),
	Sidebar = rgb(9, 13, 11),
	Section = rgb(17, 23, 20),
	Element = rgb(24, 32, 28),
	ElementHover = rgb(31, 41, 36),
	Border = rgb(34, 46, 40),
	Text = rgb(232, 242, 237),
	SubText = rgb(132, 155, 144),
	Placeholder = rgb(88, 108, 98),
	Accent = rgb(52, 211, 153),
	AccentText = rgb(8, 20, 14),
})

Theme.Add("Amber", {
	Background = rgb(18, 16, 13),
	Sidebar = rgb(14, 12, 10),
	Section = rgb(24, 21, 17),
	Element = rgb(33, 29, 24),
	ElementHover = rgb(43, 38, 31),
	Border = rgb(48, 42, 34),
	Text = rgb(244, 240, 232),
	SubText = rgb(160, 150, 132),
	Placeholder = rgb(112, 104, 90),
	Accent = rgb(251, 191, 36),
	AccentText = rgb(20, 14, 4),
})

Theme.Add("Rose", {
	Accent = rgb(244, 114, 182),
})

Theme.Add("Daylight", {
	Background = rgb(244, 244, 247),
	Sidebar = rgb(236, 236, 241),
	Section = rgb(255, 255, 255),
	Element = rgb(240, 240, 244),
	ElementHover = rgb(230, 230, 236),
	Border = rgb(222, 222, 230),
	Text = rgb(24, 24, 30),
	SubText = rgb(108, 108, 122),
	Placeholder = rgb(150, 150, 162),
	Accent = rgb(124, 58, 237),
	AccentText = rgb(255, 255, 255),
	Success = rgb(22, 163, 74),
	Warning = rgb(202, 138, 4),
	Error = rgb(220, 38, 38),
})

--// Registry ---------------------------------------------------------------

function Theme.Get(key)
	return Theme.Current[key] or Color3.fromRGB(255, 0, 255)
end

-- Binds several properties of an instance to theme keys, e.g. {BackgroundColor3 = "Section"}.
function Theme.Bind(object, map)
	local entry = Theme._registry[object]
	if not entry then
		entry = {}
		Theme._registry[object] = entry
	end
	for property, key in pairs(map) do
		entry[property] = key
		object[property] = Theme.Get(key)
	end
end

-- Re-binds one property (used for state changes) and optionally tweens to it.
function Theme.Set(object, property, key, tweenTime)
	Services.Elevate()
	local entry = Theme._registry[object]
	if not entry then
		entry = {}
		Theme._registry[object] = entry
	end
	entry[property] = key
	local color = Theme.Get(key)
	tweenTime = tweenTime and Style.Duration(tweenTime) or 0

	-- A running tween would keep pushing its old target colour, so always stop it first.
	local tweens = Theme._tweens[object]
	if tweens and tweens[property] then
		tweens[property]:Cancel()
		tweens[property] = nil
	end

	if tweenTime > 0 then
		local tween = TweenService:Create(object, TweenInfo.new(tweenTime, Style.EasingStyle, Enum.EasingDirection.Out), {
			[property] = color,
		})
		if not tweens then
			tweens = {}
			Theme._tweens[object] = tweens
		end
		tweens[property] = tween
		tween.Completed:Connect(function()
			if tweens[property] == tween then
				tweens[property] = nil
			end
		end)
		tween:Play()
	else
		object[property] = color
	end
end

-- Stops theming a property (when a fixed Color3 is assigned instead).
function Theme.Unbind(object, property)
	local entry = Theme._registry[object]
	if entry then
		entry[property] = nil
	end
end

function Theme.Refresh()
	-- Cancel colour tweens still in flight; otherwise they finish on the old theme's colour.
	for object, tweens in pairs(Theme._tweens) do
		for property, tween in pairs(tweens) do
			tween:Cancel()
			tweens[property] = nil
		end
		Theme._tweens[object] = nil
	end
	for object, map in pairs(Theme._registry) do
		if object.Parent == nil then
			Theme._registry[object] = nil
		else
			for property, key in pairs(map) do
				local color = Theme.Current[key]
				if color then
					object[property] = color
				end
			end
		end
	end
	for _, listener in ipairs(Theme._listeners) do
		pcall(listener, Theme.Current)
	end
end

-- Applies a preset by name, or a custom table (missing keys come from Eclipse).
function Theme.Apply(theme)
	local source
	if typeof(theme) == "string" then
		source = Theme.Presets[theme]
		if not source then
			warn("[Eclipsed] Unknown theme: " .. theme)
			return false
		end
		Theme.Name = theme
	elseif typeof(theme) == "table" then
		local name = typeof(theme.Name) == "string" and theme.Name or "Custom"
		source = Theme.Add(name, theme)
		Theme.Name = name
	else
		return false
	end
	Theme.Current = table.clone(source)
	Theme.Refresh()
	return true
end

function Theme.SetColor(key, color)
	Theme.Current[key] = color
	Theme.Refresh()
end

function Theme.OnChanged(fn)
	table.insert(Theme._listeners, fn)
end

function Theme.List()
	return table.clone(Theme.Order)
end

Theme.Current = table.clone(Theme.Presets.Onyx)
Library.Theme = Theme

return Theme
