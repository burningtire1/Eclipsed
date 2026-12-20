--[[
	Window
	local Window = Eclipsed:CreateWindow({
		Title = "Eclipsed",
		Subtitle = "v1.0",
		Icon = nil,                          -- Molto icon name (tinted with the accent colour)
		Logo = nil,                          -- nil = built-in Eclipsed logo, asset id / image URL, or false = none
		Size = UDim2.fromOffset(720, 480),
		MinSize = Vector2.new(560, 380),
		SidebarWidth = 196,
		Theme = "Onyx",                      -- preset name or custom table (a theme saved by the user wins)
		Accent = nil,                        -- Color3 override
		ToggleStyle = "Checkbox" | "Switch",
		ToggleKey = Enum.KeyCode.RightShift,
		Scale = 1, AutoScale = true,         -- shrink to fit small screens
		Resizable = true,
		Search = true,
		Watermark = false | true | { Text = "My Hub" },
		KeybindList = false,
		MobileButton = nil,                  -- nil = only on touch devices
		MobileLayout = nil,                  -- phone layout; nil = only on touch devices, true / false to force
		User = { Name, Plan = "Free", Status, Avatar, Mask = true } | false,
		ConfigFolder = "Eclipsed/<PlaceId>",
		SaveConfig = true, AutoSave = true, AutoLoad = true,
		IconProvider = "lucide",
		Font = nil,                          -- font family json path
		ReplacePrevious = true,              -- destroy an older window with the same title
		Style = { ... },                     -- any Style.lua field (sizes, radii, strings, icons...)
	})
]]

local Library = require("Library")
local Services = require("Services")
local Theme = require("Theme")
local Style = require("Style")
local Util = require("Util")
local Icons = require("Icons")
local Logo = require("Logo")
local Config = require("Config")
local Classes = require("Classes")

local Create, Text, Tween = Util.Create, Util.Text, Util.Tween
local Window = Classes.Window
local Players = Services.Players

local function ToSize(value, fallback)
	if typeof(value) == "UDim2" then
		return value
	elseif typeof(value) == "Vector2" then
		return UDim2.fromOffset(value.X, value.Y)
	end
	return fallback
end

function Library:CreateWindow(options)
	options = options or {}
	self:_Init()

	if options.Style then
		Style.Apply(options.Style)
	end
	if options.Font or Style.Font then
		Util.BuildFonts(options.Font or Style.Font)
	end
	if options.IconProvider then
		Icons.SetProvider(options.IconProvider)
	end
	if options.Theme then
		Theme.Apply(options.Theme)
	end
	if options.Accent then
		Theme.SetColor("Accent", options.Accent)
	end
	Icons.Load()

	-- Phone layout: fills the safe screen area, icon-only sidebar, bigger touch targets.
	local mobile = options.MobileLayout
	if mobile == nil then
		local input = Services.UserInputService
		mobile = input.TouchEnabled and not input.MouseEnabled
	end
	mobile = mobile == true
	if mobile then
		Style.Apply(Style.Mobile)
	end

	local window = setmetatable({}, Window)
	window.Mobile = mobile
	window.Title = options.Title or "Eclipsed"
	window.Subtitle = options.Subtitle or ("v" .. Library.Version)
	window.ToggleKey = Util.NormalizeKey(options.ToggleKey or Enum.KeyCode.RightShift)
	window.ToggleStyle = options.ToggleStyle or "Checkbox"
	window.SidebarWidth = mobile and (options.MobileSidebarWidth or Style.MobileSidebarWidth) or (options.SidebarWidth or 196)
	window.MinSize = options.MinSize or Vector2.new(560, 380)
	window.UserScale = options.Scale or 1
	window.AutoScale = options.AutoScale ~= false
	window.Visible = true
	window.Tabs = {}
	window.Categories = {}
	window.Panels = {}
	window._conns = {}
	window._scales = {}
	window._scale = 1
	window._tabOrder = 0
	window.Options = options

	-- Re-running the same script replaces the old window instead of stacking a second one.
	local env = Services.GetEnv()
	env.__EclipsedWindows = env.__EclipsedWindows or {}
	local previous = env.__EclipsedWindows[window.Title]
	if previous and options.ReplacePrevious ~= false and typeof(previous.Destroy) == "function" then
		pcall(previous.Destroy, previous)
	end
	env.__EclipsedWindows[window.Title] = window

	window.Config = Config.new(window, options)

	-- Apply the user's saved interface choices before anything is drawn, so the UI never
	-- starts in the default theme and switches later (the settings tab re-applies them too).
	local saved = window.Config.Meta.Interface
	if typeof(saved.Eclipsed_Theme) == "string" and Theme.Presets[saved.Eclipsed_Theme] then
		Theme.Apply(saved.Eclipsed_Theme)
	end
	if typeof(saved.Eclipsed_Accent) == "table" and typeof(saved.Eclipsed_Accent.Hex) == "string" then
		local ok, color = pcall(Color3.fromHex, saved.Eclipsed_Accent.Hex)
		if ok then
			Theme.SetColor("Accent", color)
		end
	end
	if typeof(saved.Eclipsed_Scale) == "number" then
		window.UserScale = math.clamp(saved.Eclipsed_Scale / 100, 0.3, 2)
	end
	if typeof(saved.Eclipsed_AutoScale) == "boolean" then
		window.AutoScale = saved.Eclipsed_AutoScale
	end
	if typeof(saved.Eclipsed_MenuKey) == "table" and typeof(saved.Eclipsed_MenuKey.Key) == "string" then
		window.ToggleKey = saved.Eclipsed_MenuKey.Key
	end

	local size = ToSize(options.Size, UDim2.fromOffset(720, 480))

	--// Gui & frame ---------------------------------------------------------------

	local gui = Create("ScreenGui", {
		Name = "Eclipsed",
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = options.DisplayOrder or 50,
	})
	Services.ProtectGui(gui)
	if mobile then
		-- Keep clear of the notch and Roblox's own top-bar buttons.
		pcall(function()
			gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
		end)
	end
	window.Gui = gui

	local holder = Create("Frame", {
		Name = "Window",
		BackgroundTransparency = 1,
		Size = size,
		Parent = gui,
	})
	table.insert(window._scales, Create("UIScale", { Parent = holder }))
	window.Holder = holder

	Create("ImageLabel", {
		Name = "Shadow",
		BackgroundTransparency = 1,
		Image = "rbxassetid://6014261993",
		ImageColor3 = Color3.new(0, 0, 0),
		ImageTransparency = Style.ShadowTransparency,
		Visible = Style.Shadow,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(49, 49, 450, 450),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 48, 1, 48),
		ZIndex = 0,
		Parent = holder,
	})

	local body = Create("Frame", {
		Name = "Body",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = Style.BackgroundTransparency,
		Theme = { BackgroundColor3 = "Background" },
		Parent = holder,
	}, { Util.Corner("Window"), Util.Stroke("Border") })
	window.Main = body

	--// Sidebar -------------------------------------------------------------------

	local sidebar = Create("Frame", {
		Name = "Sidebar",
		Size = UDim2.new(0, window.SidebarWidth, 1, 0),
		BackgroundTransparency = Style.BackgroundTransparency,
		Theme = { BackgroundColor3 = "Sidebar" },
		Parent = body,
	}, { Util.Corner("Window") })
	Create("Frame", {
		Name = "Cover",
		BackgroundTransparency = Style.BackgroundTransparency,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0, 12, 1, 0),
		Theme = { BackgroundColor3 = "Sidebar" },
		Parent = sidebar,
	})
	Create("Frame", {
		Name = "Divider",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0, 1, 1, 0),
		Theme = { BackgroundColor3 = "Border" },
		Parent = sidebar,
	})
	window.Sidebar = sidebar

	local header = Create("Frame", {
		Name = "Header",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, Style.HeaderHeight),
		Parent = sidebar,
	})
	local hasLogo = window:_CreateLogo(header, Style.LogoSize, {
		AnchorPoint = mobile and Vector2.new(0.5, 0.5) or Vector2.new(0, 0.5),
		Position = mobile and UDim2.fromScale(0.5, 0.5) or UDim2.new(0, 16, 0.5, 0),
	})
	local textX = hasLogo and (16 + Style.LogoSize + 12) or 16
	window.TitleLabel = Text({
		Name = "Title",
		Text = window.Title,
		FontFace = Util.Fonts.Bold,
		TextSize = 17,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.new(0, textX, 0.5, -11),
		Size = UDim2.new(1, -textX - 12, 0, 18),
		Visible = not mobile,
		Parent = header,
	})
	window.SubtitleLabel = Text({
		Name = "Subtitle",
		Text = window.Subtitle,
		FontFace = Util.Fonts.Regular,
		TextSize = 12,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.new(0, textX, 0.5, 8),
		Size = UDim2.new(1, -textX - 12, 0, 14),
		Visible = not mobile,
		Theme = { TextColor3 = "SubText" },
		Parent = header,
	})

	local hasFooter = options.User ~= false
	window.TabList = Create("ScrollingFrame", {
		Name = "Tabs",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, Style.HeaderHeight),
		Size = UDim2.new(1, -1, 1, -Style.HeaderHeight - (hasFooter and Style.FooterHeight or 8)),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Parent = sidebar,
	}, { Util.List("Vertical", 2), Util.Padding(0, 8, window:_TabInset(), window:_TabInset()) })

	if hasFooter then
		window:_BuildProfile(sidebar, options.User or {})
	end

	--// Content -------------------------------------------------------------------

	local content = Create("Frame", {
		Name = "Content",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(window.SidebarWidth, 0),
		Size = UDim2.new(1, -window.SidebarWidth, 1, 0),
		Parent = body,
	})

	local topbar = Create("Frame", {
		Name = "Topbar",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, Style.TopbarHeight),
		Parent = content,
	})

	local searchWidth = mobile and Style.MobileSearchWidth or (options.SearchWidth or Style.SearchWidth)
	local crumbs = Create("Frame", {
		Name = "Breadcrumb",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(mobile and 14 or 18, 0),
		Size = UDim2.new(1, -searchWidth - 110, 1, 0),
		ClipsDescendants = true,
		Parent = topbar,
	}, { Util.List("Horizontal", 6, "Left", "Center") })
	window.CrumbCategory = Text({
		Name = "Category",
		FontFace = Util.Fonts.SemiBold,
		TextSize = 15,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 1,
		Visible = not mobile, -- phones only show the tab name
		Theme = { TextColor3 = "Accent" },
		Parent = crumbs,
	})
	local separator, hasSeparator = Icons.Create(Style.Icons.Breadcrumb, 14, "SubText", { LayoutOrder = 2, Parent = crumbs })
	if not hasSeparator then
		separator:Destroy()
		separator = Text({
			Text = ">",
			TextSize = 14,
			Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			LayoutOrder = 2,
			Theme = { TextColor3 = "SubText" },
			Parent = crumbs,
		})
	end
	separator.Visible = not mobile
	window.CrumbSeparator = separator
	window.CrumbTab = Text({
		Name = "Tab",
		FontFace = Util.Fonts.SemiBold,
		TextSize = 15,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 3,
		Parent = crumbs,
	})

	local controls = Create("Frame", {
		Name = "Controls",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 0),
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Parent = topbar,
	}, { Util.List("Horizontal", 4, "Right", "Center") })

	local search = Create("Frame", {
		Name = "Search",
		Size = UDim2.fromOffset(searchWidth, 30),
		LayoutOrder = 1,
		Visible = options.Search ~= false,
		Theme = { BackgroundColor3 = "Section" },
		Parent = controls,
	}, { Util.Corner("Element"), Util.Stroke("Border") })
	local searchStroke = search:FindFirstChildOfClass("UIStroke")
	local _, hasSearchIcon = Icons.Create(Style.Icons.Search, 14, "SubText", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 10, 0.5, 0),
		Parent = search,
	})
	local searchX = hasSearchIcon and 30 or 10
	local searchBox = Create("TextBox", {
		Name = "Query",
		BackgroundTransparency = 1,
		PlaceholderText = Style.Strings.Search,
		FontFace = Util.Fonts.Regular,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClipsDescendants = true,
		Position = UDim2.fromOffset(searchX, 0),
		Size = UDim2.new(1, -searchX - 8, 1, 0),
		Theme = { TextColor3 = "Text", PlaceholderColor3 = "Placeholder" },
		Parent = search,
	})
	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		window:_Search(searchBox.Text)
	end)
	searchBox.Focused:Connect(function()
		Theme.Set(searchStroke, "Color", "Accent", 0.12)
	end)
	searchBox.FocusLost:Connect(function()
		Theme.Set(searchStroke, "Color", "Border", 0.12)
	end)
	window.SearchBox = searchBox

	local minimize = Icons.Button(Style.Icons.Minimize, "-", controls, 2)
	minimize.MouseButton1Click:Connect(function()
		window:SetVisible(false)
	end)
	local close = Icons.Button(Style.Icons.Close, "X", controls, 3)
	close.MouseButton1Click:Connect(function()
		window:Dialog({
			Title = string.format(Style.Strings.CloseTitle, window.Title),
			Content = Style.Strings.CloseContent,
			Buttons = {
				{ Title = Style.Strings.Cancel },
				{ Title = Style.Strings.Unload, Style = "Primary", Callback = function()
					Library:Unload()
				end },
			},
		})
	end)

	window.Pages = Create("Frame", {
		Name = "Pages",
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Position = UDim2.fromOffset(0, Style.TopbarHeight),
		Size = UDim2.new(1, 0, 1, -Style.TopbarHeight),
		Parent = content,
	})

	--// Dragging & resizing -------------------------------------------------------

	local function SavePosition()
		window._pos = holder.Position
	end
	if not mobile then -- the phone window is pinned to the screen
		Util.MakeDraggable(header, holder, SavePosition)
		Util.MakeDraggable(topbar, holder, SavePosition)
	end

	local grip = Create("TextButton", {
		Name = "Resize",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -2, 1, -2),
		Size = UDim2.fromOffset(16, 16),
		ZIndex = 5,
		Visible = options.Resizable ~= false and not mobile,
		Parent = body,
	})
	for _, offset in ipairs({ { 11, 5 }, { 11, 8 }, { 8, 8 }, { 11, 11 }, { 8, 11 }, { 5, 11 } }) do
		Create("Frame", {
			Position = UDim2.fromOffset(offset[1] - 1, offset[2] - 1),
			Size = UDim2.fromOffset(2, 2),
			ZIndex = 5,
			Theme = { BackgroundColor3 = "Border" },
			Parent = grip,
		}, { Util.Round() })
	end
	grip.InputBegan:Connect(function(input)
		if not Util.IsPress(input) then
			return
		end
		local start = Util.Pointer(input)
		local startSize = holder.Size
		Util.StartDrag(function(changed)
			local delta = (Util.Pointer(changed) - start) / window._scale
			holder.Size = UDim2.fromOffset(
				math.max(window.MinSize.X, startSize.X.Offset + delta.X),
				math.max(window.MinSize.Y, startSize.Y.Offset + delta.Y)
			)
		end)
	end)

	--// Extras --------------------------------------------------------------------

	window:_BuildTooltip()
	window:_BuildWatermark(options.Watermark)
	window:_BuildKeybindList(options.KeybindList == true)
	window:_BuildMobileButton(options)

	--// Scale & position ----------------------------------------------------------

	window:_ApplyScale()
	if not mobile then -- (the phone layout is sized and placed by _ApplyScale)
		local scale = window._scale
		holder.Position = UDim2.new(0.5, -size.X.Offset * scale / 2, 0.5, -size.Y.Offset * scale / 2)
		window._pos = holder.Position
	end
	window:_Track(gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		window:_ApplyScale()
	end))

	table.insert(Library.Windows, window)
	return window
end

--// Logo ---------------------------------------------------------------------------------

-- Icon (Molto, accent tinted) > Logo image / URL > built-in drawn logo. Logo = false hides it.
function Window:_CreateLogo(parent, size, props)
	local options = self.Options
	props = props or {}
	props.Parent = parent
	if options.Icon then
		local _, found = Icons.Create(options.Icon, size, "Accent", props)
		return found
	end
	if options.Logo == false then
		return false
	end
	local image = options.Logo or Library.Logo
	if image then
		local _, found = Icons.Create(image, size, "Text", props)
		if found then
			return true
		end
	end
	Logo.Create(size, "Text", props)
	return true
end

--// Profile footer -------------------------------------------------------------------

function Window:_BuildProfile(sidebar, user)
	local footer = Create("TextButton", {
		Name = "Profile",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, -1, 0, Style.FooterHeight),
		Parent = sidebar,
	})
	Create("Frame", {
		Name = "Line",
		Position = UDim2.fromOffset(mobile and 8 or 12, 0),
		Size = UDim2.new(1, mobile and -16 or -24, 0, 1),
		Theme = { BackgroundColor3 = "Border" },
		Parent = footer,
	})
	local mobile = self.Mobile
	local avatar = Create("ImageLabel", {
		Name = "Avatar",
		AnchorPoint = mobile and Vector2.new(0.5, 0.5) or Vector2.new(0, 0.5),
		Position = mobile and UDim2.fromScale(0.5, 0.5) or UDim2.new(0, 14, 0.5, 0),
		Size = UDim2.fromOffset(34, 34),
		Theme = { BackgroundColor3 = "Element" },
		Parent = footer,
	}, { Util.Round() })
	local nameLabel = Text({
		Name = "Name",
		FontFace = Util.Fonts.SemiBold,
		TextSize = 14,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.new(0, 58, 0.5, -16),
		Size = UDim2.new(1, -66, 0, 16),
		Visible = not mobile,
		Parent = footer,
	})
	local statusLabel = Text({
		Name = "Status",
		FontFace = Util.Fonts.Regular,
		TextSize = 12,
		RichText = true,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.new(0, 58, 0.5, 2),
		Size = UDim2.new(1, -66, 0, 14),
		Visible = not mobile,
		Theme = { TextColor3 = "SubText" },
		Parent = footer,
	})

	local profile = {
		Name = user.Name or (Services.LocalPlayer and Services.LocalPlayer.Name) or "Player",
		Masked = user.Mask ~= false,
	}

	local function RenderName()
		nameLabel.Text = profile.Masked and Util.Mask(profile.Name) or profile.Name
	end

	function profile.SetName(name)
		profile.Name = tostring(name)
		RenderName()
	end

	function profile.SetStatus(text)
		statusLabel.Text = text
	end

	function profile.SetPlan(plan)
		statusLabel.Text = string.format(Style.Strings.Plan, tostring(plan))
	end

	function profile.SetAvatar(image)
		avatar.Image = Util.Image(image)
	end

	if user.Status then
		profile.SetStatus(user.Status)
	else
		profile.SetPlan(user.Plan or "Free")
	end
	RenderName()

	if user.Avatar then
		profile.SetAvatar(user.Avatar)
	else
		task.spawn(function()
			local userId = user.UserId or (Services.LocalPlayer and Services.LocalPlayer.UserId) or 1
			local ok, image = pcall(Players.GetUserThumbnailAsync, Players, math.max(userId, 1), Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
			if ok then
				avatar.Image = image
			end
		end)
	end

	-- Clicking the profile reveals / hides the name.
	footer.MouseButton1Click:Connect(function()
		profile.Masked = not profile.Masked
		RenderName()
	end)

	self.Profile = profile
end

function Window:SetUser(user)
	if not self.Profile then
		return self
	end
	if user.Name then
		self.Profile.SetName(user.Name)
	end
	if user.Status then
		self.Profile.SetStatus(user.Status)
	elseif user.Plan then
		self.Profile.SetPlan(user.Plan)
	end
	if user.Avatar then
		self.Profile.SetAvatar(user.Avatar)
	end
	return self
end

--// Visibility, scale, misc ------------------------------------------------------------

function Window:_Track(connection)
	table.insert(self._conns, connection)
	return connection
end

-- Horizontal padding of the sidebar tab list (the active-tab indicator sits in it).
function Window:_TabInset()
	return self.Mobile and 8 or 12
end

function Window:_ApplyScale()
	local scale = self.UserScale
	if self.Mobile then
		self:_FitMobile(scale)
	elseif self.AutoScale and self.Gui then
		local viewport = self.Gui.AbsoluteSize
		local size = self.Holder and self.Holder.Size or UDim2.fromOffset(720, 480)
		if viewport.X > 10 and size.X.Offset > 0 and size.Y.Offset > 0 then
			local fit = math.min((viewport.X - 24) / size.X.Offset, (viewport.Y - 24) / size.Y.Offset)
			scale = scale * math.clamp(fit, 0.45, 1)
		end
	end
	self._scale = scale
	for _, uiScale in ipairs(self._scales) do
		if uiScale.Parent then
			uiScale.Scale = scale
		end
	end
end

-- Phone layout: the window fills the safe screen area (up to MobileMaxSize) at the user's scale.
function Window:_FitMobile(scale)
	local holder = self.Holder
	if not (self.Gui and holder) then
		return
	end
	local viewport = self.Gui.AbsoluteSize
	if viewport.X <= 10 or viewport.Y <= 10 then
		return
	end
	local margin = Style.MobileMargin
	local maxSize = Style.MobileMaxSize
	local width = math.min(viewport.X - margin * 2, maxSize.X * scale)
	local height = math.min(viewport.Y - margin * 2, maxSize.Y * scale)
	holder.Size = UDim2.fromOffset(math.floor(width / scale), math.floor(height / scale))
	holder.Position = UDim2.fromOffset(math.floor((viewport.X - width) / 2), math.floor((viewport.Y - height) / 2))
	self._pos = holder.Position
end

function Window:SetScale(scale)
	self.UserScale = math.clamp(tonumber(scale) or 1, 0.3, 2)
	self:_ApplyScale()
	return self
end

function Window:SetVisible(visible)
	visible = visible ~= false
	if self.Visible == visible then
		return self
	end
	self.Visible = visible
	local holder = self.Holder
	if visible then
		holder.Visible = true
		holder.Position = self._pos + UDim2.fromOffset(0, 12)
		Tween(holder, { Position = self._pos }, 0.25)
	else
		holder.Visible = false
		if not self._hintShown then
			self._hintShown = true
			Library:Notify({
				Title = self.Title,
				Content = self._mobileButton and Style.Strings.ReopenHintMobile
					or string.format(Style.Strings.ReopenHint, Util.KeyName(self.ToggleKey)),
				Duration = 4,
			})
		end
	end
	for _, panel in ipairs(self.Panels) do
		if panel.HideWithWindow then
			panel.Frame.Visible = visible and panel.Visible
		end
	end
	return self
end

function Window:Toggle()
	return self:SetVisible(not self.Visible)
end

function Window:SetToggleKey(key)
	self.ToggleKey = Util.NormalizeKey(key)
	return self
end

function Window:SetTitle(text)
	self.Title = text
	self.TitleLabel.Text = text
	return self
end

function Window:SetSubtitle(text)
	self.Subtitle = text
	self.SubtitleLabel.Text = text
	return self
end

function Window:Notify(...)
	return Library:Notify(...)
end

function Window:OnUnload(fn)
	Library:OnUnload(fn)
end

--// Search ------------------------------------------------------------------------------

function Window:_Search(query)
	query = string.lower(Util.Trim(query))
	local active = query ~= ""
	local firstHit

	for _, tab in ipairs(self.Tabs) do
		local tabHits = 0
		for _, section in ipairs(tab.Sections) do
			local sectionMatch = active and string.find(string.lower(section.Title), query, 1, true) ~= nil
			local hits = 0
			for _, element in ipairs(section.Elements) do
				local match = true
				if active and not sectionMatch then
					local haystack = string.lower(tostring(element.Title or "") .. " " .. tostring(element.Description or ""))
					match = string.find(haystack, query, 1, true) ~= nil
				end
				element._searchHidden = not match
				element:_UpdateVisibility()
				if match and element._visible and not element._depHidden then
					hits = hits + 1
				end
			end
			section._searchHidden = active and hits == 0
			section:_UpdateVisibility()
			local show = section.Card.Visible
			if show then
				tabHits = tabHits + hits
			end
		end
		tab.Empty.Visible = active and tabHits == 0
		tab:_SetDimmed(active and tabHits == 0)
		if active and tabHits > 0 and not firstHit then
			firstHit = tab
		end
	end

	-- Jump to a tab that has results when the current one has none.
	if active and firstHit and self.ActiveTab and self.ActiveTab.Empty.Visible then
		self:SelectTab(firstHit)
	end
end

--// Destroy -----------------------------------------------------------------------------

function Window:Destroy()
	if self._destroyed then
		return
	end
	self._destroyed = true
	Services.Elevate()
	if self.Config then
		pcall(self.Config.Flush, self.Config)
		self.Config._destroyed = true
	end
	for _, connection in ipairs(self._conns) do
		pcall(function()
			connection:Disconnect()
		end)
	end
	self._conns = {}
	for index = #Library._keybinds, 1, -1 do
		if Library._keybinds[index].Window == self then
			table.remove(Library._keybinds, index)
		end
	end
	for flag, option in pairs(Library.Options) do
		if option.Window == self then
			option._destroyed = true
			Library.Options[flag] = nil
		end
	end
	if self.Gui then
		Services.SafeDestroy(self.Gui)
	end
	local index = table.find(Library.Windows, self)
	if index then
		table.remove(Library.Windows, index)
	end
	local env = Services.GetEnv()
	if env.__EclipsedWindows and env.__EclipsedWindows[self.Title] == self then
		env.__EclipsedWindows[self.Title] = nil
	end
	if #Library.Windows == 0 and not Library.Unloaded then
		Library:Unload()
	end
end

return true
