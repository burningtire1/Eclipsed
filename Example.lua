--[[
    EclipsedUI Example Script
    Demonstrates the full sleek dark hub layout and all UI components.
]]

local EclipsedUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/burningtire1/Eclipsed/main/init.lua"))()

local Window = EclipsedUI:CreateWindow({
    Title = "Eclipsed",
    Version = "v1.0.0",
    Icon = "zap",
    ToggleKey = Enum.KeyCode.RightShift,
    User = {
        Name = "ra**********",
        Plan = "Free"
    }
})

-- Categories
local MainCat = Window:CreateCategory("Main")
local OffenseCat = Window:CreateCategory("Offense")
local DefenseCat = Window:CreateCategory("Defense")

-- Tabs
local HomeTab = MainCat:CreateTab({ Name = "Home", Icon = "home" })
local InfoTab = MainCat:CreateTab({ Name = "Info", Icon = "info" })
local SafetyTab = MainCat:CreateTab({ Name = "Safety", Icon = "shield" })
local LiveTab = MainCat:CreateTab({ Name = "Live", Icon = "flame" })
local BuildsTab = MainCat:CreateTab({ Name = "Builds", Icon = "clipboard", Badge = 1 })

local ShootingTab = OffenseCat:CreateTab({ Name = "Shooting", Icon = "crosshair" })
local MeterTab = OffenseCat:CreateTab({ Name = "Meter", Icon = "gauge" })
local DribblingTab = OffenseCat:CreateTab({ Name = "Dribbling", Icon = "sparkles" })
local CombosTab = OffenseCat:CreateTab({ Name = "Combos", Icon = "layers" })

-- Home Tab Sections (Left & Right)
local StatusSec = HomeTab:CreateSection({ Name = "Status", Icon = "clock", Side = "Right" })
local Stats = StatusSec:AddStatGrid({
    { Label = "session", Value = "18s" },
    { Label = "features on", Value = "38" },
    { Label = "fps", Value = "111" },
    { Label = "ping", Value = "52 ms" },
    { Label = "players", Value = "1 / 50" },
})

local ServerSec = HomeTab:CreateSection({ Name = "Recent Servers", Icon = "server", Side = "Right" })
ServerSec:AddDropdown({
    Name = "Server",
    Options = { "None yet", "US-East #104", "EU-West #22" },
    Default = "None yet",
    Callback = function(val)
        print("Selected server:", val)
    end
})
ServerSec:AddButton({
    Name = "Join Server",
    Callback = function()
        Window:Notify({
            Title = "Server",
            Description = "Joining selected server...",
            Icon = "server",
            Duration = 3
        })
    end
})

local TipSec = HomeTab:CreateSection({ Name = "Tip", Icon = "lightbulb", Side = "Right" })
TipSec:AddParagraph({
    Text = "Your settings save themselves. There's nothing to press."
})

-- Shooting Tab (Showcasing all interactive controls)
local AimSec = ShootingTab:CreateSection({ Name = "Auto Green & Aim", Icon = "crosshair", Side = "Left" })
AimSec:AddToggle({
    Name = "Auto Green",
    Default = true,
    Callback = function(v) print("Auto Green:", v) end
})
AimSec:AddSlider({
    Name = "Release Timing",
    Min = 0,
    Max = 100,
    Default = 65,
    Increment = 1,
    Suffix = "%",
    Callback = function(v) print("Timing:", v) end
})
AimSec:AddDropdown({
    Name = "Shot Type",
    Options = { "Jumpshot", "Fadeaway", "Layup", "Dunk" },
    Default = "Jumpshot",
    Callback = function(v) print("Shot Type:", v) end
})
AimSec:AddMultiDropdown({
    Name = "Active Zones",
    Options = { "Corner 3", "Wing 3", "Top of Key", "Mid-Range", "Paint" },
    Default = { "Corner 3", "Top of Key" },
    Callback = function(list) print("Zones:", table.concat(list, ", ")) end
})
AimSec:AddKeybind({
    Name = "Quick Shoot Key",
    Default = Enum.KeyCode.E,
    Callback = function(key)
        print("Pressed:", key.Name)
    end
})

local ConfigSec = ShootingTab:CreateSection({ Name = "Custom Config", Icon = "sliders", Side = "Right" })
ConfigSec:AddInput({
    Name = "Config Name",
    Placeholder = "e.g. Comp 3v3",
    Callback = function(text)
        print("Config:", text)
    end
})
ConfigSec:AddButton({
    Name = "Test Notification",
    Callback = function()
        Window:Notify({
            Title = "EclipsedUI",
            Description = "All systems operational!",
            Icon = "bell",
            Duration = 3
        })
    end
})
