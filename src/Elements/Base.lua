--[[
	Elements/Base
	The shared Element class plus the `Mixin` table. Every element constructor
	(AddToggle, AddSlider, ...) is added to Mixin, and Sections and Panels inherit it.

	Common element options:
		Title / Text, Description, Flag, Callback, Tooltip,
		Visible = false, Locked = true, LockedReason = "...",
		DependsOn = condition (see Base.AddDependency), Condition = function() return bool end,
		Save = false or SaveTo = "config" | "interface"

	Common element methods:
		:Get(), :Set(value), :OnChanged(fn), :SetTitle(text), :SetDescription(text),
		:SetVisible(bool), :SetLocked(bool, reason), :DependsOn(flag, value), :Destroy()
]]

local Library = require("Library")
local Theme = require("Theme")
local Style = require("Style")
local Util = require("Util")
local Icons = require("Icons")
local Classes = require("Classes")

local Create, Text = Util.Create, Util.Text
local Element = Classes.Element

local Mixin = {}
setmetatable(Classes.Section, { __index = Mixin })
setmetatable(Classes.Panel, { __index = Mixin })

local Base = { Mixin = Mixin, Element = Element }

-- Accepts AddX("Flag", { ... }) or AddX({ Flag = "Flag", ... }).
function Base.ParseArgs(a, b)
	if typeof(a) == "table" then
		return a.Flag, a
	end
	local options = typeof(b) == "table" and b or {}
	options.Flag = a
	return a, options
end

local function Init(element, kind, flag, options, window)
	element.Type = kind
	element.Flag = flag
	element.Options = options
	element.Window = window
	element.Title = options.Title or options.Text or options.Name or flag or ""
	element.Description = options.Description or options.Desc
	element.Callback = options.Callback
	if options.Save == false or options.SaveTo == false then
		element.SaveTo = false
	else
		element.SaveTo = options.SaveTo or "config"
	end
	element._listeners = {}
	element._visible = options.Visible ~= false
	element._extra = {}
end

-- Creates a new element inside a Section or Panel.
function Base.New(container, kind, flag, options)
	local element = setmetatable({}, Element)
	Init(element, kind, flag, options, container.Window)
	element.Container = container

	container._order = container._order + 1
	element.Root = Create("Frame", {
		Name = kind,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = options.LayoutOrder or container._order,
		Parent = container.Content,
	})
	element.Inner = Create("Frame", {
		Name = "Inner",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = element.Root,
	}, { Util.List("Vertical", options.Spacing or 6) })

	table.insert(container.Elements, element)
	if options.Tooltip and element.Window then
		element.Window:_AttachTooltip(element.Root, options.Tooltip)
	end
	return element
end

-- Creates an element that lives inside another element's row (toggle keybinds / colour pickers).
function Base.Detached(parent, kind, flag, options)
	local element = setmetatable({}, Element)
	Init(element, kind, flag, options, parent.Window)
	element.ParentElement = parent
	return element
end

--// Conditions ---------------------------------------------------------------
--[[
	A condition decides whether an element (or section) is visible. Accepted forms:
		{ "Flag", value }                 Flags.Flag == value (value defaults to true)
		{ Flag = "Flag", Value = value }  same thing
		{ "Flag", { "A", "B" } }          Flags.Flag is any of the listed values
		{ "Flag", function(v) end }       custom test on one flag
		function() return bool end        anything; re-checked whenever any flag changes
		{ cond1, cond2, ... }             every condition must pass (each in any form above)
]]

local function Watch(target, flag)
	if flag == nil then
		if not table.find(Library._globalDepWatchers, target) then
			table.insert(Library._globalDepWatchers, target)
		end
		return
	end
	local watchers = Library._depWatchers[flag]
	if not watchers then
		watchers = {}
		Library._depWatchers[flag] = watchers
	end
	if not table.find(watchers, target) then
		table.insert(watchers, target)
	end
end

local function IsSingle(condition)
	return typeof(condition) == "table" and (typeof(condition[1]) == "string" or condition.Flag ~= nil)
end

-- Removes a destroyed element / section from every watcher list.
function Base.Unwatch(target)
	for _, dependency in ipairs(target._deps or {}) do
		local watchers = dependency.Flag and Library._depWatchers[dependency.Flag]
		local index = watchers and table.find(watchers, target)
		if index then
			table.remove(watchers, index)
		end
	end
	local index = table.find(Library._globalDepWatchers, target)
	if index then
		table.remove(Library._globalDepWatchers, index)
	end
end

-- Adds condition(s) to target._deps and registers the watchers.
function Base.AddDependency(target, condition, expected)
	target._deps = target._deps or {}
	if typeof(condition) == "function" then
		table.insert(target._deps, { Fn = condition })
		Watch(target, nil)
	elseif typeof(condition) == "string" then
		if expected == nil then
			expected = true
		end
		table.insert(target._deps, { Flag = condition, Value = expected })
		Watch(target, condition)
	elseif IsSingle(condition) then
		local value = condition.Value
		if value == nil then
			value = condition[2]
		end
		Base.AddDependency(target, condition.Flag or condition[1], value)
	elseif typeof(condition) == "table" then
		for _, part in ipairs(condition) do
			Base.AddDependency(target, part)
		end
	end
end

-- True when every condition passes.
function Base.EvaluateDeps(deps)
	for _, dependency in ipairs(deps or {}) do
		local pass
		if dependency.Fn then
			local ok, result = pcall(dependency.Fn)
			pass = ok and result and true or false
		else
			local value = Library.Flags[dependency.Flag]
			local expected = dependency.Value
			if typeof(expected) == "function" then
				local ok, result = pcall(expected, value)
				pass = ok and result == true
			elseif typeof(expected) == "table" then
				pass = table.find(expected, value) ~= nil
			else
				pass = value == expected
			end
		end
		if not pass then
			return false
		end
	end
	return true
end

-- Reads DependsOn / Condition from an options table.
function Base.ApplyConditions(target, options)
	local added = false
	if options.DependsOn ~= nil then
		Base.AddDependency(target, options.DependsOn)
		added = true
	end
	if typeof(options.Condition) == "function" then
		Base.AddDependency(target, options.Condition)
		added = true
	end
	if added then
		target:_CheckDeps()
	end
end

--// Building blocks ----------------------------------------------------------

function Base.Title(element, parent, order, props)
	local label = Text({
		Name = "Title",
		Text = element.Title,
		Size = UDim2.new(1, 0, 0, 18),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextWrapped = true,
		RichText = true,
		LayoutOrder = order or 1,
		Parent = parent,
	})
	if props then
		for key, value in pairs(props) do
			label[key] = value
		end
	end
	if element.Options.Risky then
		Theme.Set(label, "TextColor3", "Error")
	end
	element.TitleLabel = label
	return label
end

function Base.Desc(element, parent, order)
	local hasText = element.Description ~= nil and element.Description ~= ""
	local label = Text({
		Name = "Description",
		Text = element.Description or "",
		TextSize = 12,
		FontFace = Util.Fonts.Regular,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextWrapped = true,
		RichText = true,
		Visible = hasText,
		LayoutOrder = order or 99,
		Theme = { TextColor3 = "SubText" },
		Parent = parent,
	})
	element.DescLabel = label
	return label
end

-- A clickable row: [left inset][title + description][addons on the right].
function Base.Row(element, leftInset)
	leftInset = leftInset or 0
	local row = Create("TextButton", {
		Name = "Row",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1,
		Parent = element.Inner,
	})
	if (Style.RowPadding or 0) > 0 then
		Util.Padding(Style.RowPadding, Style.RowPadding, 0, 0).Parent = row
	end
	local addons = Create("Frame", {
		Name = "Addons",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, -1),
		Size = UDim2.new(0, 0, 0, 20),
		AutomaticSize = Enum.AutomaticSize.X,
		Parent = row,
	}, { Util.List("Horizontal", 6, "Right", "Center") })
	local textHolder = Create("Frame", {
		Name = "Text",
		BackgroundTransparency = 1,
		Position = UDim2.new(0, leftInset, 0, 0),
		Size = UDim2.new(1, -leftInset, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = row,
	}, { Util.List("Vertical", 2) })

	Base.Title(element, textHolder, 1)
	Base.Desc(element, textHolder, 2)

	local function Fit()
		local scale = (element.Window and element.Window._scale) or 1
		local width = addons.AbsoluteSize.X / math.max(scale, 0.01)
		local reserved = width > 1 and (width + 10) or 0
		textHolder.Size = UDim2.new(1, -(leftInset + reserved), 0, 0)
	end
	addons:GetPropertyChangedSignal("AbsoluteSize"):Connect(Fit)
	task.defer(Fit)

	element.Row = row
	element.Addons = addons
	element.TextHolder = textHolder
	return row, addons, textHolder
end

--// Element methods ----------------------------------------------------------

-- Registers the flag, applies saved values, locks / dependencies. Every constructor ends with this.
function Element:_Finish()
	local options = self.Options
	if self.Flag and self.Get then
		local existing = Library.Options[self.Flag]
		if existing and existing ~= self and not existing._destroyed then
			warn("[Eclipsed] Duplicate flag '" .. tostring(self.Flag) .. "', the newer element replaces it.")
		end
		Library.Options[self.Flag] = self
		Library.Flags[self.Flag] = self:Get()
		if self.Window and self.Window.Config then
			self.Window.Config:_Apply(self)
		end
	end
	if options.Locked or options.Disabled then
		self:SetLocked(true, options.LockedReason)
	end
	Base.ApplyConditions(self, options)
	self:_UpdateVisibility()
	return self
end

-- Updates the flag, fires callbacks/listeners, dependents and autosave.
function Element:_Emit(value, silent, extra)
	if self.Flag then
		Library.Flags[self.Flag] = value
	end
	if not silent then
		Library:_SafeCall(self.Callback, value, extra)
		for _, listener in ipairs(self._listeners) do
			Library:_SafeCall(listener, value, extra)
		end
	end
	if self.Flag then
		Library:_UpdateDependents(self.Flag)
		if self.SaveTo and self.Window and self.Window.Config and Library.Options[self.Flag] == self then
			self.Window.Config:_Changed(self)
		end
	end
end

function Element:OnChanged(fn)
	table.insert(self._listeners, fn)
	return self
end

function Element:_UpdateVisibility()
	if not self.Root then
		return
	end
	self.Root.Visible = self._visible and not self._searchHidden and not self._depHidden
end

function Element:SetVisible(visible)
	self._visible = visible ~= false
	self:_UpdateVisibility()
	return self
end

function Element:SetTitle(text)
	self.Title = text
	if self.TitleLabel then
		self.TitleLabel.Text = text
	end
	return self
end

function Element:SetDescription(text)
	self.Description = text
	if self.DescLabel then
		self.DescLabel.Text = text or ""
		self.DescLabel.Visible = text ~= nil and text ~= ""
	end
	return self
end
Element.SetDesc = Element.SetDescription

function Element:SetLocked(locked, reason)
	self.Locked = locked == true
	if not self.Root then
		return self
	end
	if self.Locked and not self._lock and self.Inner then
		local lock = Create("TextButton", {
			Name = "Lock",
			BackgroundTransparency = 0.2,
			Position = UDim2.fromOffset(-4, -4),
			Size = UDim2.new(1, 8, 1, 8),
			ZIndex = 20,
			Theme = { BackgroundColor3 = "Section" },
			Parent = self.Root,
		}, { Util.Corner("Element") })
		local holder = Create("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 21,
			Parent = lock,
		}, { Util.List("Horizontal", 6, "Center", "Center") })
		Icons.Create(Style.Icons.Lock, 14, "SubText", { ZIndex = 21, LayoutOrder = 1, Parent = holder })
		self._lockLabel = Text({
			Text = reason or Style.Strings.Locked,
			TextSize = 12,
			Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			ZIndex = 21,
			LayoutOrder = 2,
			Theme = { TextColor3 = "SubText" },
			Parent = holder,
		})
		self._lock = lock
	end
	if self._lock then
		self._lock.Visible = self.Locked
		if reason and self._lockLabel then
			self._lockLabel.Text = reason
		end
	end
	return self
end

-- element:DependsOn("Flag", value) / DependsOn(function() ... end) / DependsOn({ cond, cond })
function Element:DependsOn(condition, expected)
	if condition == nil then
		return self
	end
	Base.AddDependency(self, condition, expected)
	self:_CheckDeps()
	return self
end

-- Replaces every condition with a single function (or nil to clear).
function Element:SetCondition(fn)
	self._deps = {}
	if fn then
		Base.AddDependency(self, fn)
	end
	self:_CheckDeps()
	return self
end

function Element:_CheckDeps()
	self._depHidden = not Base.EvaluateDeps(self._deps)
	self:_UpdateVisibility()
end

-- Re-checks every condition (call after changing state your functions read that isn't a flag).
function Base.RefreshConditions()
	for _, watchers in pairs(Library._depWatchers) do
		for _, target in ipairs(watchers) do
			if not target._destroyed then
				target:_CheckDeps()
			end
		end
	end
	for _, target in ipairs(Library._globalDepWatchers) do
		if not target._destroyed then
			target:_CheckDeps()
		end
	end
end

function Element:Destroy()
	if self._destroyed then
		return
	end
	self._destroyed = true
	if self.Flag and Library.Options[self.Flag] == self then
		Library.Options[self.Flag] = nil
		Library.Flags[self.Flag] = nil
	end
	if self.Container then
		local index = table.find(self.Container.Elements, self)
		if index then
			table.remove(self.Container.Elements, index)
		end
	end
	Base.Unwatch(self)
	local keybindIndex = table.find(Library._keybinds, self)
	if keybindIndex then
		table.remove(Library._keybinds, keybindIndex)
	end
	if Library._listening == self then
		Library._listening = nil
	end
	for _, child in ipairs(self._children or {}) do
		child:Destroy()
	end
	for _, connection in ipairs(self._connections or {}) do
		connection:Disconnect()
	end
	for _, instance in ipairs(self._extra) do
		instance:Destroy()
	end
	if self.Root then
		self.Root:Destroy()
	end
	if self.Window then
		self.Window:_RefreshKeybindList()
	end
end

-- Aliases for people coming from other libraries.
function Element:GetValue()
	return self:Get()
end

function Element:SetValue(...)
	return self:Set(...)
end

return Base
