--[[
	Services
	Roblox services plus helpers for the executor environment (files, gui protection, clipboard).
	Everything degrades gracefully when a function is missing (e.g. in Roblox Studio).
]]

local cloneref = (typeof(cloneref) == "function") and cloneref or function(object)
	return object
end

local function GetService(name)
	return cloneref(game:GetService(name))
end

local Services = {
	Players = GetService("Players"),
	UserInputService = GetService("UserInputService"),
	TweenService = GetService("TweenService"),
	RunService = GetService("RunService"),
	HttpService = GetService("HttpService"),
	GuiService = GetService("GuiService"),
	CoreGui = GetService("CoreGui"),
	Stats = GetService("Stats"),
	MarketplaceService = GetService("MarketplaceService"),
}
Services.LocalPlayer = Services.Players.LocalPlayer

--// File system ------------------------------------------------------------

local FS = {}
FS.Supported = typeof(writefile) == "function" and typeof(readfile) == "function" and typeof(isfile) == "function"

function FS.IsFolder(path)
	if typeof(isfolder) ~= "function" then
		return false
	end
	local ok, result = pcall(isfolder, path)
	return ok and result == true
end

function FS.EnsureFolder(path)
	if not FS.Supported or typeof(makefolder) ~= "function" then
		return
	end
	local current = ""
	for part in string.gmatch(path, "[^/\\]+") do
		current = (current == "") and part or (current .. "/" .. part)
		if not FS.IsFolder(current) then
			pcall(makefolder, current)
		end
	end
end

function FS.Read(path)
	if not FS.Supported then
		return nil
	end
	local ok, exists = pcall(isfile, path)
	if not (ok and exists) then
		return nil
	end
	local readOk, content = pcall(readfile, path)
	return readOk and content or nil
end

function FS.Write(path, content)
	if not FS.Supported then
		return false
	end
	local ok = pcall(writefile, path, content)
	return ok
end

function FS.Delete(path)
	if typeof(delfile) ~= "function" then
		return false
	end
	local ok = pcall(delfile, path)
	return ok
end

function FS.List(path)
	if typeof(listfiles) ~= "function" then
		return {}
	end
	local ok, result = pcall(listfiles, path)
	return (ok and typeof(result) == "table") and result or {}
end

Services.FS = FS

--// Environment ------------------------------------------------------------

-- Parents a ScreenGui somewhere safe: gethui > protected CoreGui > PlayerGui.
function Services.ProtectGui(gui)
	if typeof(gethui) == "function" then
		local ok = pcall(function()
			gui.Parent = gethui()
		end)
		if ok and gui.Parent then
			return
		end
	end
	if typeof(syn) == "table" and typeof(syn.protect_gui) == "function" then
		pcall(syn.protect_gui, gui)
	end
	local ok = pcall(function()
		gui.Parent = Services.CoreGui
	end)
	if ok and gui.Parent then
		return
	end
	gui.Parent = Services.LocalPlayer:WaitForChild("PlayerGui")
end

-- Some executors run signal callbacks (button clicks) at a lower thread identity, which
-- can't destroy GUIs parented to gethui() / CoreGui. Raise it again when possible.
local SetIdentity = (typeof(setthreadidentity) == "function" and setthreadidentity)
	or (typeof(set_thread_identity) == "function" and set_thread_identity)
	or (typeof(setidentity) == "function" and setidentity)
	or (typeof(syn) == "table" and typeof(syn.set_thread_identity) == "function" and syn.set_thread_identity)
	or nil

function Services.Elevate()
	if SetIdentity then
		pcall(SetIdentity, 8)
	end
end

-- A thread created now (while the library loads in the executor's own thread) keeps the
-- executor's identity forever. Work sent here runs with full permissions even when the
-- caller is a low-identity click handler. The work must not yield.
local Worker = coroutine.create(function(job)
	while true do
		local ok, err = pcall(job)
		if not ok then
			warn("[Eclipsed] " .. tostring(err))
		end
		job = coroutine.yield()
	end
end)

function Services.RunPrivileged(job)
	if coroutine.status(Worker) == "suspended" then
		local ok = coroutine.resume(Worker, job)
		if ok then
			return
		end
	end
	Services.Elevate()
	local ok, err = pcall(job)
	if not ok then
		warn("[Eclipsed] " .. tostring(err))
	end
end

-- Destroys a GUI even from a low-identity thread; hides it if it still can't be destroyed.
function Services.SafeDestroy(instance)
	if not instance then
		return
	end
	Services.Elevate()
	local destroyed = false
	Services.RunPrivileged(function()
		instance:Destroy()
		destroyed = true
	end)
	if destroyed then
		return
	end
	pcall(function()
		instance.Enabled = false
	end)
	pcall(function()
		instance.Visible = false
	end)
end

function Services.GetEnv()
	if typeof(getgenv) == "function" then
		local ok, env = pcall(getgenv)
		if ok and typeof(env) == "table" then
			return env
		end
	end
	return _G
end

function Services.SetClipboard(text)
	local fn = (typeof(setclipboard) == "function" and setclipboard)
		or (typeof(toclipboard) == "function" and toclipboard)
		or nil
	if fn then
		return (pcall(fn, text))
	end
	return false
end

return Services
