--[[
	Button
	Section:AddButton({
		Title = "Select Slot",
		Description = "Picks that save now",
		Icon = "play",                 -- optional
		Style = "Default" | "Primary",
		Confirm = false,               -- require a second click
		ConfirmText = "Click again to confirm",
		Callback = function() end,
	})
	Section:AddButton("Title", function() end)   -- short form

	Section:AddButtonRow({
		{ Title = "Load", Callback = fn },
		{ Title = "Delete", Confirm = true, Callback = fn },
	}, { Description = "optional" })
]]

local Library = require("Library")
local Theme = require("Theme")
local Style = require("Style")
local Util = require("Util")
local Icons = require("Icons")
local Base = require("Elements/Base")

local Create, Text = Util.Create, Util.Text
local Mixin = Base.Mixin

-- Builds one styled button with hover, press flash and optional confirm.
local function BuildButton(element, parent, options, size, order)
	local primary = options.Style == "Primary"
	local backgroundKey = primary and "Accent" or "Element"
	local textKey = primary and "AccentText" or "Text"
	local title = options.Title or options.Text or "Button"

	local button = Create("TextButton", {
		Name = "Button",
		Size = size,
		LayoutOrder = order or 1,
		Theme = { BackgroundColor3 = backgroundKey },
		Parent = parent,
	}, { Util.Corner("Element"), Util.Stroke(primary and "Accent" or "Border") })
	local stroke = button:FindFirstChildOfClass("UIStroke")
	local holder = Create("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Parent = button,
	}, { Util.List("Horizontal", 6, "Center", "Center") })
	Icons.Create(options.Icon, 14, textKey, { LayoutOrder = 1, Parent = holder })
	local label = Text({
		Text = title,
		TextSize = 13,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 2,
		Theme = { TextColor3 = textKey },
		Parent = holder,
	})

	button.MouseEnter:Connect(function()
		if primary then
			Util.Tween(button, { BackgroundTransparency = 0.15 }, 0.12)
		else
			Theme.Set(button, "BackgroundColor3", "ElementHover", 0.12)
		end
	end)
	button.MouseLeave:Connect(function()
		if primary then
			Util.Tween(button, { BackgroundTransparency = 0 }, 0.12)
		else
			Theme.Set(button, "BackgroundColor3", "Element", 0.12)
		end
	end)

	local confirming = false
	local token = 0
	button.MouseButton1Click:Connect(function()
		if element.Locked then
			return
		end
		if options.Confirm and not confirming then
			confirming = true
			token = token + 1
			local current = token
			label.Text = options.ConfirmText or Style.Strings.Confirm
			Theme.Set(stroke, "Color", "Warning", 0.12)
			task.delay(2.5, function()
				if confirming and token == current then
					confirming = false
					label.Text = title
					Theme.Set(stroke, "Color", primary and "Accent" or "Border", 0.12)
				end
			end)
			return
		end
		confirming = false
		label.Text = title
		Theme.Set(stroke, "Color", "Accent", 0.05)
		task.delay(0.18, function()
			Theme.Set(stroke, "Color", primary and "Accent" or "Border", 0.25)
		end)
		Library:_SafeCall(options.Callback)
	end)

	return button, label, function(newTitle)
		title = newTitle
		label.Text = newTitle
	end
end

function Mixin:AddButton(a, b)
	local options
	if typeof(a) == "table" then
		options = a
	else
		options = { Title = a, Callback = b }
	end
	local element = Base.New(self, "Button", nil, options)
	local button, label, setTitle = BuildButton(element, element.Inner, options, UDim2.new(1, 0, 0, options.Height or Style.ElementHeight), 1)
	element.Button = button
	element.TitleLabel = label
	Base.Desc(element, element.Inner, 2)

	function element:SetTitle(text)
		self.Title = text
		setTitle(text)
		return self
	end

	function element:Fire()
		Library:_SafeCall(self.Callback)
	end

	return element:_Finish()
end

function Mixin:AddButtonRow(buttons, options)
	options = options or {}
	local titles = {}
	for _, info in ipairs(buttons) do
		table.insert(titles, info.Title or info.Text or "")
	end
	options.Title = options.Title or table.concat(titles, " ")
	local element = Base.New(self, "ButtonRow", nil, options)
	local row = Create("Frame", {
		Name = "Buttons",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, options.Height or Style.ElementHeight),
		LayoutOrder = 1,
		Parent = element.Inner,
	}, { Util.List("Horizontal", 6) })

	local count = math.max(#buttons, 1)
	local gap = 6 * (count - 1) / count
	element.Buttons = {}
	for index, info in ipairs(buttons) do
		local button = BuildButton(element, row, info, UDim2.new(1 / count, -gap, 1, 0), index)
		element.Buttons[index] = button
	end
	Base.Desc(element, element.Inner, 2)
	return element:_Finish()
end

return true
