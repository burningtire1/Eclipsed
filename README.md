# Eclipsed UI Library

A dark, card-based Roblox UI library for executors. It has a sidebar with categories, two-column sections, built-in auto-saving configs, themes, a watermark, a keybind list, floating panels, notifications and dialogs. Icons come from [Molto](https://molto.pages.dev) (Lucide by default).

## Documentation

| Doc | For |
|---|---|
| [docs/API.md](docs/API.md) | The complete reference: every option, method and callback, plus troubleshooting |
| [llms.txt](llms.txt) | AI assistants (ChatGPT, Claude, Copilot...): a compact spec with rules, a template and common mistakes. Paste it into your AI chat before asking for a script |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | How the source is organised and how to add features |
| [Example.lua](Example.lua) | A working demo of every feature |

## Project layout

```
src/                  source modules (edit these)
  Library.lua         shared state (Flags, Options, Windows)
  Services.lua        services, file system, gethui/clipboard helpers
  Theme.lua           presets and live recolouring
  Style.lua           sizes, radii, spacing, animation, icons, strings
  Util.lua            Create(), tweens, drag/input, helpers
  Icons.lua           Molto icon lookup with fallbacks
  Logo.lua            the Eclipsed logo drawn with frames
  Config.lua          auto save / auto load / named configs
  Classes.lua         shared class tables
  Notifications.lua   toasts
  Settings.lua        built-in settings tab
  Main.lua            entry point and global keybind handler
  Elements/           Toggle, Keybind, ColorPicker, Button, Slider, Dropdown, Input, Display
  Window/             Window, Tab (categories/tabs/sections), Extras (panels, dialog, watermark...)
docs/                 API reference and architecture guide
llms.txt              compact spec for AI assistants
tools/build.js        bundles src/ into dist/Eclipsed.lua
dist/Eclipsed.lua     the single file you loadstring
Example.lua           demo of every feature
```

Build after editing `src/`:

```powershell
node tools/build.js
```

## Loading

Everything is in one file:

```lua
local Eclipsed = loadstring(game:HttpGet("https://raw.githubusercontent.com/burningtire1/Eclipsed/main/dist/Eclipsed.lua"))()
```

See [Example.lua](Example.lua) for a demo of every feature.

## Window

```lua
local Window = Eclipsed:CreateWindow({
	Title = "Eclipsed",
	Subtitle = "v1.0",
	Icon = nil,                           -- Molto icon name (accent tinted); nil uses Logo
	Logo = nil,                           -- nil = built-in Eclipsed logo (drawn with frames, works on every executor), asset id / image URL, false = none
	Size = UDim2.fromOffset(720, 480),
	MinSize = Vector2.new(560, 380),
	SidebarWidth = 196,
	Theme = "Onyx",                       -- or a custom table; a theme the user saved wins
	Accent = nil,                         -- Color3 override
	ToggleStyle = "Checkbox",             -- or "Switch"
	ToggleKey = Enum.KeyCode.RightShift,
	Scale = 1, AutoScale = true,
	Resizable = true, Search = true,
	Watermark = true,                     -- or { Text = "My Hub" }
	KeybindList = false,
	MobileButton = nil,                   -- nil = only on touch devices
	MobileLayout = nil,                   -- phone layout; nil = only on touch devices, true to preview on PC
	User = { Name = nil, Plan = "Free", Status = nil, Avatar = nil, Mask = true }, -- or false
	ConfigFolder = "Eclipsed/MyGame",
	SaveConfig = true, AutoSave = true, AutoLoad = true,
	IconProvider = "lucide",              -- tabler, heroicons, phosphor, solar, material, fluent
	ReplacePrevious = true,               -- re-executing replaces the old window
})
```

Window methods: `AddCategory`, `AddTab`, `AddPanel`, `AddSettingsTab`, `SelectTab`, `Toggle`, `SetVisible`, `SetScale`, `SetToggleKey`, `SetTitle`, `SetSubtitle`, `SetUser`, `SetWatermarkVisible`, `SetWatermarkText`, `SetKeybindListVisible`, `Dialog`, `Notify`, `Destroy`.

## Categories, tabs, sections

```lua
local Main = Window:AddCategory("Main")                       -- collapsible sidebar group
local Home = Main:AddTab({ Title = "Home", Icon = "house", Badge = 1 })
local Loose = Window:AddTab("No Category")

local Profile = Home:AddSection({ Title = "Profile", Icon = "user", Side = "Left" })
-- Side defaults to whichever column has fewer sections. Collapsible = true, Collapsed = false.
```

`Tab:SetBadge(n)`, `Tab:SetTitle(t)`, `Tab:Select()`, `Section:SetCollapsed(b)`, `Section:SetVisible(b)`, `Section:Clear()`.

Narrow windows switch to one column automatically. The search box filters elements across every tab.

## Elements

Every element that holds a value takes a flag: `Section:AddToggle("Flag", { ... })` or `Section:AddToggle({ Flag = "Flag", ... })`. Its value is stored in `Eclipsed.Flags.Flag` and the element object in `Eclipsed.Options.Flag`.

Common options: `Title`, `Description`, `Callback`, `Tooltip`, `Visible`, `Locked` + `LockedReason`, `DependsOn = { "Flag", value }` (value may be a list or a function), and `Save = false` / `SaveTo = "interface"`.

Common methods: `:Get()`, `:Set(v)`, `:OnChanged(fn)`, `:SetTitle()`, `:SetDescription()`, `:SetVisible()`, `:SetLocked(b, reason)`, `:DependsOn(flag, value)`, `:Destroy()`.

```lua
local Toggle = Section:AddToggle("AutoFarm", { Title = "Auto Farm", Description = "Farms mobs", Default = false, Style = "Switch", Risky = false, Callback = function(v) end })
Toggle:AddKeybind({ Default = Enum.KeyCode.F, Mode = "Toggle" })          -- Toggle / Hold / Always
Toggle:AddColorPicker({ Default = Color3.new(1, 0, 0), Transparency = 0 })

Section:AddButton({ Title = "Rejoin", Description = "...", Icon = "refresh-cw", Style = "Primary", Confirm = true, Callback = fn })
Section:AddButton("Quick", fn)
Section:AddButtonRow({ { Title = "Load", Callback = fn }, { Title = "Delete", Confirm = true, Callback = fn } })

Section:AddSlider("Speed", { Title = "Speed", Min = 16, Max = 200, Default = 16, Increment = 1, Suffix = " studs", CallbackOnRelease = false, Callback = fn })
Section:AddDropdown("Mode", { Title = "Mode", Values = { "A", "B" }, Default = "A", Multi = false, AllowNull = false, Searchable = nil, Callback = fn })
Section:AddDropdown("Target", { Title = "Player", SpecialType = "Player" })   -- live player list
Section:AddInput("Code", { Title = "Code", Placeholder = "ABC1234", Numeric = false, MaxLength = 7, Live = false, Callback = fn })
Section:AddKeybind("Dash", { Title = "Dash", Default = Enum.KeyCode.Q, Mode = "Toggle", Callback = function(state) end, ChangedCallback = function(key) end })
Section:AddColorPicker("Color", { Title = "Color", Default = Color3.new(1, 1, 1), Transparency = 0.5, Callback = function(color, transparency) end })

Section:AddLabel("Text")                                           -- :SetText, :SetColor
Section:AddParagraph({ Title = "Title", Content = "Body" })          -- :SetContent
Section:AddDivider("Optional text")
Section:AddSpacer(8)
Section:AddTable({ Columns = { "What", "Now" }, Widths = { 0.4, 0.6 }, Rows = { { "Coins", { Text = "31,800", Color = "Accent" } } } })
Section:AddStats({ Columns = 3, Items = { { Id = "fps", Title = "fps", Value = "60" } } })   -- :Set(id, value)
Section:AddImage({ Image = 1234567, Height = 100, Caption = "PROFILE" })     -- Image also accepts a URL
Section:AddProgress({ Title = "Season Pass", Value = 40, Max = 100 })                       -- :SetValue(n)
```

Keybind chips: click to rebind, press Escape or Backspace to clear, and right-click to cycle the mode.

## Panels, dialogs, notifications

```lua
local Panel = Window:AddPanel({ Title = "Features", Icon = "list-checks", Position = UDim2.fromOffset(20, 200), Width = 210 })
Panel:AddToggle("ShowLevel", { Title = "Show Level", Default = true })     -- any element works in panels

Window:Dialog({ Title = "Sure?", Content = "...", Buttons = { { Title = "Cancel" }, { Title = "Yes", Style = "Primary", Callback = fn } } })

Eclipsed:Notify({ Title = "Done", Content = "Saved.", Type = "Success", Duration = 5 })  -- Info / Success / Warning / Error
```

## Configs and auto save

You don't have to do anything for saving to work:

* On start, the autoload config (`default` unless you choose another) is read.
* When a flagged element is created, its saved value is applied straight away, so there's no `Load()` call at the end of your script.
* Every change saves the active config shortly after (debounced).
* Interface settings (theme, accent, scale, menu key, watermark) live in `settings.json` and are shared by every config.

Files: `<ConfigFolder>/settings.json` and `<ConfigFolder>/configs/<name>.json`.

`Window:AddSettingsTab()` adds a ready-made UI for this: themes, accent colour, menu key, scale, watermark and keybind list toggles, create/load/overwrite/delete configs, autoload, auto save, copy as JSON, and unload.

Manual API: `Window.Config:Save(name)`, `:Load(name)`, `:Delete(name)`, `:List()`, `:SetAutoLoad(name | false)`, `:SetAutoSave(bool)`, `:Export()`, `:Import(json)`.

## Customizing everything

**Colours** come from the theme, and **everything else** (sizes, corners, spacing, text size, font, animation speed, transparency, shadow, notification placement, the icons the UI uses, and every built-in string) comes from `Style`. Set it before `CreateWindow`, or pass `Style = { ... }` to `CreateWindow`.

```lua
Eclipsed:SetStyle({
	-- shape
	WindowRadius = 10, SectionRadius = 8, ElementRadius = 6, SmallRadius = 4, StrokeThickness = 1,
	-- sizes
	HeaderHeight = 58, FooterHeight = 64, TopbarHeight = 54, TabHeight = 32,
	SectionHeaderHeight = 40, ElementHeight = 30, SearchWidth = 170, LogoSize = 18, MobileLogoSize = 20,
	-- spacing
	PagePadding = 16, ColumnGap = 12, SectionSpacing = 12, SectionPadding = 14, ElementSpacing = 10,
	-- text
	TextScale = 1, Font = nil,            -- e.g. "rbxasset://fonts/families/GothamSSm.json"
	-- effects
	AnimationSpeed = 1,                   -- 0 turns animations off
	EasingStyle = Enum.EasingStyle.Quint,
	BackgroundTransparency = 0, Shadow = true, ShadowTransparency = 0.45, TabIndicator = true,
	-- notifications
	NotificationPosition = "BottomRight", -- BottomLeft, TopRight, TopLeft
	NotificationWidth = 300, NotificationDuration = 5,
	-- icons used by the UI itself (Molto names or asset ids)
	Icons = { Search = "search", Minimize = "minus", Close = "x", Chevron = "chevron-down",
		Breadcrumb = "chevron-right", Check = "check", Lock = "lock", Keybinds = "keyboard",
		Panel = "list-checks", Info = "info", Success = "circle-check", Warning = "triangle-alert", Error = "circle-x" },
	-- built-in text (translate or rename anything)
	Strings = { Search = "search...", NoResults = "No results", DropdownSearch = "Search...",
		DropdownEmpty = "--", MultiEmpty = "None", Confirm = "Click again to confirm", Locked = "Locked",
		Keybinds = "Keybinds", NoKeybinds = "No keybinds set", ReopenHint = "Press <b>%s</b> to open the menu again.",
		CloseTitle = "Close %s?", CloseContent = "...", Cancel = "Cancel", Unload = "Unload", Plan = "Plan: <b>%s</b>" },
})
```

You only need to pass the fields you want to change. Nested tables (`Icons`, `Strings`) merge key by key.

Other ways to customize:

* **Per window:** `CreateWindow` options (size, sidebar width, toggle style, key, watermark, profile, config folder, icon provider...).
* **Per element:** `Title`, `Description`, `Icon` (buttons), `Style = "Primary"` (buttons), `Style = "Switch"` (toggles), `Height` (buttons, inputs, dropdowns), `Risky`, `Tooltip`, `Color` (labels, table cells, stats, progress bars), `Placeholder`, `Suffix`/`Prefix`, `MaxHeight`...
* **Watermark:** `Watermark = { Text = "My Hub", Game = true, FPS = true, Ping = true, Time = true, TimeFormat = "%H:%M" }`.
* **Settings tab:** `AddSettingsTab({ Interface = true, Configs = true, Danger = true, Themes = { "Eclipse", "Onyx" } })` returns the tab, so you can add your own sections to it.
* **Colours:** pick a preset, add your own with `AddTheme`, or change single keys with `SetThemeColor`.
* **Icon set:** `IconProvider = "phosphor"` (or tabler, heroicons, solar, material, fluent).

## Themes

Presets: `Onyx` (default, black and white), `Eclipse` (purple), `Midnight`, `Crimson`, `Emerald`, `Amber`, `Rose`, `Daylight`.

```lua
Eclipsed:SetTheme("Midnight")
Eclipsed:SetAccent(Color3.fromRGB(255, 120, 80))
Eclipsed:AddTheme("Mine", { Accent = Color3.fromRGB(0, 200, 255), Background = Color3.fromRGB(10, 10, 14) })
```

Theme keys: `Background, Sidebar, Section, Element, ElementHover, Border, Text, SubText, Placeholder, Accent, AccentText, Success, Warning, Error`.

## Other API

`Eclipsed:SetStyle(t)`, `Eclipsed:GetTheme()`, `Eclipsed:GetFPS()`, `Eclipsed:GetPing()`, `Eclipsed:OnUnload(fn)`, `Eclipsed:Unload()`, `Eclipsed.Icons.SetProvider("phosphor")`.

If Molto can't load (for example in Studio), icons are hidden and layouts close up around them, so the UI still works. Without file functions, configs are switched off and the settings tab says so.
