--[[
	Config
	Per-window save system.

	Folder layout (default folder: "Eclipsed/<PlaceId>"):
		<folder>/settings.json        -> { AutoLoad = "name" | false, AutoSave = bool, Interface = { flag = value } }
		<folder>/configs/<name>.json  -> { Version = 1, Saved = os.time(), Flags = { flag = value } }

	How it works:
	* On window creation the autoload config (default: "default") is read into `Pending`.
	* When an element with a flag is created, its saved value is applied right away.
	  So you never need to call Load at the end of your script.
	* Any change to a flagged element schedules a debounced save of the active config.
	* Elements with SaveTo = "interface" (theme, scale, menu key...) are stored in settings.json
	  and are shared by every config.
]]

local Library = require("Library")
local Services = require("Services")

local FS = Services.FS
local HttpService = Services.HttpService

local Config = {}
Config.__index = Config

local SAVE_DELAY = 0.6

local function Encode(data)
	local ok, result = pcall(HttpService.JSONEncode, HttpService, data)
	return ok and result or nil
end

local function Decode(text)
	if typeof(text) ~= "string" or text == "" then
		return nil
	end
	local ok, result = pcall(HttpService.JSONDecode, HttpService, text)
	return ok and result or nil
end

function Config.Sanitize(name)
	local text = tostring(name or "")
	text = string.gsub(text, "[^%w%s%-_%.]", "")
	text = string.gsub(text, "^%s+", "")
	text = string.gsub(text, "%s+$", "")
	return text
end

function Config.new(window, options)
	local self = setmetatable({}, Config)
	self.Window = window
	self.Enabled = options.SaveConfig ~= false and FS.Supported
	self.Folder = options.ConfigFolder or ("Eclipsed/" .. tostring(game.PlaceId))
	self.Current = "default"
	self.Pending = {}
	self.Meta = { AutoLoad = "default", AutoSave = options.AutoSave ~= false, Interface = {} }
	self._loading = false
	self._saveToken = 0
	self._metaToken = 0

	if self.Enabled then
		FS.EnsureFolder(self.Folder .. "/configs")
		local meta = Decode(FS.Read(self.Folder .. "/settings.json"))
		if typeof(meta) == "table" then
			if typeof(meta.AutoLoad) == "string" or meta.AutoLoad == false then
				self.Meta.AutoLoad = meta.AutoLoad
			end
			if typeof(meta.AutoSave) == "boolean" then
				self.Meta.AutoSave = meta.AutoSave
			end
			if typeof(meta.Interface) == "table" then
				self.Meta.Interface = meta.Interface
			end
		end
		if options.AutoLoad ~= false and typeof(self.Meta.AutoLoad) == "string" then
			self.Current = self.Meta.AutoLoad
			self.Pending = self:_Read(self.Current) or {}
		end
	end
	return self
end

function Config:Path(name)
	return self.Folder .. "/configs/" .. name .. ".json"
end

function Config:_Read(name)
	local data = Decode(FS.Read(self:Path(name)))
	if typeof(data) ~= "table" then
		return nil
	end
	if typeof(data.Flags) == "table" then
		return data.Flags
	end
	return data
end

-- Called when an element registers: applies its saved value if there is one.
function Config:_Apply(element)
	local value
	if element.SaveTo == "interface" then
		value = self.Meta.Interface[element.Flag]
	elseif element.SaveTo == "config" then
		value = self.Pending[element.Flag]
		self.Pending[element.Flag] = nil
	end
	if value == nil or not element.Deserialize then
		return
	end
	self._loading = true
	local ok, err = pcall(element.Deserialize, element, value)
	self._loading = false
	if not ok then
		warn("[Eclipsed] Failed to load '" .. tostring(element.Flag) .. "': " .. tostring(err))
	end
end

-- Called whenever a flagged element changes.
function Config:_Changed(element)
	if self._loading or not self.Enabled or self._destroyed then
		return
	end
	if element.SaveTo == "interface" then
		self.Meta.Interface[element.Flag] = element:Serialize()
		self:_ScheduleMeta()
	elseif element.SaveTo == "config" and self.Meta.AutoSave then
		self:_ScheduleSave()
	end
end

function Config:_ScheduleSave()
	self._saveToken = self._saveToken + 1
	local token = self._saveToken
	task.delay(SAVE_DELAY, function()
		if token == self._saveToken and not self._destroyed then
			self:Save(self.Current)
		end
	end)
end

function Config:_ScheduleMeta()
	self._metaToken = self._metaToken + 1
	local token = self._metaToken
	task.delay(SAVE_DELAY, function()
		if token == self._metaToken and not self._destroyed then
			self:_WriteMeta()
		end
	end)
end

function Config:_WriteMeta()
	if not self.Enabled then
		return false
	end
	local json = Encode(self.Meta)
	return json ~= nil and FS.Write(self.Folder .. "/settings.json", json)
end

-- Collects every savable flag of this window (plus values not yet claimed by an element).
function Config:Collect()
	local data = {}
	for flag, value in pairs(self.Pending) do
		data[flag] = value
	end
	for flag, option in pairs(Library.Options) do
		if option.Window == self.Window and option.SaveTo == "config" and option.Serialize then
			local ok, value = pcall(option.Serialize, option)
			if ok and value ~= nil then
				data[flag] = value
			end
		end
	end
	return data
end

function Config:Save(name)
	if not self.Enabled then
		return false, "File functions are not supported"
	end
	name = Config.Sanitize(name or self.Current)
	if name == "" then
		return false, "Invalid config name"
	end
	local json = Encode({ Version = 1, Saved = os.time(), Flags = self:Collect() })
	if not json then
		return false, "Failed to encode config"
	end
	if not FS.Write(self:Path(name), json) then
		return false, "Failed to write file"
	end
	return true
end

function Config:Load(name)
	if not self.Enabled then
		return false, "File functions are not supported"
	end
	name = Config.Sanitize(name)
	local flags = self:_Read(name)
	if not flags then
		return false, "Config '" .. name .. "' not found"
	end
	self.Current = name
	self.Pending = {}
	self._loading = true
	for flag, value in pairs(flags) do
		local option = Library.Options[flag]
		if option and option.Window == self.Window and option.SaveTo == "config" and option.Deserialize then
			local ok, err = pcall(option.Deserialize, option, value)
			if not ok then
				warn("[Eclipsed] Failed to load '" .. tostring(flag) .. "': " .. tostring(err))
			end
		else
			self.Pending[flag] = value
		end
	end
	self._loading = false
	return true
end

function Config:Delete(name)
	name = Config.Sanitize(name)
	if name == "" then
		return false, "Invalid config name"
	end
	local ok = FS.Delete(self:Path(name))
	if ok and self.Meta.AutoLoad == name then
		self:SetAutoLoad(false)
	end
	return ok
end

function Config:List()
	local names = {}
	for _, path in ipairs(FS.List(self.Folder .. "/configs")) do
		local name = string.match(tostring(path), "([^/\\]+)%.json$")
		if name then
			table.insert(names, name)
		end
	end
	table.sort(names)
	return names
end

function Config:SetAutoLoad(name)
	if name then
		self.Meta.AutoLoad = Config.Sanitize(name)
	else
		self.Meta.AutoLoad = false
	end
	return self:_WriteMeta()
end

function Config:GetAutoLoad()
	return self.Meta.AutoLoad or nil
end

function Config:SetAutoSave(enabled)
	self.Meta.AutoSave = enabled == true
	self:_WriteMeta()
	if self.Meta.AutoSave then
		self:_ScheduleSave()
	end
end

-- JSON string of the current state (for sharing configs).
function Config:Export()
	return Encode({ Version = 1, Flags = self:Collect() })
end

function Config:Import(json)
	local data = Decode(json)
	if typeof(data) ~= "table" then
		return false, "Invalid JSON"
	end
	local flags = typeof(data.Flags) == "table" and data.Flags or data
	for flag, value in pairs(flags) do
		local option = Library.Options[flag]
		if option and option.Window == self.Window and option.SaveTo == "config" and option.Deserialize then
			pcall(option.Deserialize, option, value)
		end
	end
	return true
end

-- Writes everything immediately (used on unload).
function Config:Flush()
	if not self.Enabled then
		return
	end
	self._saveToken = self._saveToken + 1
	self._metaToken = self._metaToken + 1
	if self.Meta.AutoSave then
		self:Save(self.Current)
	end
	self:_WriteMeta()
end

return Config
