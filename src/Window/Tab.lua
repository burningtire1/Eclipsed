--[[
	Categories, tabs and sections

	local Main = Window:AddCategory("Main")           -- collapsible sidebar group
	local Home = Main:AddTab({ Title = "Home", Icon = "house", Badge = 1 })
	local Other = Window:AddTab("Loose Tab")           -- tab without a category

	local Profile = Home:AddSection({
		Title = "Profile",
		Icon = "user",
		Side = "Left" | "Right",                       -- default: whichever column has fewer sections
		Collapsible = true,
		Collapsed = false,
		Toggle = { Flag = "Play", Default = false, Style = "Switch", HideContent = false, Callback = fn },
		DependsOn = { "Flag", value } | function() return bool end | { cond, cond },
	})
	Section.Toggle -> the header toggle element (Get / Set / OnChanged), when Toggle was given
	Section:Destroy() / Tab:RemoveSection(section) remove a section at runtime (its flags go too)

	Tab:Select(), Tab:SetTitle(t), Tab:SetBadge(n | nil)
	Section:SetTitle(t), Section:SetCollapsed(bool), Section:SetVisible(bool)
	Category:SetCollapsed(bool)
]]

local Theme = require("Theme")
local Style = require("Style")
local Util = require("Util")
local Icons = require("Icons")
local Classes = require("Classes")
local Base = require("Elements/Base")

local Create, Text, Tween = Util.Create, Util.Text, Util.Tween
local Window, Category, Tab, Section = Classes.Window, Classes.Category, Classes.Tab, Classes.Section

local function Normalize(options)
	if typeof(options) == "string" then
		return { Title = options }
	end
	return options or {}
end

--// Category ------------------------------------------------------------------------------

function Window:AddCategory(options)
	options = Normalize(options)
	local category = setmetatable({}, Category)
	category.Window = self
	category.Title = options.Title or "Category"
	category.Tabs = {}
	category.Collapsed = false

	self._tabOrder = self._tabOrder + 1
	local holder = Create("Frame", {
		Name = category.Title,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = self._tabOrder,
		Parent = self.TabList,
	}, { Util.List("Vertical", 2) })

	local header = Create("TextButton", {
		Name = "Header",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 28),
		LayoutOrder = 1,
		Parent = holder,
	})
	Text({
		Text = category.Title,
		TextSize = 12,
		Position = UDim2.fromOffset(4, 0),
		Size = UDim2.new(1, -30, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Theme = { TextColor3 = "SubText" },
		Parent = header,
	})
	local chevron = Icons.Create(Style.Icons.Chevron, 14, "SubText", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -2, 0.5, 0),
		Parent = header,
	})
	category.List = Create("Frame", {
		Name = "Tabs",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 2,
		Parent = holder,
	}, { Util.List("Vertical", 2) })
	category.Holder = holder
	category.Chevron = chevron

	-- Phone rail: no room for names, so a category is just a thin divider and can't collapse.
	if self.Mobile then
		header.Size = UDim2.new(1, 0, 0, 11)
		header.AutoButtonColor = false
		for _, child in ipairs(header:GetChildren()) do
			if child:IsA("GuiObject") then
				child.Visible = false
			end
		end
		Create("Frame", {
			Name = "Line",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, -12, 0, 1),
			Theme = { BackgroundColor3 = "Border" },
			Parent = header,
		})
		header.Visible = #self.Categories > 0 -- no divider above the first group
	else
		header.MouseButton1Click:Connect(function()
			category:SetCollapsed(not category.Collapsed)
		end)
	end
	if options.Collapsed and not self.Mobile then
		category:SetCollapsed(true)
	end

	table.insert(self.Categories, category)
	return category
end
Window.AddGroup = Window.AddCategory

function Category:SetCollapsed(collapsed)
	self.Collapsed = collapsed == true
	self.List.Visible = not self.Collapsed
	Tween(self.Chevron, { Rotation = self.Collapsed and -90 or 0 }, 0.15)
	return self
end

function Category:SetVisible(visible)
	self.Holder.Visible = visible ~= false
	return self
end

function Category:AddTab(options)
	return self.Window:_NewTab(self, options)
end

function Window:AddTab(options)
	return self:_NewTab(nil, options)
end

--// Tab -----------------------------------------------------------------------------------

function Window:_NewTab(category, options)
	options = Normalize(options)
	local window = self
	local tab = setmetatable({}, Tab)
	tab.Window = self
	tab.Category = category
	tab.Title = options.Title or "Tab"
	tab.Sections = {}
	tab._leftCount = 0
	tab._rightCount = 0

	self._tabOrder = self._tabOrder + 1
	local button = Create("TextButton", {
		Name = tab.Title,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, Style.TabHeight),
		LayoutOrder = self._tabOrder,
		Theme = { BackgroundColor3 = "Element" },
		Parent = category and category.List or self.TabList,
	}, { Util.Corner("Element") })
	local indicator = Create("Frame", {
		Name = "Indicator",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 1 - self:_TabInset(), 0.5, 0),
		Size = UDim2.new(0, 3, 0, 0),
		Visible = Style.TabIndicator,
		Theme = { BackgroundColor3 = "Accent" },
		Parent = button,
	}, { Util.Corner(2) })
	local icon, hasIcon = Icons.Create(options.Icon, 16, "SubText", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 10, 0.5, 0),
		Parent = button,
	})
	local labelX = hasIcon and 34 or 12
	local label = Text({
		Text = tab.Title,
		Position = UDim2.fromOffset(labelX, 0),
		Size = UDim2.new(1, -labelX - 30, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Theme = { TextColor3 = "SubText" },
		Parent = button,
	})
	local badge = Create("Frame", {
		Name = "Badge",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.fromOffset(0, 18),
		AutomaticSize = Enum.AutomaticSize.X,
		Visible = false,
		Theme = { BackgroundColor3 = "Text" },
		Parent = button,
	}, { Util.Corner("Small"), Util.Padding(0, 0, 6, 6), Create("UISizeConstraint", { MinSize = Vector2.new(18, 0) }) })
	local badgeLabel = Text({
		FontFace = Util.Fonts.Bold,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Theme = { TextColor3 = "Background" },
		Parent = badge,
	})

	tab.Button, tab.Indicator, tab.Icon, tab.Label = button, indicator, icon, label
	tab.Badge, tab.BadgeLabel = badge, badgeLabel
	tab._hasIcon = hasIcon

	-- Phone rail: icon only (or the first letters of the title), badge as a corner pip.
	if self.Mobile then
		icon.AnchorPoint = Vector2.new(0.5, 0.5)
		icon.Position = UDim2.fromScale(0.5, 0.5)
		icon.Size = UDim2.fromOffset(18, 18)
		label.Visible = not hasIcon
		label.Position = UDim2.new()
		label.Size = UDim2.fromScale(1, 1)
		label.TextXAlignment = Enum.TextXAlignment.Center
		label.TextTruncate = Enum.TextTruncate.None
		label.Text = tab:_ShortTitle()
		badge.AnchorPoint = Vector2.new(1, 0)
		badge.Position = UDim2.new(1, -2, 0, 2)
		badge.Size = UDim2.fromOffset(0, 14)
		badgeLabel.TextSize = 9
	end

	--// Page
	local page = Create("ScrollingFrame", {
		Name = tab.Title,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 3,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Visible = false,
		Theme = { ScrollBarImageColor3 = "Border" },
		Parent = self.Pages,
	})
	-- Padding lives on this frame, not the ScrollingFrame: a UIPadding on a ScrollingFrame
	-- doesn't shrink scale-sized children, which pushed the right column past the edge.
	local pad = Style.PagePadding
	local columns = Create("Frame", {
		Name = "Columns",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(pad, 2),
		Size = UDim2.new(1, -pad * 2, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = page,
	}, { Create("UIPadding", { PaddingBottom = UDim.new(0, pad) }) })
	tab.Columns = columns
	tab.Left = Create("Frame", {
		Name = "Left",
		BackgroundTransparency = 1,
		Size = UDim2.new(0.5, -Style.ColumnGap / 2, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = columns,
	}, { Util.List("Vertical", Style.SectionSpacing) })
	tab.Right = Create("Frame", {
		Name = "Right",
		BackgroundTransparency = 1,
		Position = UDim2.new(0.5, Style.ColumnGap / 2, 0, 0),
		Size = UDim2.new(0.5, -Style.ColumnGap / 2, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = columns,
	}, { Util.List("Vertical", Style.SectionSpacing) })
	tab.Empty = Text({
		Name = "Empty",
		Text = options.EmptyText or Style.Strings.NoResults,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Center,
		Position = UDim2.fromOffset(0, 40),
		Size = UDim2.new(1, 0, 0, 20),
		Visible = false,
		Theme = { TextColor3 = "SubText" },
		Parent = page,
	})
	tab.Page = page

	button.MouseEnter:Connect(function()
		if window.ActiveTab ~= tab then
			Tween(button, { BackgroundTransparency = 0.5 }, 0.12)
		end
	end)
	button.MouseLeave:Connect(function()
		if window.ActiveTab ~= tab then
			Tween(button, { BackgroundTransparency = 1 }, 0.12)
		end
	end)
	button.MouseButton1Click:Connect(function()
		window:SelectTab(tab)
	end)

	page:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		tab:_UpdateColumns()
	end)
	tab.Left:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if tab._single then
			tab:_UpdateColumns()
		end
	end)

	if options.Badge then
		tab:SetBadge(options.Badge)
	end

	table.insert(self.Tabs, tab)
	if category then
		table.insert(category.Tabs, tab)
	end
	if not self.ActiveTab then
		self:SelectTab(tab)
	end
	return tab
end

function Window:SelectTab(tab)
	if self.ActiveTab == tab then
		return
	end
	if self.ActiveTab then
		self.ActiveTab:_SetActive(false)
	end
	self.ActiveTab = tab
	tab:_SetActive(true)
	self.CrumbCategory.Text = tab.Category and tab.Category.Title or self.Title
	self.CrumbTab.Text = tab.Title
end

function Tab:_SetActive(active)
	local duration = 0.18
	Tween(self.Button, { BackgroundTransparency = active and 0 or 1 }, duration)
	Tween(self.Indicator, { Size = UDim2.new(0, 3, 0, active and 18 or 0) }, duration)
	Theme.Set(self.Label, "TextColor3", active and "Text" or "SubText", duration)
	Theme.Set(self.Icon, "ImageColor3", active and "Text" or "SubText", duration)
	self.Page.Visible = active
	if active then
		self.Page.Position = UDim2.fromOffset(0, 10)
		Tween(self.Page, { Position = UDim2.new() }, 0.25)
		self:_UpdateColumns()
	end
end

function Tab:_SetDimmed(dimmed)
	Tween(self.Label, { TextTransparency = dimmed and 0.55 or 0 }, 0.15)
	Tween(self.Icon, { ImageTransparency = dimmed and 0.55 or 0 }, 0.15)
end

-- Two columns normally, one column when the window is narrow.
function Tab:_UpdateColumns()
	local scale = self.Window._scale or 1
	local width = self.Columns.AbsoluteSize.X / math.max(scale, 0.01)
	local single = width > 0 and width < (self.Window.Options.SingleColumnWidth or 470)
	self._single = single
	if single then
		local leftHeight = self.Left.AbsoluteSize.Y / math.max(scale, 0.01)
		self.Left.Size = UDim2.new(1, 0, 0, 0)
		self.Right.Size = UDim2.new(1, 0, 0, 0)
		self.Right.Position = UDim2.new(0, 0, 0, leftHeight > 0 and (leftHeight + Style.SectionSpacing) or 0)
	else
		self.Left.Size = UDim2.new(0.5, -Style.ColumnGap / 2, 0, 0)
		self.Right.Size = UDim2.new(0.5, -Style.ColumnGap / 2, 0, 0)
		self.Right.Position = UDim2.new(0.5, Style.ColumnGap / 2, 0, 0)
	end
end

function Tab:_ShortTitle()
	local short = string.match(self.Title, "[%w]+") or self.Title
	return string.upper(string.sub(short, 1, 1)) .. string.lower(string.sub(short, 2, 2))
end

function Tab:Select()
	self.Window:SelectTab(self)
	return self
end

function Tab:SetTitle(text)
	self.Title = text
	self.Label.Text = self.Window.Mobile and self:_ShortTitle() or text
	self.Button.Name = text
	if self.Window.ActiveTab == self then
		self.Window.CrumbTab.Text = text
	end
	return self
end

function Tab:SetBadge(value)
	if value == nil or value == false or value == 0 or value == "" then
		self.Badge.Visible = false
	else
		self.BadgeLabel.Text = tostring(value)
		self.Badge.Visible = true
	end
	return self
end

function Tab:SetVisible(visible)
	self.Button.Visible = visible ~= false
	return self
end

--// Section -------------------------------------------------------------------------------

function Tab:AddSection(options)
	options = Normalize(options)
	local side = options.Side
	if side ~= "Left" and side ~= "Right" then
		side = (self._leftCount <= self._rightCount) and "Left" or "Right"
	end
	if side == "Left" then
		self._leftCount = self._leftCount + 1
	else
		self._rightCount = self._rightCount + 1
	end

	local section = setmetatable({}, Section)
	section.Side = side
	section.Window = self.Window
	section.Tab = self
	section.Title = options.Title or "Section"
	section.Elements = {}
	section.Collapsed = false
	section._order = 0
	section._visible = true

	local card = Create("Frame", {
		Name = section.Title,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = options.LayoutOrder or (#self.Sections + 1),
		Theme = { BackgroundColor3 = "Section" },
		Parent = side == "Left" and self.Left or self.Right,
	}, { Util.Corner("Section"), Util.Stroke("Border"), Util.List("Vertical", 0) })

	local header = Create("TextButton", {
		Name = "Header",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, Style.SectionHeaderHeight),
		LayoutOrder = 1,
		Parent = card,
	})
	local pad = Style.SectionPadding
	local _, hasIcon = Icons.Create(options.Icon, 16, "Text", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, pad, 0.5, 0),
		Parent = header,
	})
	local titleX = hasIcon and (pad + 24) or pad
	section.TitleLabel = Text({
		Text = section.Title,
		FontFace = Util.Fonts.SemiBold,
		TextSize = 14,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.fromOffset(titleX, 0),
		Size = UDim2.new(1, -titleX - 40, 1, 0),
		Parent = header,
	})
	section.Chevron = Icons.Create(Style.Icons.Chevron, 16, "SubText", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -pad, 0.5, 0),
		Visible = options.Collapsible ~= false,
		Parent = header,
	})
	if options.Collapsible == false then
		section.Chevron.Visible = false
	end
	section.Content = Create("Frame", {
		Name = "Content",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 2,
		Parent = card,
	}, { Util.List("Vertical", Style.ElementSpacing), Util.Padding(2, Style.SectionPadding, Style.SectionPadding, Style.SectionPadding) })
	section.Card = card

	-- Optional toggle in the header, left of the chevron.
	if typeof(options.Toggle) == "table" then
		local right = pad + (section.Chevron.Visible and 24 or 0)
		local toggleWidth = (options.Toggle.Style == "Checkbox") and 16 or 34
		section.TitleLabel.Size = UDim2.new(1, -titleX - right - toggleWidth - 8, 1, 0)
		section.Toggle = Base.HeaderToggle(section, header, options.Toggle, UDim2.new(1, -right, 0.5, 0))
	end
	Base.ApplyConditions(section, options)

	header.MouseButton1Click:Connect(function()
		if options.Collapsible ~= false then
			section:SetCollapsed(not section.Collapsed)
		end
	end)
	if options.Collapsed then
		section:SetCollapsed(true)
	end

	table.insert(self.Sections, section)
	return section
end

function Tab:AddLeftSection(options)
	options = Normalize(options)
	options.Side = "Left"
	return self:AddSection(options)
end

function Tab:AddRightSection(options)
	options = Normalize(options)
	options.Side = "Right"
	return self:AddSection(options)
end

function Section:SetCollapsed(collapsed)
	self.Collapsed = collapsed == true
	self.Content.Visible = not self.Collapsed and not self._toggleHidden
	Tween(self.Chevron, { Rotation = self.Collapsed and -90 or 0 }, 0.15)
	return self
end

function Section:SetTitle(text)
	self.Title = text
	self.TitleLabel.Text = text
	return self
end

function Section:_UpdateVisibility()
	self.Card.Visible = self._visible and not self._depHidden and not self._searchHidden
end

function Section:SetVisible(visible)
	self._visible = visible ~= false
	self:_UpdateVisibility()
	return self
end

-- Same condition forms as elements: ("Flag", value), function, or a list of conditions.
function Section:DependsOn(condition, expected)
	Base.AddDependency(self, condition, expected)
	self:_CheckDeps()
	return self
end

function Section:SetCondition(fn)
	self._deps = {}
	if fn then
		Base.AddDependency(self, fn)
	end
	self:_CheckDeps()
	return self
end

function Section:_CheckDeps()
	self._depHidden = not Base.EvaluateDeps(self._deps)
	self:_UpdateVisibility()
end

-- Removes the section and every element in it (their flags and saved values go with them).
function Section:Destroy()
	if self._destroyed then
		return
	end
	self:Clear()
	if self.Toggle then
		self.Toggle:Destroy()
	end
	self._destroyed = true
	local tab = self.Tab
	local index = table.find(tab.Sections, self)
	if index then
		table.remove(tab.Sections, index)
	end
	if self.Side == "Left" then
		tab._leftCount = math.max(tab._leftCount - 1, 0)
	else
		tab._rightCount = math.max(tab._rightCount - 1, 0)
	end
	Base.Unwatch(self)
	self.Card:Destroy()
end
Section.Remove = Section.Destroy

function Tab:RemoveSection(section)
	if section and section.Tab == self then
		section:Destroy()
	end
	return self
end

function Tab:ClearSections()
	for index = #self.Sections, 1, -1 do
		self.Sections[index]:Destroy()
	end
	return self
end

function Section:Clear()
	for index = #self.Elements, 1, -1 do
		self.Elements[index]:Destroy()
	end
	return self
end

return true
