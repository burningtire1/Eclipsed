# EclipsedUI Documentation

A sleek, modular, dark-obsidian Roblox Luau UI library designed for GitHub hosting and easy maintenance.

---

## 1. Quick Start (GitHub)

Upload this repository to GitHub, update `BaseURL` in `init.lua` to point to your repo's raw URL, and load it:

```lua
local EclipsedUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/burningtire1/Eclipsed/main/init.lua"))()
```

---

## 2. Creating a Window & Themes

```lua
local Window = EclipsedUI:CreateWindow({
    Title = "Eclipsed",
    Version = "v1.0.0",
    Icon = "zap",
    Theme = "Obsidian", -- "Obsidian" | "Midnight" | "Crimson" | "Emerald" | "Violet" | custom table
    ToggleKey = Enum.KeyCode.RightShift,
    Size = UDim2.fromOffset(820, 540),
    User = {
        Name = "ra**********",
        Plan = "Free"
    }
})
```

### Built-in Theme Presets
- `Obsidian` (Default matte dark + crisp white accent)
- `Midnight` (Deep navy + sky blue accent)
- `Crimson` (Dark charcoal + rose red accent)
- `Emerald` (Deep forest + mint green accent)
- `Violet` (Dark plum + lavender accent)

You can also pass a partial or full custom table to `Theme = { Accent = Color3.fromRGB(255, 120, 0) }`.

---

## 3. Categories, Tabs & Sections

```lua
local MainCat = Window:CreateCategory("Main")

local HomeTab = MainCat:CreateTab({
    Name = "Home",
    Icon = "home",
    Badge = 1 -- optional
})

local LeftSec = HomeTab:CreateSection({
    Name = "General",
    Icon = "settings",
    Side = "Left" -- "Left" or "Right"
})
```

---

## 4. Components

### Toggle
```lua
local t = LeftSec:AddToggle({
    Name = "Auto Green",
    Default = true,
    Callback = function(state)
        print("Toggle:", state)
    end
})
t:Set(false)
```

### Slider
```lua
local s = LeftSec:AddSlider({
    Name = "Release Timing",
    Min = 0,
    Max = 100,
    Default = 65,
    Increment = 1,
    Suffix = "%",
    Callback = function(val)
        print("Slider:", val)
    end
})
s:Set(80)
```

### Dropdown (Single & Multi-Select)
```lua
local d = LeftSec:AddDropdown({
    Name = "Shot Type",
    Options = { "Jumpshot", "Fadeaway", "Layup" },
    Default = "Jumpshot",
    Callback = function(val)
        print("Selected:", val)
    end
})

local md = LeftSec:AddMultiDropdown({
    Name = "Active Zones",
    Options = { "Corner 3", "Wing 3", "Top of Key" },
    Default = { "Corner 3" },
    Callback = function(list)
        print("Zones:", table.concat(list, ", "))
    end
})
```

### Keybind
```lua
local kb = LeftSec:AddKeybind({
    Name = "Quick Shoot",
    Default = Enum.KeyCode.E,
    Callback = function(key)
        print("Pressed:", key.Name)
    end
})
```

### ColorPicker
```lua
local cp = LeftSec:AddColorPicker({
    Name = "ESP Color",
    Default = Color3.fromRGB(96, 165, 250),
    Callback = function(color)
        print("Color:", color)
    end
})
```

### Button & Input
```lua
LeftSec:AddButton({
    Name = "Join Server",
    Callback = function()
        print("Clicked!")
    end
})

LeftSec:AddInput({
    Name = "Config Name",
    Placeholder = "e.g. Comp 3v3",
    Callback = function(text, enterPressed)
        print("Input:", text)
    end
})
```

### StatGrid & Paragraph
```lua
local stats = LeftSec:AddStatGrid({
    { Label = "session", Value = "18s" },
    { Label = "fps", Value = "111" },
    { Label = "ping", Value = "52 ms" },
})
stats.fps:Set("144")

LeftSec:AddParagraph({
    Text = "Your settings save themselves. There's nothing to press."
})
```

---

## 5. Notifications

```lua
Window:Notify({
    Title = "EclipsedUI",
    Description = "Config loaded successfully.",
    Icon = "bell",
    Duration = 3.5
})
```

---

## 6. Icons

All icons in `Icons/` (`Basics.lua`, `Combat.lua`, `Tools.lua`, `UI.lua`) are loaded automatically. Pass any icon name (e.g. `"swords"`, `"pickaxe"`, `"money"`, `"aim"`, `"shield"`) or a custom `rbxassetid://` / `http` URL.
