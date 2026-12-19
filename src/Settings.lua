--[[
	Built-in settings tab
	Window:AddSettingsTab({
		Title = "Settings", Icon = "settings", Category = "Other",
		Interface = true, Configs = true, Danger = true,   -- set any to false to leave that section out
		Themes = nil,                                       -- list of theme names to offer (default: all)
	})
	Returns the tab, so you can add your own sections to it.

	Adds:
	* Interface: theme, accent colour, menu keybind, UI scale, auto scale, watermark, keybind list
	* Configs: create / load / overwrite / delete / autoload / auto save / export
	* Danger zone: unload
	Interface settings are stored once per folder (settings.json) and shared by every config.
]]

local Library = require("Library")
local Services = require("Services")
local Theme = require("Theme")
local Config = require("Config")
local Classes = require("Classes")

local Window = Classes.Window

function Window:AddSettingsTab(options)
	options = options or {}
	local window = self
	local config = self.Config
	local prefix = "Eclipsed_"

	local parent = self
	if typeof(options.Category) == "table" then
		parent = options.Category
	elseif typeof(options.Category) == "string" then
		parent = self:AddCategory(options.Category)
	end
	local tab = parent:AddTab({ Title = options.Title or "Settings", Icon = options.Icon or "settings" })

	--// Interface ---------------------------------------------------------------------

	if options.Interface ~= false then
		local interface = tab:AddSection({ Title = "Interface", Icon = "palette", Side = "Left" })
		local accent

		interface:AddDropdown(prefix .. "Theme", {
			Title = "Theme",
			Values = options.Themes or Theme.List(),
			Default = Theme.Name,
			SaveTo = "interface",
			Callback = function(name)
				if name and name ~= Theme.Name then
					Theme.Apply(name)
					if accent then
						accent:Set(Theme.Get("Accent"), nil, true)
					end
				end
			end,
		})

		accent = interface:AddColorPicker(prefix .. "Accent", {
			Title = "Accent Color",
			Default = Theme.Get("Accent"),
			SaveTo = "interface",
			Callback = function(color)
				Theme.SetColor("Accent", color)
			end,
		})

		interface:AddKeybind(prefix .. "MenuKey", {
			Title = "Menu Keybind",
			Description = "Opens and closes the menu",
			Default = window.ToggleKey,
			SaveTo = "interface",
			HideFromList = true,
			ChangedCallback = function(key)
				window.ToggleKey = key
			end,
		})

		interface:AddSlider(prefix .. "Scale", {
			Title = "UI Scale",
			Min = 50,
			Max = 150,
			Increment = 5,
			Suffix = "%",
			Default = math.floor(window.UserScale * 100 + 0.5),
			SaveTo = "interface",
			CallbackOnRelease = true,
			Callback = function(value)
				window:SetScale(value / 100)
			end,
		})

		interface:AddToggle(prefix .. "AutoScale", {
			Title = "Auto scale to screen",
			Default = window.AutoScale,
			SaveTo = "interface",
			Callback = function(value)
				window.AutoScale = value
				window:_ApplyScale()
			end,
		})

		interface:AddToggle(prefix .. "Watermark", {
			Title = "Watermark",
			Default = window:IsWatermarkVisible(),
			SaveTo = "interface",
			Callback = function(value)
				window:SetWatermarkVisible(value)
			end,
		})

		interface:AddToggle(prefix .. "KeybindList", {
			Title = "Keybind list",
			Default = window:IsKeybindListVisible(),
			SaveTo = "interface",
			Callback = function(value)
				window:SetKeybindListVisible(value)
			end,
		})

		interface:AddToggle(prefix .. "ErrorToasts", {
			Title = "Show callback errors",
			Default = Library.NotifyOnError,
			SaveTo = "interface",
			Callback = function(value)
				Library.NotifyOnError = value
			end,
		})

	end

	--// Configs -----------------------------------------------------------------------

	local configs = options.Configs ~= false and tab:AddSection({ Title = "Configs", Icon = "folder", Side = "Right" })

	if not configs then
		-- configs section disabled
	elseif not config.Enabled then
		configs:AddParagraph({
			Title = "Configs unavailable",
			Content = "Your executor has no file functions (writefile / readfile), so settings can't be saved.",
		})
	else
		local nameInput = configs:AddInput(prefix .. "ConfigName", {
			Title = "Config Name",
			Placeholder = "my config",
			Save = false,
		})
		local list = configs:AddDropdown(prefix .. "ConfigList", {
			Title = "Configs",
			Values = config:List(),
			Default = config.Current,
			Save = false,
		})
		local status

		local function Refresh()
			list:SetValues(config:List())
			local autoload = config:GetAutoLoad()
			status:SetText(string.format(
				"Active: <b>%s</b>  ·  Autoload: <b>%s</b>",
				config.Current,
				autoload or "none"
			))
		end

		local function Selected()
			local name = list:Get()
			if not name or name == "" then
				Library:Notify({ Title = "Configs", Content = "Select a config first.", Type = "Warning" })
				return nil
			end
			return name
		end

		configs:AddButtonRow({
			{ Title = "Create", Style = "Primary", Callback = function()
				local name = Config.Sanitize(nameInput:Get())
				if name == "" then
					return Library:Notify({ Title = "Configs", Content = "Type a config name first.", Type = "Warning" })
				end
				local ok, err = config:Save(name)
				if ok then
					config.Current = name
					Refresh()
					list:Set(name, true)
					nameInput:Set("", true)
					Library:Notify({ Title = "Configs", Content = "Created <b>" .. name .. "</b>.", Type = "Success" })
				else
					Library:Notify({ Title = "Configs", Content = tostring(err), Type = "Error" })
				end
			end },
			{ Title = "Load", Callback = function()
				local name = Selected()
				if not name then
					return
				end
				local ok, err = config:Load(name)
				Refresh()
				Library:Notify({
					Title = "Configs",
					Content = ok and ("Loaded <b>" .. name .. "</b>.") or tostring(err),
					Type = ok and "Success" or "Error",
				})
			end },
		})

		configs:AddButtonRow({
			{ Title = "Overwrite", Callback = function()
				local name = Selected()
				if not name then
					return
				end
				local ok, err = config:Save(name)
				if ok then
					config.Current = name
				end
				Refresh()
				Library:Notify({
					Title = "Configs",
					Content = ok and ("Saved over <b>" .. name .. "</b>.") or tostring(err),
					Type = ok and "Success" or "Error",
				})
			end },
			{ Title = "Delete", Confirm = true, ConfirmText = "Confirm?", Callback = function()
				local name = Selected()
				if not name then
					return
				end
				config:Delete(name)
				list:Set(nil, true)
				Refresh()
				Library:Notify({ Title = "Configs", Content = "Deleted <b>" .. name .. "</b>.", Type = "Success" })
			end },
		})

		configs:AddButtonRow({
			{ Title = "Set Autoload", Callback = function()
				local name = Selected()
				if not name then
					return
				end
				config:SetAutoLoad(name)
				Refresh()
				Library:Notify({ Title = "Configs", Content = "<b>" .. name .. "</b> now loads on start.", Type = "Success" })
			end },
			{ Title = "Clear Autoload", Callback = function()
				config:SetAutoLoad(false)
				Refresh()
			end },
		})

		configs:AddButtonRow({
			{ Title = "Refresh", Callback = Refresh },
			{ Title = "Copy as JSON", Callback = function()
				local json = config:Export()
				if json and Services.SetClipboard(json) then
					Library:Notify({ Title = "Configs", Content = "Config copied to clipboard.", Type = "Success" })
				else
					Library:Notify({ Title = "Configs", Content = "Clipboard isn't supported here.", Type = "Warning" })
				end
			end },
		})

		status = configs:AddLabel("")

		configs:AddToggle(prefix .. "AutoSave", {
			Title = "Auto save",
			Description = "Saves every change to the active config",
			Default = config.Meta.AutoSave,
			Save = false,
			Callback = function(value)
				config:SetAutoSave(value)
			end,
		})

		Refresh()
	end

	--// Danger zone -------------------------------------------------------------------

	if options.Danger == false then
		return tab
	end
	local danger = tab:AddSection({ Title = "Danger Zone", Icon = "triangle-alert", Side = "Left" })
	danger:AddButton({
		Title = "Unload",
		Description = "Removes the menu and stops every feature",
		Confirm = true,
		Callback = function()
			Library:Unload()
		end,
	})
	danger:AddLabel({ Text = "Eclipsed v" .. Library.Version, TextSize = 12 })

	return tab
end

return true
