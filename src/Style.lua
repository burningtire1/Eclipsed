--[[
	Style
	Every size, radius, spacing, animation, icon and piece of text the library uses.
	Change it before creating a window:

		Eclipsed:SetStyle({ WindowRadius = 4, TextScale = 1.1, AnimationSpeed = 2, Strings = { Search = "find..." } })
		-- or
		Eclipsed:CreateWindow({ Style = { ElementHeight = 34 }, ... })

	Colours live in the theme instead (see Theme.lua / Eclipsed:SetTheme).
]]

local Library = require("Library")

local Style = {
	-- Shape
	WindowRadius = 10,
	SectionRadius = 8,
	ElementRadius = 6,
	SmallRadius = 4,
	StrokeThickness = 1,

	-- Sizes
	HeaderHeight = 58, -- sidebar title area
	FooterHeight = 64, -- sidebar profile area
	TopbarHeight = 54,
	TabHeight = 32,
	SectionHeaderHeight = 40,
	ElementHeight = 30, -- buttons, dropdowns, inputs
	SearchWidth = 170,
	LogoSize = 18, -- sidebar logo
	MobileLogoSize = 20, -- logo on the floating mobile button

	-- Phone layout (window option MobileLayout; nil = on for touch-only devices)
	MobileSidebarWidth = 60, -- icon-only sidebar rail
	MobileSearchWidth = 120,
	MobileMargin = 8, -- gap between the window and the screen edge
	MobileMaxSize = Vector2.new(920, 640), -- tablets get a centred window, not the whole screen
	Mobile = { -- applied on top of the values above when the phone layout is on
		ElementHeight = 36,
		TabHeight = 40,
		SectionHeaderHeight = 44,
		TopbarHeight = 50,
		ElementSpacing = 12,
		RowPadding = 4,
		PagePadding = 12,
		ColumnGap = 10,
	},
	RowPadding = 0, -- extra top/bottom padding on toggle / keybind / colour rows (bigger tap area)

	-- Spacing
	PagePadding = 16,
	ColumnGap = 12,
	SectionSpacing = 12,
	SectionPadding = 14,
	ElementSpacing = 10,

	-- Text
	TextScale = 1, -- multiplies every text size
	Font = nil, -- font family json path, nil = Builder Sans

	-- Effects
	AnimationSpeed = 1, -- 2 = twice as fast, 0 = no animations
	EasingStyle = Enum.EasingStyle.Quint,
	BackgroundTransparency = 0, -- window and sidebar
	Shadow = true,
	ShadowTransparency = 0.45,
	TabIndicator = true,

	-- Notifications
	NotificationPosition = "BottomRight", -- BottomRight, BottomLeft, TopRight, TopLeft
	NotificationWidth = 300,
	NotificationDuration = 5,

	-- Icons (Molto names or asset ids)
	Icons = {
		Search = "search",
		Minimize = "minus",
		Close = "x",
		Chevron = "chevron-down",
		Breadcrumb = "chevron-right",
		Check = "check",
		Lock = "lock",
		Keybinds = "keyboard",
		Panel = "list-checks",
		Info = "info",
		Success = "circle-check",
		Warning = "triangle-alert",
		Error = "circle-x",
	},

	-- Text
	Strings = {
		Search = "search...",
		NoResults = "No results",
		DropdownSearch = "Search...",
		DropdownEmpty = "--",
		MultiEmpty = "None",
		Confirm = "Click again to confirm",
		Locked = "Locked",
		Keybinds = "Keybinds",
		NoKeybinds = "No keybinds set",
		ReopenHint = "Press <b>%s</b> to open the menu again.",
		ReopenHintMobile = "Tap the floating button to open the menu again.",
		CloseTitle = "Close %s?",
		CloseContent = "This unloads the interface and stops every feature. Your settings stay saved.",
		Cancel = "Cancel",
		Unload = "Unload",
		Plan = "Plan: <b>%s</b>",
	},
}

-- Merges overrides into the style (nested tables like Strings / Icons merge key by key).
function Style.Apply(overrides)
	if typeof(overrides) ~= "table" then
		return Style
	end
	for key, value in pairs(overrides) do
		if typeof(value) == "table" and typeof(Style[key]) == "table" then
			for subKey, subValue in pairs(value) do
				Style[key][subKey] = subValue
			end
		elseif key ~= "Apply" and key ~= "Duration" then
			Style[key] = value
		end
	end
	return Style
end

-- Tween duration adjusted for AnimationSpeed.
function Style.Duration(seconds)
	local speed = Style.AnimationSpeed
	if not speed or speed <= 0 then
		return 0
	end
	return (seconds or 0.18) / speed
end

Library.Style = Style

return Style
