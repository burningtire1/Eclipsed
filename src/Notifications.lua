--[[
	Notifications
	Eclipsed:Notify({
		Title = "Saved",
		Content = "Your config was saved.",
		Type = "Info" | "Success" | "Warning" | "Error",
		Duration = 5,                 -- seconds, false/0 = stays until clicked
		Icon = "bell",                -- overrides the type icon
	})
	Eclipsed:Notify("Title", "Content", 5)   -- short form

	Returns { Dismiss = function() end }.
]]

local Library = require("Library")
local Services = require("Services")
local Theme = require("Theme")
local Style = require("Style")
local Util = require("Util")
local Icons = require("Icons")

local Create, Text, Tween = Util.Create, Util.Text, Util.Tween

-- Colour = theme key, icon comes from Style.Icons[type]
local TYPES = {
	Info = "Accent",
	Success = "Success",
	Warning = "Warning",
	Error = "Error",
}

local counter = 0

local function GetHolder()
	local holder = Library._notifyHolder
	if holder and holder.Parent then
		return holder
	end
	local gui = Create("ScreenGui", {
		Name = "EclipsedNotifications",
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 200,
	})
	Services.ProtectGui(gui)
	Library._overlay = gui
	local position = Style.NotificationPosition
	local right = string.find(position, "Right", 1, true) ~= nil
	local bottom = string.find(position, "Bottom", 1, true) ~= nil
	holder = Create("Frame", {
		Name = "Holder",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(right and 1 or 0, bottom and 1 or 0),
		Position = UDim2.new(right and 1 or 0, right and -16 or 16, bottom and 1 or 0, bottom and -16 or 16),
		Size = UDim2.new(0, Style.NotificationWidth, 1, -32),
		Parent = gui,
	}, { Util.List("Vertical", 8, right and "Right" or "Left", bottom and "Bottom" or "Top") })
	Library._notifyFromRight = right
	Library._notifyHolder = holder
	return holder
end

function Library:Notify(options, content, duration)
	if self.Unloaded then
		return { Dismiss = function() end }
	end
	if typeof(options) ~= "table" then
		options = { Title = tostring(options), Content = content, Duration = duration }
	end
	local holder = GetHolder()
	local typeName = TYPES[options.Type or "Info"] and (options.Type or "Info") or "Info"
	local kind = { Color = TYPES[typeName], Icon = Style.Icons[typeName] }
	local hidden = Library._notifyFromRight == false and UDim2.new(-1, -40, 0, 0) or UDim2.new(1, 40, 0, 0)
	counter = counter + 1

	local wrapper = Create("Frame", {
		Name = "Notification",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = counter,
		Parent = holder,
	})
	local card = Create("TextButton", {
		Name = "Card",
		Position = hidden,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Theme = { BackgroundColor3 = "Section" },
		Parent = wrapper,
	}, { Util.Corner("Section"), Util.Stroke("Border"), Util.Padding(12, 14, 42, 14) })

	Icons.Create(options.Icon or kind.Icon, 18, kind.Color, {
		Position = UDim2.fromOffset(-30, 0),
		Parent = card,
	})

	local body = Create("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = card,
	}, { Util.List("Vertical", 3) })
	Text({
		Text = tostring(options.Title or "Notification"),
		FontFace = Util.Fonts.SemiBold,
		TextSize = 14,
		TextWrapped = true,
		Size = UDim2.new(1, 0, 0, 16),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1,
		Parent = body,
	})
	if options.Content and options.Content ~= "" then
		Text({
			Text = tostring(options.Content),
			FontFace = Util.Fonts.Regular,
			TextSize = 13,
			TextWrapped = true,
			RichText = true,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 2,
			Theme = { TextColor3 = "SubText" },
			Parent = body,
		})
	end

	local track = Create("Frame", {
		Name = "Timer",
		BackgroundTransparency = 1,
		Position = UDim2.new(0, -34, 1, 8),
		Size = UDim2.new(1, 40, 0, 2),
		Parent = card,
	})
	local bar = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		Theme = { BackgroundColor3 = kind.Color },
		Parent = track,
	}, { Util.Round() })

	local dismissed = false
	local function Dismiss()
		if dismissed then
			return
		end
		dismissed = true
		Tween(card, { Position = hidden }, 0.25, Style.EasingStyle, Enum.EasingDirection.In)
		task.delay(Style.Duration(0.25) + 0.01, function()
			wrapper:Destroy()
		end)
	end

	card.MouseButton1Click:Connect(Dismiss)
	Tween(card, { Position = UDim2.new(0, 0, 0, 0) }, 0.35)

	local seconds = options.Duration
	if seconds == nil then
		seconds = Style.NotificationDuration
	end
	if seconds and seconds > 0 then
		Tween(bar, { Size = UDim2.fromScale(0, 1) }, seconds, Enum.EasingStyle.Linear)
		task.delay(seconds, Dismiss)
	else
		bar.Visible = false
	end

	return { Dismiss = Dismiss }
end

return true
