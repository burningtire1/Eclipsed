# Eclipsed API Reference

This is the complete reference for every object, option and method. For a quick tour, read the [README](../README.md). For a runnable demo, see [Example.lua](../Example.lua).

## Contents

1. [Loading](#loading)
2. [How it fits together](#how-it-fits-together)
3. [Window](#window)
4. [Categories, tabs and sections](#categories-tabs-and-sections)
5. [Elements: shared options and methods](#elements-shared-options-and-methods)
6. [Value elements](#value-elements): Toggle, Slider, Dropdown, Chipset, Input, Keybind, ColorPicker
7. [Action and display elements](#action-and-display-elements): Button, ButtonRow, Label, Paragraph, Divider, Spacer, Table, Stats, Image, Progress
8. [Panels](#panels)
9. [Dialogs](#dialogs)
10. [Notifications](#notifications)
11. [Flags and Options](#flags-and-options)
12. [Configs and auto save](#configs-and-auto-save)
13. [Settings tab](#settings-tab)
14. [Themes](#themes)
15. [Style](#style)
16. [Icons and logo](#icons-and-logo)
17. [Library functions](#library-functions)
18. [Unloading](#unloading)
19. [Troubleshooting](#troubleshooting)

---

## Loading

```lua
local Eclipsed = loadstring(game:HttpGet("https://raw.githubusercontent.com/burningtire1/Eclipsed/main/dist/Eclipsed.lua"))()
```

`Eclipsed` is the library table. Everything below starts from it.

GitHub caches the raw file for up to 5 minutes after a push. To load an exact version that never goes stale, replace `main` with a commit hash.

---

## How it fits together

```
Eclipsed (library)
└── Window                 Eclipsed:CreateWindow({...})
    ├── Category           Window:AddCategory("Main")          collapsible sidebar group
    │   └── Tab            Category:AddTab({...})
    │       └── Section    Tab:AddSection({...})               a card in the left or right column
    │           └── Element  Section:AddToggle(...), AddSlider(...), ...
    ├── Tab                Window:AddTab({...})                a tab with no category
    └── Panel              Window:AddPanel({...})              floating card; holds the same elements
```

Rules worth knowing:

* **Value elements need a flag** (a unique string id). The flag is how the value is saved, read (`Eclipsed.Flags[flag]`) and looked up (`Eclipsed.Options[flag]`).
* **Saving is automatic.** Saved values are applied while each element is created, so you never call `Load()` yourself.
* **Callbacks run in their own thread.** They can yield (`task.wait`), and an error inside one shows a toast instead of breaking the UI.
* **`Set` fires the callback.** Pass `true` as the second argument (`silent`) to update the value without calling it.
* **Style is read when things are built.** Call `Eclipsed:SetStyle` before `CreateWindow`. Theme colours can change at any time.

---

## Window

```lua
local Window = Eclipsed:CreateWindow(options)
```

| Option | Type | Default | Description |
|---|---|---|---|
| `Title` | string | `"Eclipsed"` | Sidebar title, also the breadcrumb root for tabs without a category |
| `Subtitle` | string | `"v<version>"` | Small text under the title |
| `Icon` | string | nil | Molto icon name for the header, tinted with the accent colour. Overrides `Logo` |
| `Logo` | id / URL / false | nil | nil = built-in Eclipsed logo. Asset id or image URL = custom image. `false` = no logo |
| `Size` | UDim2 / Vector2 | `720 x 480` | Window size in pixels |
| `MinSize` | Vector2 | `560 x 380` | Smallest size when resizing |
| `SidebarWidth` | number | `196` | Sidebar width in pixels |
| `Theme` | string / table | `"Onyx"` | Preset name or custom colour table. A theme the user picked in the settings tab overrides it |
| `Accent` | Color3 | nil | Overrides the theme's accent colour |
| `ToggleStyle` | string | `"Checkbox"` | Default toggle look: `"Checkbox"` or `"Switch"` |
| `ToggleKey` | KeyCode / string | `RightShift` | Key that opens and closes the menu |
| `Scale` | number | `1` | UI scale multiplier |
| `AutoScale` | boolean | `true` | Shrinks the window to fit small screens |
| `Resizable` | boolean | `true` | Shows the resize grip in the bottom-right corner |
| `Search` | boolean | `true` | Shows the search box |
| `SearchWidth` | number | `Style.SearchWidth` | Search box width |
| `Watermark` | bool / table | `false` | `true`, or `{ Enabled, Text, Game, FPS, Ping, Time, TimeFormat }` |
| `KeybindList` | boolean | `false` | Shows the keybind list overlay at start |
| `MobileButton` | boolean | auto | Floating toggle button. Defaults to on for touch devices with no mouse |
| `MobileLayout` | boolean | auto | Phone layout (see [Phone layout](#phone-layout)). Defaults to on for touch devices with no mouse; `true` forces it (handy for testing on PC), `false` turns it off |
| `MobileSidebarWidth` | number | 60 | Width of the icon-only sidebar in the phone layout |
| `User` | table / false | `{}` | Profile footer: `{ Name, Plan, Status, Avatar, UserId, Mask = true }`. `false` hides it |
| `ConfigFolder` | string | `"Eclipsed/<PlaceId>"` | Where configs are saved |
| `SaveConfig` | boolean | `true` | Turns the whole save system on or off |
| `AutoSave` | boolean | `true` | Default for auto save. The user's choice in the settings tab wins |
| `AutoLoad` | boolean | `true` | Loads the autoload config on start |
| `IconProvider` | string | `"lucide"` | Molto icon set: lucide, tabler, heroicons, phosphor, solar, material, fluent |
| `Font` | string | Builder Sans | Font family json path |
| `Style` | table | nil | Style overrides, the same as calling `Eclipsed:SetStyle` |
| `ReplacePrevious` | boolean | `true` | Running a script again destroys the old window with the same title |
| `DisplayOrder` | number | `50` | ScreenGui display order |
| `SingleColumnWidth` | number | `470` | Below this content width, sections stack in one column |

### Window methods

| Method | Description |
|---|---|
| `Window:AddCategory(title or { Title, Collapsed })` | Adds a collapsible sidebar group. Alias: `AddGroup` |
| `Window:AddTab(title or options)` | Adds a tab with no category |
| `Window:AddPanel(options)` | Adds a floating panel (see [Panels](#panels)) |
| `Window:AddSettingsTab(options)` | Adds the ready-made settings tab |
| `Window:SelectTab(tab)` | Switches to a tab |
| `Window:SetVisible(bool)` / `Window:Toggle()` | Shows or hides the window |
| `Window:SetToggleKey(key)` | Changes the menu key |
| `Window:SetScale(number)` | Sets the user scale (0.3 to 2) |
| `Window:SetTitle(text)` / `Window:SetSubtitle(text)` | Changes the header text |
| `Window:SetUser({ Name, Plan, Status, Avatar })` | Updates the profile footer |
| `Window:SetWatermarkVisible(bool)` / `IsWatermarkVisible()` / `SetWatermarkText(text)` | Watermark control |
| `Window:SetKeybindListVisible(bool)` / `IsKeybindListVisible()` | Keybind list control |
| `Window:Dialog(options)` | Opens a modal dialog |
| `Window:Notify(...)` | Same as `Eclipsed:Notify` |
| `Window:OnUnload(fn)` | Same as `Eclipsed:OnUnload` |
| `Window:Destroy()` | Saves, then removes this window. Unloads the library if it was the last window |

Fields: `Window.Config` (the [config manager](#configs-and-auto-save)), `Window.Tabs`, `Window.Categories`, `Window.Panels`, `Window.ActiveTab`, `Window.Visible`, `Window.ToggleKey`.

---

## Categories, tabs and sections

```lua
local Main = Window:AddCategory("Main")
local Home = Main:AddTab({ Title = "Home", Icon = "house" })
local Loose = Window:AddTab("Loose Tab")

local Section = Home:AddSection({ Title = "Profile", Icon = "user", Side = "Left" })
```

**Category:** `AddTab(options)`, `SetCollapsed(bool)`, `SetVisible(bool)`. Fields: `Title`, `Tabs`.

**Tab options:** `Title`, `Icon`, `Badge` (number or text shown on the right), `EmptyText` (shown when a search finds nothing).
**Tab methods:** `AddSection(options)`, `AddLeftSection(options)`, `AddRightSection(options)`, `Select()`, `SetTitle(text)`, `SetBadge(value or nil)`, `SetVisible(bool)`. The first tab created is selected automatically.

**Section options:**

| Option | Default | Description |
|---|---|---|
| `Title` | `"Section"` | Header text |
| `Icon` | nil | Molto icon name |
| `Side` | auto | `"Left"` or `"Right"`. Defaults to whichever column has fewer sections |
| `Collapsible` | `true` | Clicking the header collapses it |
| `Collapsed` | `false` | Starts collapsed |
| `Toggle` | nil | Puts a toggle in the header (see below) |
| `DependsOn` / `Condition` | nil | Hides the whole section unless the [condition](#conditions) passes |

**Section methods:** every element constructor, plus `SetTitle(text)`, `SetCollapsed(bool)`, `SetVisible(bool)`, `DependsOn(condition)`, `SetCondition(fn)`, `Clear()` (destroys all its elements) and `Destroy()` (removes the section; alias `Remove`).

**Extra section option:** `LayoutOrder` sets the position within the column. By default sections appear in the order they were created.

### Adding and removing sections at runtime

Sections can be created and destroyed at any time, for example one card per path:

```lua
local Paths = Main:AddTab({ Title = "Paths", Icon = "route" })
local cards = {}

local function AddPath(id)
	local card = Paths:AddSection({ Title = "Path " .. id, Icon = "map-pin" })
	card:AddDropdown("Path" .. id .. "_Spawn", { Title = "Spawn", Values = { "Bronze", "Silver" } })
	card:AddChipset("Path" .. id .. "_Pickaxes", { Title = "Required Pickaxes", Values = { "T1", "T2", "T3" } })
	card:AddButton({ Title = "Remove Path", Confirm = true, Callback = function()
		card:Destroy()                  -- or Paths:RemoveSection(card)
		cards[id] = nil
	end })
	cards[id] = card
end
```

`Tab:RemoveSection(section)` and `Tab:ClearSections()` work too. Destroying a section destroys its elements, so their flags leave `Eclipsed.Flags` and stop being saved. Use flags that include the section's id so each card keeps its own values.

### Section header toggle

```lua
local Play = Tab:AddSection({
	Title = "Play",
	Icon = "play",
	Toggle = {
		Flag = "Play",                   -- saved like any toggle
		Default = false,
		Style = "Switch",                -- or "Checkbox"
		HideContent = false,             -- true: the section body only shows while it's on
		Callback = function(enabled) end,
	},
})
Play.Toggle:Set(true)                    -- Play.Toggle is a normal toggle element
Play:AddToggle("Play_Highlight", { Title = "Highlight", DependsOn = { "Play", true } })
```

The header toggle has its own flag, so other elements can depend on it. Clicking the toggle doesn't collapse the section.

---

## Elements: shared options and methods

Value elements accept either form:

```lua
Section:AddToggle("MyFlag", { Title = "Thing" })
Section:AddToggle({ Flag = "MyFlag", Title = "Thing" })
```

### Options every element accepts

| Option | Description |
|---|---|
| `Title` | Main text. `Text` and `Name` also work |
| `Description` | Small grey text under the title. `Desc` also works |
| `Callback` | Called when the value changes (see each element for its arguments) |
| `Tooltip` | Text shown when hovering |
| `Visible` | `false` to start hidden |
| `Locked` | `true` to start locked (greyed out, not clickable) |
| `LockedReason` | Text on the lock overlay, e.g. `"Premium only"` |
| `DependsOn` | Only visible while the [condition](#conditions) passes |
| `Condition` | A function `() -> bool`; same as passing a function to `DependsOn` |
| `Save` | `false` to never save this element |
| `SaveTo` | `"config"` (default): saved per config. `"interface"`: shared by every config |
| `Risky` | `true` colours the title red |

### Methods every element has

| Method | Description |
|---|---|
| `:Get()` | Current value |
| `:Set(value, silent)` | Sets the value and fires the callback unless `silent` is `true` |
| `:OnChanged(fn)` | Adds another listener with the same arguments as `Callback` |
| `:SetTitle(text)` / `:SetDescription(text)` | Changes the text. `SetDesc` also works |
| `:SetVisible(bool)` | Shows or hides the element |
| `:SetLocked(bool, reason)` | Locks or unlocks the element |
| `:DependsOn(condition)` | Adds a [condition](#conditions) (all conditions must pass) |
| `:SetCondition(fn or nil)` | Replaces every condition with one function, or clears them |
| `:Destroy()` | Removes the element and its flag |

`GetValue` and `SetValue` are aliases for `Get` and `Set`.

These methods work on **every** element, display elements included. For example, a divider can be hidden with `Divider:SetVisible(false)` or `Section:AddDivider({ Text = "Advanced", DependsOn = { "ShowAdvanced", true } })`.

### Conditions

`DependsOn` (on elements and sections) accepts any of these forms:

| Form | Visible when |
|---|---|
| `{ "Flag", value }` or `{ Flag = "Flag", Value = value }` | `Flags.Flag == value`. A missing `value` means `true` |
| `{ "Flag", { "A", "B" } }` | `Flags.Flag` is any listed value |
| `{ "Flag", function(v) return v > 50 end }` | The function returns true for that flag's value |
| `function() return ... end` | The function returns true. It is re-checked whenever any flag changes |
| `{ cond1, cond2, ... }` | Every condition passes (each one in any form above) |

```lua
-- compound: Highlight is on and RGB mode is off
Section:AddColorPicker("Play_HighlightColor", {
	Title = "Highlight Color",
	DependsOn = { { "Play_Highlight", true }, { "Play_HighlightRGB", false } },
})

-- same thing as a function
Section:AddColorPicker("Play_HighlightColor", {
	Title = "Highlight Color",
	Condition = function()
		return Eclipsed.Flags.Play_Highlight and not Eclipsed.Flags.Play_HighlightRGB
	end,
})
```

Function conditions are re-checked when any flag changes. If a function also reads something that isn't a flag, call `Eclipsed:RefreshConditions()` after that changes.

---

## Value elements

### Toggle

```lua
local Toggle = Section:AddToggle("AutoFarm", {
	Title = "Auto Farm",
	Description = "Farms the nearest mob",
	Default = false,
	Style = "Checkbox",              -- or "Switch"; defaults to the window's ToggleStyle
	Callback = function(value) end,  -- value: boolean
})
```

* Saved value: boolean.
* Methods: `Set(bool, silent)`, `Toggle()`.
* `Toggle:AddKeybind(options)` adds a key chip to the row and returns a [Keybind](#keybind). In `Toggle` mode the key flips the toggle; in `Hold` mode the toggle is on while the key is held. Its flag defaults to `<flag>_Keybind`.
* `Toggle:AddColorPicker(options)` adds a colour swatch to the row and returns a [ColorPicker](#colorpicker). Its flag defaults to `<flag>_Color`.

### Slider

```lua
Section:AddSlider("WalkSpeed", {
	Title = "Walk Speed",
	Min = 16, Max = 200, Default = 16,
	Increment = 1,                   -- or Rounding = <decimal places>
	Prefix = "", Suffix = " studs",
	CallbackOnRelease = false,       -- true: only fire when the mouse is released
	Callback = function(value) end,  -- value: number
})
```

* Saved value: number. Clicking the value box lets the user type an exact number.
* Methods: `Set(number, silent)`, `SetMin(n)`, `SetMax(n)`.

### Dropdown

```lua
Section:AddDropdown("Mode", {
	Title = "Mode",
	Values = { "Legit", "Blatant" },
	Default = "Legit",               -- a value, an index, or a list when Multi
	Multi = false,
	AllowNull = false,               -- single mode: clicking the selected value clears it
	Searchable = nil,                -- nil = automatic when there are more than 8 values
	Placeholder = "--",
	MaxHeight = 170,                 -- list height before it scrolls
	Height = nil,                    -- box height, defaults to Style.ElementHeight
	HideTitle = false,
	SpecialType = nil,               -- "Player" keeps Values in sync with the server
	IncludeLocal = false,            -- include yourself when SpecialType = "Player"
	Callback = function(value) end,  -- single: value or nil. Multi: list of values
})
```

* Saved value: the value, or a list of values when `Multi`.
* Methods: `Set(value or list, silent)`, `SetValues(list)` (alias `Refresh`), `AddValue(v)`, `RemoveValue(v)`, `Open()`, `Close()`.

### Chipset

A row of small pills that toggle with one click. They wrap onto more lines when needed, which makes them good for short options like `T1`–`T9`.

```lua
Section:AddChipset("Tiers", {
	Title = "Pickaxe Tiers",
	Values = { "T1", "T2", "T3", "T4", "T5", "T6", "T7", "T8", "T9" },
	Default = { "T1", "T2" },        -- a list when Multi; a single value otherwise
	Multi = true,                    -- false: only one chip at a time
	AllowNull = true,                -- single mode: clicking the selected chip clears it
	ChipHeight = 24, MinChipWidth = 34, Gap = 6,
	Callback = function(selected) end,  -- Multi: list of values. Single: value or nil
})
Section:AddDropdown("Tiers", { Style = "Chips", Values = {...} })   -- same thing
```

* Saved value: the list of selected values (or the single value).
* Methods: `Set(list or value, silent)`, `SetValues(list)` (alias `Refresh`), `AddValue(v)`, `RemoveValue(v)`, `SelectAll()`, `Clear()`.
* Alias: `AddChips`.

### Input

```lua
Section:AddInput("Code", {
	Title = "Server Code",
	Placeholder = "ABC1234",
	Default = "",
	Numeric = false,                 -- only numbers allowed; Get() returns a number (nil when empty)
	MaxLength = nil,
	Live = false,                    -- true: fire on every keystroke. false: on Enter / focus lost
	ClearOnFocus = false,
	Height = nil,
	HideTitle = false,
	Callback = function(value) end,
})
```

* Saved value: the text as a string.
* Aliases: `AddTextbox`, `AddTextBox`.

### Keybind

```lua
Section:AddKeybind("Dash", {
	Title = "Dash",
	Default = Enum.KeyCode.Q,        -- KeyCode, a name like "Q" or "MouseButton2", or nil for none
	Mode = "Toggle",                 -- "Toggle", "Hold" or "Always"
	HideFromList = false,            -- hide from the keybind list overlay
	Callback = function(state) end,  -- runs on press (and on release in Hold mode)
	ChangedCallback = function(key) end, -- runs when the user rebinds
})
```

* The user clicks the chip and presses a key to rebind. Escape or Backspace clears it, and right-click cycles the mode.
* Keybinds are ignored while a text box is focused.
* Saved value: `{ Key = "Q", Mode = "Toggle" }`. `Get()` returns the key name.
* Methods: `Set(key, mode)`, `SetMode(mode)`, `GetState()` (whether it is currently on).

### ColorPicker

```lua
Section:AddColorPicker("EspColor", {
	Title = "ESP Color",
	Default = Color3.fromRGB(167, 139, 250),  -- Color3 or "#hex"
	Transparency = 0,                          -- leave out to hide the transparency bar
	Callback = function(color, transparency) end,
})
```

* Saved value: `{ Hex = "a78bfa", Transparency = 0 }`.
* Fields: `.Value` (Color3), `.Transparency` (number or nil).
* Methods: `Set(color or hex or { Color, Transparency }, transparency, silent)`, `SetOpen(bool)`.
* Alias: `AddColorpicker`.

---

## Action and display elements

None of these have flags, and none are saved.

### Button

```lua
Section:AddButton({
	Title = "Rejoin",
	Description = "Rejoins this server",
	Icon = "refresh-cw",
	Style = "Primary",               -- accent coloured; leave out for the normal look
	Confirm = false,                 -- true: the first click asks, the second click runs
	ConfirmText = "Click again to confirm",
	Height = nil,
	Callback = function() end,
})
Section:AddButton("Quick", function() end)  -- short form
```

Methods: `SetTitle(text)`, `Fire()`.

### ButtonRow

```lua
Section:AddButtonRow({
	{ Title = "Load", Callback = fn },
	{ Title = "Delete", Confirm = true, Callback = fn },
	{ Title = "Save", Style = "Primary", Callback = fn },
}, { Description = "optional", Height = 30 })
```

Each button accepts the same options as `AddButton`. They share the row width equally.

### Label

```lua
local Label = Section:AddLabel("Plain text, <b>rich text</b> works")
Section:AddLabel({ Text = "...", Color = "Accent", TextSize = 13, Align = "Center" })
```

`Color` is a theme key or a Color3. Methods: `SetText(text)` (alias `Set`), `SetColor(color)`.

### Paragraph

```lua
Section:AddParagraph({ Title = "About", Content = "Longer wrapped text." })
Section:AddParagraph("About", "Longer wrapped text.")
```

Methods: `SetTitle(text)`, `SetContent(text)`.

### Divider and Spacer

```lua
local Divider = Section:AddDivider()            -- a thin line
Section:AddDivider("Advanced")                  -- a line with centred text
Section:AddDivider({ Text = "Advanced", DependsOn = { "ShowAdvanced", true } })
Section:AddSpacer(8)                            -- empty space in pixels
Divider:SetVisible(false)                       -- like every element
```

### Table

```lua
local Table = Section:AddTable({
	Title = nil,
	Columns = { "Task", "Progress", "Level" },
	Widths = { 0.5, 0.25, 0.25 },      -- fractions that add up to 1
	Align = { "Left", "Left", "Right" },
	Rows = {
		{ "Win 2 games", "0/2", { Text = "Easy", Color = "Success" } },
	},
	RowHeight = 28,
	ShowHeader = true,
	Footer = true,                       -- shows a "3 rows" count
})
```

A cell is either a string or `{ Text, Color }`, where `Color` is a theme key or a Color3.
Methods: `AddRow(row)`, `SetRows(rows)`, `SetCell(row, column, value)`, `RemoveRow(row)`, `Clear()`.

### Stats

```lua
local Stats = Section:AddStats({
	Columns = 3,
	Height = 54,
	Items = {
		{ Id = "fps", Title = "fps", Value = "60" },
		{ Id = "ping", Title = "ping", Value = "40 ms", Color = "Success" },
	},
})
Stats:Set("fps", 144)            -- Set(id, value, newTitle?)
```

Methods: `Add(item)`, `Set(id, value, title)`, `Get(id)`.

### Image

```lua
Section:AddImage({
	Image = 1234567,                 -- asset id, "rbxassetid://...", or an image URL
	Height = 100,
	ScaleType = "Crop",
	Caption = "PROFILE",             -- bold text over a dark fade at the bottom
	AccentLine = true,               -- accent coloured line along the bottom
})
```

Methods: `SetImage(value)`, `SetCaption(text)`.

### Progress

```lua
local Bar = Section:AddProgress({
	Title = "Season Pass",
	Value = 40, Max = 100,
	Color = nil,                     -- theme key or Color3, defaults to the accent
	Format = function(value, max) return value .. "/" .. max end,  -- default: a percentage
})
Bar:SetValue(55)
```

Methods: `SetValue(n)` (alias `Set`), `SetMax(n)`.

---

## Panels

A panel is a floating, draggable card outside the window. It holds the same elements as a section.

```lua
local Panel = Window:AddPanel({
	Title = "Quick Toggles",
	Icon = "list-checks",
	Position = UDim2.fromOffset(20, 200),
	Width = 210,
	Closable = true,
	Collapsed = false,
	Visible = true,
	HideWithWindow = false,          -- true: hides when the menu is closed
})
Panel:AddToggle("ShowLevel", { Title = "Show Level", Default = true })
```

Methods: `SetVisible(bool)`, `Toggle()`, `SetCollapsed(bool)`, `SetTitle(text)`, `Destroy()`.

---

## Dialogs

```lua
local dialog = Window:Dialog({
	Title = "Reset everything?",
	Content = "This can't be undone.",
	Width = 320,
	Dismissable = true,              -- clicking the dark backdrop closes it
	Buttons = {
		{ Title = "Cancel" },
		{ Title = "Reset", Style = "Primary", Callback = function() end },
	},
})
dialog.Close()
```

Clicking any button closes the dialog, then runs that button's callback.

---

## Notifications

```lua
local note = Eclipsed:Notify({
	Title = "Saved",
	Content = "Your config was saved.",  -- rich text works
	Type = "Success",                     -- "Info", "Success", "Warning" or "Error"
	Duration = 5,                         -- seconds; false or 0 stays until clicked
	Icon = nil,                           -- overrides the icon for the type
})
note.Dismiss()

Eclipsed:Notify("Title", "Content", 5)     -- short form
```

Placement, width and default duration come from [Style](#style).

---

## Flags and Options

```lua
Eclipsed.Flags.AutoFarm          -- current value of the element with flag "AutoFarm"
Eclipsed.Options.AutoFarm        -- the element object itself
Eclipsed.Options.AutoFarm:Set(true)
```

Flags are global to the library, so use unique names. Creating a second element with the same flag replaces the first and prints a warning. The built-in settings tab uses flags that start with `Eclipsed_`.

---

## Configs and auto save

Files:

```
<ConfigFolder>/settings.json         { AutoLoad = "name" | false, AutoSave = bool, Interface = { flag = value } }
<ConfigFolder>/configs/<name>.json   { Version = 1, Saved = <time>, Flags = { flag = value } }
```

What happens:

1. When the window is created, the autoload config (`"default"` unless the user picked another) is read.
2. As each flagged element is created, its saved value is applied, which also fires its callback.
3. Every later change saves the active config about 0.6 seconds after the last change.
4. Elements with `SaveTo = "interface"` are stored in `settings.json` and shared by every config.
5. Saved values for flags that don't exist yet are kept, so elements created later still load.

The save system needs `writefile`, `readfile` and `isfile`. Without them it switches off and the settings tab explains why.

### `Window.Config` methods

| Method | Returns | Description |
|---|---|---|
| `Save(name?)` | ok, err | Saves to `name`, or to the active config |
| `Load(name)` | ok, err | Loads a config and makes it active |
| `Delete(name)` | ok | Deletes a config file |
| `List()` | list | Saved config names, sorted |
| `SetAutoLoad(name or false)` | ok | Chooses the config loaded on start |
| `GetAutoLoad()` | name or nil | |
| `SetAutoSave(bool)` | | Turns auto save on or off |
| `Export()` | json | The current state as a JSON string |
| `Import(json)` | ok, err | Applies a JSON string |
| `Flush()` | | Writes everything now (runs automatically on unload) |

Fields: `Current` (active config name), `Folder`, `Enabled`, `Meta`.

---

## Settings tab

```lua
local SettingsTab = Window:AddSettingsTab({
	Title = "Settings",
	Icon = "settings",
	Category = "Other",              -- a name (makes a new category) or a Category object; nil = no category
	Interface = true,                -- theme, accent, menu key, scale, auto scale, watermark, keybind list, error toasts
	Configs = true,                  -- create, load, overwrite, delete, autoload, auto save, copy as JSON
	Danger = true,                   -- unload button
	Themes = nil,                    -- list of theme names to offer; nil = all
})
SettingsTab:AddSection({ Title = "My Extra Settings" })  -- it's a normal tab
```

---

## Themes

Presets: `Onyx` (default), `Eclipse`, `Midnight`, `Crimson`, `Emerald`, `Amber`, `Rose`, `Daylight`.

```lua
Eclipsed:SetTheme("Midnight")
Eclipsed:SetAccent(Color3.fromRGB(255, 120, 80))
Eclipsed:SetThemeColor("Border", Color3.fromRGB(50, 50, 60))
Eclipsed:AddTheme("Mine", { Accent = Color3.fromRGB(0, 200, 255) })  -- missing keys copy Eclipse
local colors, name = Eclipsed:GetTheme()
local names = Eclipsed:GetThemes()
```

Theme changes recolour the open UI immediately.

| Key | Used for |
|---|---|
| `Background` | Window body |
| `Sidebar` | Sidebar, panels, watermark, tooltips |
| `Section` | Section cards, dialogs, notifications |
| `Element` | Buttons, inputs, dropdowns, slider tracks, unchecked boxes |
| `ElementHover` | Hovered buttons and dropdown rows |
| `Border` | Outlines and dividers |
| `Text` | Main text |
| `SubText` | Descriptions and inactive tabs |
| `Placeholder` | Placeholder text |
| `Accent` | Active tab, checked boxes, slider fill, highlights |
| `AccentText` | Text and icons drawn on top of the accent colour |
| `Success`, `Warning`, `Error` | Notification types, risky titles, table colours |

---

## Style

Style holds everything that isn't a colour. Set it **before** `CreateWindow`, either with `Eclipsed:SetStyle({...})` or with `CreateWindow({ Style = {...} })`. Only pass the fields you want to change. `Icons` and `Strings` merge key by key.

| Field | Default | Description |
|---|---|---|
| `WindowRadius`, `SectionRadius`, `ElementRadius`, `SmallRadius` | 10, 8, 6, 4 | Corner radii |
| `StrokeThickness` | 1 | Outline thickness |
| `HeaderHeight`, `FooterHeight`, `TopbarHeight` | 58, 64, 54 | Sidebar title area, profile area and top bar heights |
| `TabHeight`, `SectionHeaderHeight`, `ElementHeight` | 32, 40, 30 | Row heights |
| `SearchWidth` | 170 | Search box width |
| `LogoSize`, `MobileLogoSize` | 18, 20 | Logo size in the sidebar and on the mobile button |
| `RowPadding` | 0 | Extra top/bottom padding on toggle, keybind and colour rows |
| `MobileSidebarWidth`, `MobileSearchWidth`, `MobileMargin` | 60, 120, 8 | Phone layout: sidebar rail width, search width, gap to the screen edge |
| `MobileMaxSize` | 920x640 | Phone layout: largest window size (tablets get a centred window) |
| `Mobile` | table | Style values applied on top when the phone layout is on. Default `{ ElementHeight = 36, TabHeight = 40, SectionHeaderHeight = 44, TopbarHeight = 50, ElementSpacing = 12, RowPadding = 4, PagePadding = 12, ColumnGap = 10 }`. Change it with `SetStyle({ Mobile = { ElementHeight = 40 } })` |
| `PagePadding`, `ColumnGap`, `SectionSpacing`, `SectionPadding`, `ElementSpacing` | 16, 12, 12, 14, 10 | Spacing |
| `TextScale` | 1 | Multiplies every text size |
| `Font` | nil | Font family json path; nil = Builder Sans |
| `AnimationSpeed` | 1 | 2 = twice as fast, 0 = no animation |
| `EasingStyle` | Quint | Tween easing |
| `BackgroundTransparency` | 0 | Window and sidebar transparency |
| `Shadow`, `ShadowTransparency` | true, 0.45 | Window drop shadow |
| `TabIndicator` | true | Accent bar beside the active tab |
| `NotificationPosition` | `"BottomRight"` | Also `BottomLeft`, `TopRight`, `TopLeft` |
| `NotificationWidth`, `NotificationDuration` | 300, 5 | |
| `Icons` | table | Icons the UI itself uses: `Search, Minimize, Close, Chevron, Breadcrumb, Check, Lock, Keybinds, Panel, Info, Success, Warning, Error` |
| `Strings` | table | Every built-in text: `Search, NoResults, DropdownSearch, DropdownEmpty, MultiEmpty, Confirm, Locked, Keybinds, NoKeybinds, ReopenHint, ReopenHintMobile, CloseTitle, CloseContent, Cancel, Unload, Plan`. `%s` marks where a value is inserted |

---

## Phone layout

On touch-only devices (or with `MobileLayout = true`) the window switches to a phone layout when it is created:

- The window fills the screen inside the safe area (clear of the notch and Roblox's top-bar buttons), up to `Style.MobileMaxSize`, and re-fits when the phone rotates. It can't be dragged or resized.
- The sidebar becomes an icon-only rail. Tabs show just their icon; a tab with no icon shows the first two letters of its title. Badges become a small corner pip, categories become thin dividers, and the profile shows only the avatar. The breadcrumb shows only the tab name.
- Rows get taller (`Style.Mobile`), so toggles, buttons and dropdowns are easier to tap.
- Pages drop to one column automatically when the content area is narrow (portrait).
- Hover tooltips are turned off, and the floating reopen button is shown.

Give every tab an `Icon` so the rail stays readable. The layout is picked once, at `CreateWindow`.

```lua
local Window = Eclipsed:CreateWindow({ Title = "My Hub", MobileLayout = true }) -- preview the phone layout on PC
print(Window.Mobile) -- true when the phone layout is on
```

---

## Icons and logo

Icons come from [Molto](https://molto.pages.dev). Use plain kebab-case names from the active set, for example `"house"`, `"sword"`, `"settings"` or `"chevron-down"` in Lucide. Anywhere an icon is accepted, an asset id or `rbxassetid://` string also works.

```lua
Eclipsed.Icons.SetProvider("phosphor")   -- or set IconProvider in CreateWindow
```

If Molto can't load (for example in Studio, where `HttpGet` doesn't exist), icons are hidden and the layout closes up around them. An unknown icon name is simply hidden.

The default logo is drawn with frames, so it needs no download and works on every executor. To use your own logo, pass `Logo = <asset id or image URL>`. URLs need `getcustomasset`, and the downloaded image is cached in `Eclipsed/assets`.

---

## Library functions

| Function | Description |
|---|---|
| `Eclipsed:CreateWindow(options)` | Creates a window |
| `Eclipsed:Notify(options)` | Shows a notification |
| `Eclipsed:SetStyle(table)` | Changes style values |
| `Eclipsed:SetTheme(name or table)` | Applies a theme |
| `Eclipsed:AddTheme(name, colors)` | Registers a theme |
| `Eclipsed:GetThemes()` | Theme names |
| `Eclipsed:GetTheme()` | Current colours and theme name |
| `Eclipsed:SetAccent(color)` | Changes the accent colour |
| `Eclipsed:SetThemeColor(key, color)` | Changes one theme colour |
| `Eclipsed:GetFPS()` / `Eclipsed:GetPing()` | Live numbers (the FPS updates while a window exists) |
| `Eclipsed:OnUnload(fn)` | Runs `fn` when the library unloads |
| `Eclipsed:RefreshConditions()` | Re-checks every `DependsOn` / `Condition` |
| `Eclipsed:Unload()` | Saves, then removes everything. Alias: `Destroy` |

Fields: `Version`, `Flags`, `Options`, `Windows`, `Unloaded`, `NotifyOnError` (show error toasts), `Logo`, `Icons`, `Style`, `Theme`, `Util`.

---

## Unloading

Unloading happens when the user clicks the close button and confirms, clicks Unload in the settings tab, your code calls `Eclipsed:Unload()`, or the script runs again (the old window is replaced).

When it happens, the library:

1. runs every `OnUnload` function (turn your features off here),
2. saves configs,
3. disconnects every connection and destroys every GUI.

```lua
Eclipsed:OnUnload(function()
	-- stop loops, restore WalkSpeed, remove ESP drawings...
end)
```

Check `Eclipsed.Unloaded` in your own loops so they stop.

---

## Troubleshooting

| Problem | Fix |
|---|---|
| Changes I pushed don't show up | GitHub caches the raw file for up to 5 minutes. Wait, or load a commit hash instead of `main` |
| No icons | Molto couldn't load (no `HttpGet`, or no internet), or the icon name doesn't exist in the active set |
| Configs don't save | The executor has no `writefile`. The settings tab says so |
| A value doesn't load | The flag changed, or the element has `Save = false` |
| A callback runs on start | Expected: a saved value is applied and fires the callback so features turn on |
| Style change does nothing | Call `SetStyle` before `CreateWindow` |
| Keybind doesn't fire | A text box is focused, or the key is set to `None` |
| Two windows appear | Scripts with different `Title`s don't replace each other. Use the same title, or call `Eclipsed:Unload()` first |
