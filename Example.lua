--[[
	Eclipsed example: shows every element and feature.
	Run this in your executor.
]]

local Eclipsed = loadstring(game:HttpGet("https://raw.githubusercontent.com/burningtire1/Eclipsed/main/dist/Eclipsed.lua"))()

-- Optional: tweak anything in Style before building the window.
Eclipsed:SetStyle({
	WindowRadius = 10,
	AnimationSpeed = 1,
	NotificationPosition = "BottomRight",
	Strings = { Search = "search..." },
})

local Window = Eclipsed:CreateWindow({
	Title = "Eclipsed",
	Subtitle = "v" .. Eclipsed.Version,
	Size = UDim2.fromOffset(740, 500),
	Theme = "Onyx",
	ToggleKey = Enum.KeyCode.RightShift,
	ConfigFolder = "Eclipsed/Example",
	Watermark = true,
	User = { Plan = "Free" },
})

--// Main ------------------------------------------------------------------------------------

local Main = Window:AddCategory("Main")
local Home = Main:AddTab({ Title = "Home", Icon = "house" })
local MainMenu = Main:AddTab({ Title = "Main Menu", Icon = "log-in" })

-- Home: profile + live status (like the second screenshot)
local Profile = Home:AddSection({ Title = "Profile", Icon = "user", Side = "Left" })
Profile:AddImage({ Image = nil --[[ put an image asset id here ]], Height = 90, Caption = "PROFILE" })
Profile:AddTable({
	Columns = { "What", "Now" },
	Widths = { 0.45, 0.55 },
	Rows = {
		{ "Coins", "31,800" },
		{ "Rep", "Starter · 0 XP" },
		{ "Login Streak", "Day 2" },
		{ "Season Pass", "Tier 0 · 0 XP" },
	},
})
Profile:AddTable({
	Columns = { "Daily Task", "Progress", "Level" },
	Widths = { 0.5, 0.25, 0.25 },
	Rows = {
		{ "Block 2 shots", "0/2", { Text = "Easy", Color = "Success" } },
		{ "Win 2 games", "0/2", { Text = "Easy", Color = "Success" } },
		{ "Score 80 points", "0/80", { Text = "Hard", Color = "Error" } },
	},
})

local Status = Home:AddSection({ Title = "Status", Icon = "activity", Side = "Right" })
local StatusTiles = Status:AddStats({
	Columns = 3,
	Items = {
		{ Id = "session", Title = "session", Value = "0s" },
		{ Id = "features", Title = "features on", Value = "0" },
		{ Id = "fps", Title = "fps", Value = "0" },
		{ Id = "ping", Title = "ping", Value = "0 ms" },
		{ Id = "players", Title = "players", Value = "0" },
	},
})

local started = os.clock()
task.spawn(function()
	while not Eclipsed.Unloaded do
		local on = 0
		for _, value in pairs(Eclipsed.Flags) do
			if value == true then
				on = on + 1
			end
		end
		StatusTiles:Set("session", math.floor(os.clock() - started) .. "s")
		StatusTiles:Set("features", on)
		StatusTiles:Set("fps", Eclipsed:GetFPS())
		StatusTiles:Set("ping", Eclipsed:GetPing() .. " ms")
		StatusTiles:Set("players", #game:GetService("Players"):GetPlayers() .. " / " .. game:GetService("Players").MaxPlayers)
		task.wait(1)
	end
end)

local Servers = Home:AddSection({ Title = "Recent Servers", Icon = "server", Side = "Right" })
Servers:AddDropdown("RecentServer", { Title = "Server", Values = {}, Placeholder = "None yet", Save = false })
Servers:AddButton({ Title = "Join Server", Callback = function()
	Eclipsed:Notify({ Title = "Servers", Content = "Pick a server first.", Type = "Warning" })
end })

local Tip = Home:AddSection({ Title = "Tip", Icon = "lightbulb", Side = "Right" })
Tip:AddLabel("Your settings save themselves. There's nothing to press.")

-- Main Menu (like the first screenshot)
local SaveSlot = MainMenu:AddSection({ Title = "Save Slot", Icon = "save", Side = "Left" })
SaveSlot:AddDropdown("Slot", { Title = "Slot", Description = "Which save to play on", Values = { "1", "2", "3" }, Default = "1" })
SaveSlot:AddToggle("AutoSelectSlot", { Title = "Auto Select Slot", Description = "Picks that save for you" })
SaveSlot:AddButton({ Title = "Select Slot", Description = "Picks that save now", Callback = function()
	Eclipsed:Notify({ Title = "Slot", Content = "Selected slot " .. tostring(Eclipsed.Flags.Slot), Type = "Success" })
end })

local Character = MainMenu:AddSection({ Title = "Character", Icon = "shuffle", Side = "Left" })
Character:AddButton({ Title = "Randomize Character", Description = "Rolls you a random look", Callback = function() end })

local Spins = MainMenu:AddSection({ Title = "Spins", Icon = "dices", Side = "Left" })
Spins:AddLabel("Spins left: -")
Spins:AddChipset("SpinTiers", { Title = "Tiers", Values = { "T1", "T2", "T3", "T4", "T5", "T6", "T7", "T8", "T9" }, Default = { "T1" } })
Spins:AddDropdown("SpinRaces", {
	Title = "Races",
	Description = "Stops once it lands one",
	Values = { "Human", "Elf", "Dwarf", "Orc", "Angel", "Demon" },
	Multi = true,
})
Spins:AddToggle("SpinRace", { Title = "Spin Race", Risky = true })

local Play = MainMenu:AddSection({ Title = "Play", Icon = "play", Side = "Right" })
Play:AddToggle("AutoPlay", { Title = "Auto Play", Description = "Joins a server for you" })
Play:AddToggle("SkipLoading", { Title = "Skip Loading Screen", Description = "Gets you past click to continue" })
Play:AddButton({ Title = "Play Now", Description = "Joins a server now", Style = "Primary", Callback = function() end })

local Private = MainMenu:AddSection({ Title = "Private Server", Icon = "server", Side = "Right" })
Private:AddInput("ServerCode", { Title = "Server Code", Placeholder = "ABC1234", Description = "Your 7 letter code", MaxLength = 7 })
Private:AddToggle("AutoJoinPrivate", { Title = "Auto Join Private Server", Description = "Joins your code for you" })
Private:AddButton({ Title = "Join Private Server", Description = "Joins your code now", Callback = function() end })

--// Combat ----------------------------------------------------------------------------------

local CombatCategory = Window:AddCategory("Combat")
local Combat = CombatCategory:AddTab({ Title = "Combat", Icon = "sword" })
local Visuals = CombatCategory:AddTab({ Title = "Visuals", Icon = "eye" })

local Aim = Combat:AddSection({ Title = "Aim Assist", Icon = "crosshair", Side = "Left" })
local AimToggle = Aim:AddToggle("AimAssist", {
	Title = "Aim Assist",
	Description = "Hold the key to lock on",
	Callback = function(on)
		print("Aim assist:", on)
	end,
})
AimToggle:AddKeybind({ Default = Enum.KeyCode.E, Mode = "Hold" })
Aim:AddSlider("AimFov", { Title = "FOV", Min = 10, Max = 360, Default = 90, Suffix = "°", DependsOn = { "AimAssist", true } })
Aim:AddSlider("AimSmooth", { Title = "Smoothness", Min = 0, Max = 1, Increment = 0.05, Default = 0.35, DependsOn = { "AimAssist", true } })
Aim:AddDropdown("AimPart", { Title = "Target Part", Values = { "Head", "Torso", "Closest" }, Default = "Head", DependsOn = { "AimAssist", true } })

local Movement = Combat:AddSection({ Title = "Movement", Icon = "gauge", Side = "Right" })
Movement:AddToggle("SpeedEnabled", { Title = "Speed", Style = "Switch" }):AddKeybind({ Default = Enum.KeyCode.X })
Movement:AddSlider("WalkSpeed", {
	Title = "Walk Speed",
	Min = 16,
	Max = 120,
	Default = 16,
	Callback = function(value)
		local character = game:GetService("Players").LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid and Eclipsed.Flags.SpeedEnabled then
			humanoid.WalkSpeed = value
		end
	end,
})
Movement:AddKeybind("DashKey", { Title = "Dash", Default = Enum.KeyCode.Q, Callback = function()
	print("Dash!")
end })
Movement:AddToggle("Fly", { Title = "Fly", Locked = true, LockedReason = "Premium only" })

local Target = Combat:AddSection({ Title = "Target", Icon = "user-round", Side = "Right" })
Target:AddDropdown("TargetPlayer", { Title = "Player", SpecialType = "Player", AllowNull = true, Save = false })
Target:AddButtonRow({
	{ Title = "Teleport", Callback = function() end },
	{ Title = "Spectate", Callback = function() end },
})

-- Section with a toggle in its header; everything inside depends on it
local Esp = Visuals:AddSection({
	Title = "ESP",
	Icon = "scan-eye",
	Side = "Left",
	Toggle = { Flag = "EspEnabled", Default = false, Callback = function(on)
		print("ESP:", on)
	end },
})
Esp:AddToggle("EspBoxes", { Title = "Boxes", DependsOn = { "EspEnabled", true } }):AddColorPicker({ Default = Color3.fromRGB(167, 139, 250) })
Esp:AddToggle("EspNames", { Title = "Names", DependsOn = { "EspEnabled", true } }):AddColorPicker({ Default = Color3.new(1, 1, 1) })
Esp:AddToggle("EspFill", { Title = "Fill", DependsOn = { "EspEnabled", true } })
Esp:AddToggle("EspFillRGB", { Title = "Rainbow Fill", DependsOn = { { "EspEnabled", true }, { "EspFill", true } } })
Esp:AddDivider({ Text = "Fill", DependsOn = { { "EspEnabled", true }, { "EspFill", true } } })
-- compound condition as a function: fill on and rainbow off
Esp:AddColorPicker("EspFillColor", {
	Title = "Fill Color",
	Default = Color3.fromRGB(244, 63, 94),
	Transparency = 0.5,
	Condition = function()
		return Eclipsed.Flags.EspEnabled and Eclipsed.Flags.EspFill and not Eclipsed.Flags.EspFillRGB
	end,
})

local World = Visuals:AddSection({ Title = "World", Icon = "sun", Side = "Right" })
World:AddSlider("ClockTime", { Title = "Time of Day", Min = 0, Max = 24, Increment = 0.5, Default = 14 })
World:AddProgress({ Title = "Season Pass", Value = 42, Max = 100 })
World:AddDivider("Info")
World:AddParagraph({ Title = "About Visuals", Content = "Colors save with your config. Right-click a keybind chip to change its mode." })

--// Settings ----------------------------------------------------------------------------------

Window:AddSettingsTab({ Category = "Other" })

Eclipsed:OnUnload(function()
	print("Eclipsed unloaded, clean up your features here.")
end)

Eclipsed:Notify({ Title = "Eclipsed", Content = "Loaded. Press <b>RShift</b> to toggle the menu.", Type = "Success" })
