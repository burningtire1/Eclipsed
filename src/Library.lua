--[[
	Library
	Central shared state. Every other module requires this one; it requires nothing.
]]

local Library = {
	Version = "1.0.0",

	-- Public state
	Flags = {}, -- [flag] = current value
	Options = {}, -- [flag] = element object
	Windows = {},
	Unloaded = false,
	FPS = 0,

	-- Behaviour
	NotifyOnError = true, -- show a toast when a callback errors
	FontFamily = nil, -- nil = Builder Sans; set a font family json path to override
	Logo = nil, -- nil = the built-in drawn Eclipsed logo; or an asset id / image URL

	-- Internal
	_connections = {},
	_keybinds = {},
	_depWatchers = {}, -- [flag] = { element/section, ... }
	_globalDepWatchers = {}, -- function conditions, re-checked on every flag change
	_onUnload = {},
	_listening = nil,
	_inited = false,
}

function Library:_Connect(signal, fn)
	local connection = signal:Connect(self._guard and self._guard(fn, "Input") or fn)
	table.insert(self._connections, connection)
	return connection
end

-- Runs a user callback in its own thread so errors and yields never break the UI.
function Library:_SafeCall(fn, ...)
	if typeof(fn) ~= "function" then
		return
	end
	local args = table.pack(...)
	local elevate = self._elevate
	task.spawn(function()
		if elevate then
			elevate()
		end
		local ok, err = pcall(fn, table.unpack(args, 1, args.n))
		if not ok then
			warn("[Eclipsed] Callback error: " .. tostring(err))
			if self.NotifyOnError and self.Notify and not self.Unloaded then
				self:Notify({ Title = "Callback error", Content = tostring(err), Type = "Error", Duration = 6 })
			end
		end
	end)
end

function Library:_UpdateDependents(flag)
	local watchers = self._depWatchers[flag]
	if watchers then
		for _, target in ipairs(watchers) do
			if not target._destroyed then
				target:_CheckDeps()
			end
		end
	end
	for _, target in ipairs(self._globalDepWatchers) do
		if not target._destroyed then
			target:_CheckDeps()
		end
	end
end

function Library:OnUnload(fn)
	table.insert(self._onUnload, fn)
end

return Library
