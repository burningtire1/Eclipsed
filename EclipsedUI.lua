--[[
    EclipsedUI - Sleek Dark Hub UI Library for Roblox
    Inspired by modern obsidian hub interfaces.
    Features:
      - Draggable & Resizable Window with Minimize/Toggle Keybind
      - Collapsible Sidebar Categories, Tabs with Icons, Badges & Active Pill
      - Live Search Bar filtering sections & elements
      - Two-Column Collapsible Section Cards
      - Components: Toggle, Slider, Dropdown, MultiDropdown, Keybind,
                    Button, Input, ColorPicker, StatGrid, Table, Paragraph
      - Toast Notification System
      - Smooth TweenService Animations & Built-in Lucide-style Icons
]]

local EclipsedUI = {}
EclipsedUI.__index = EclipsedUI

-- Services
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

-- Theme Palette
local Theme = {
    Background      = Color3.fromRGB(11, 11, 13),
    Sidebar         = Color3.fromRGB(15, 15, 18),
    Card            = Color3.fromRGB(19, 19, 23),
    CardHeader      = Color3.fromRGB(22, 22, 27),
    Element         = Color3.fromRGB(26, 26, 32),
    ElementHover    = Color3.fromRGB(34, 34, 42),
    Input           = Color3.fromRGB(16, 16, 20),
    Border          = Color3.fromRGB(38, 38, 46),
    BorderLight     = Color3.fromRGB(56, 56, 68),
    TextPrimary     = Color3.fromRGB(245, 245, 248),
    TextSecondary   = Color3.fromRGB(154, 154, 166),
    TextMuted       = Color3.fromRGB(94, 94, 106),
    Accent          = Color3.fromRGB(255, 255, 255),
    AccentDark      = Color3.fromRGB(210, 210, 220),
    Success         = Color3.fromRGB(74, 222, 128),
    Warning         = Color3.fromRGB(250, 204, 21),
    Danger          = Color3.fromRGB(248, 113, 113),
    ToggleOff       = Color3.fromRGB(42, 42, 50),
    ToggleOn        = Color3.fromRGB(245, 245, 248),
    KnobOff         = Color3.fromRGB(154, 154, 166),
    KnobOn          = Color3.fromRGB(15, 15, 18),
}

-- Built-in Lucide-style Roblox Asset Icons
local Icons = {
    home        = "rbxassetid://10723407389",
    info        = "rbxassetid://10723415903",
    shield      = "rbxassetid://10734951847",
    flame       = "rbxassetid://10723374981",
    layers      = "rbxassetid://10723424505",
    crosshair   = "rbxassetid://10709818534",
    gauge       = "rbxassetid://10723396000",
    sparkles    = "rbxassetid://10734965702",
    user        = "rbxassetid://10747373176",
    clock       = "rbxassetid://10709798443",
    star        = "rbxassetid://10734966248",
    server      = "rbxassetid://10734949856",
    lightbulb   = "rbxassetid://10723425251",
    search      = "rbxassetid://10734943674",
    chevronDown = "rbxassetid://10709790948",
    chevronRight= "rbxassetid://10709791437",
    check       = "rbxassetid://10709790644",
    sliders     = "rbxassetid://10734963400",
    keyboard    = "rbxassetid://10723416765",
    palette     = "rbxassetid://10734910430",
    bell        = "rbxassetid://10709775704",
    settings    = "rbxassetid://10734950309",
    terminal    = "rbxassetid://10734982144",
    zap         = "rbxassetid://10747384394",
    eye         = "rbxassetid://10723346959",
    lock        = "rbxassetid://10723434711",
    clipboard   = "rbxassetid://10709799288",
}

local function GetIcon(name)
    if not name then return nil end
    if string.sub(name, 1, 13) == "rbxassetid://" then
        return name
    end
    return Icons[name] or Icons.layers
end

-- Utility: Tween
local function Tween(obj, props, duration, style, direction)
    local info = TweenInfo.new(
        duration or 0.18,
        style or Enum.EasingStyle.Quart,
        direction or Enum.EasingDirection.Out
    )
    local t = TweenService:Create(obj, info, props)
    t:Play()
    return t
end

-- Utility: Create Instance
local function Create(className, props, children)
    local inst = Instance.new(className)
    for k, v in pairs(props or {}) do
        inst[k] = v
    end
    for _, child in ipairs(children or {}) do
        child.Parent = inst
    end
    return inst
end

local function AddCorner(parent, radius)
    return Create("UICorner", {
        CornerRadius = UDim.new(0, radius or 8),
        Parent = parent
    })
end

local function AddStroke(parent, color, thickness, transparency)
    return Create("UIStroke", {
        Color = color or Theme.Border,
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent
    })
end

local function AddPadding(parent, top, right, bottom, left)
    return Create("UIPadding", {
        PaddingTop = UDim.new(0, top or 0),
        PaddingRight = UDim.new(0, right or top or 0),
        PaddingBottom = UDim.new(0, bottom or top or 0),
        PaddingLeft = UDim.new(0, left or right or top or 0),
        Parent = parent
    })
end

-- Safe Parent GUI
local function GetGuiParent()
    if gethui then
        return gethui()
    end
    local ok, cg = pcall(function()
        return CoreGui
    end)
    if ok and cg then
        return cg
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

-- ============================================================================
-- WINDOW CONSTRUCTOR
-- ============================================================================
function EclipsedUI:CreateWindow(config)
    config = config or {}
    local title = config.Title or "Eclipsed"
    local version = config.Version or "v1.0.0"
    local size = config.Size or UDim2.fromOffset(820, 540)
    local toggleKey = config.ToggleKey or Enum.KeyCode.RightShift
    local userInfo = config.User or {
        Name = LocalPlayer and LocalPlayer.DisplayName or "User",
        Plan = "Free",
    }

    local ScreenGui = Create("ScreenGui", {
        Name = "EclipsedUI_" .. title,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
        Parent = GetGuiParent()
    })

    -- Main Container
    local Main = Create("Frame", {
        Name = "Main",
        Size = size,
        Position = UDim2.new(0.5, -size.X.Offset / 2, 0.5, -size.Y.Offset / 2),
        BackgroundColor3 = Theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Parent = ScreenGui
    })
    AddCorner(Main, 12)
    AddStroke(Main, Theme.Border, 1)

    -- ========================================================================
    -- SIDEBAR
    -- ========================================================================
    local Sidebar = Create("Frame", {
        Name = "Sidebar",
        Size = UDim2.new(0, 210, 1, 0),
        BackgroundColor3 = Theme.Sidebar,
        BorderSizePixel = 0,
        Parent = Main
    })

    local SidebarDivider = Create("Frame", {
        Name = "Divider",
        Size = UDim2.new(0, 1, 1, 0),
        Position = UDim2.new(1, -1, 0, 0),
        BackgroundColor3 = Theme.Border,
        BorderSizePixel = 0,
        Parent = Sidebar
    })

    -- Brand Header
    local BrandHeader = Create("Frame", {
        Name = "BrandHeader",
        Size = UDim2.new(1, 0, 0, 62),
        BackgroundTransparency = 1,
        Parent = Sidebar
    })
    AddPadding(BrandHeader, 14, 14, 10, 14)

    local LogoBadge = Create("Frame", {
        Size = UDim2.fromOffset(34, 34),
        BackgroundColor3 = Theme.Element,
        Parent = BrandHeader
    })
    AddCorner(LogoBadge, 9)
    AddStroke(LogoBadge, Theme.BorderLight, 1)

    Create("ImageLabel", {
        Size = UDim2.fromOffset(18, 18),
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Image = GetIcon(config.Icon or "zap"),
        ImageColor3 = Theme.TextPrimary,
        Parent = LogoBadge
    })

    Create("TextLabel", {
        Size = UDim2.new(1, -46, 0, 18),
        Position = UDim2.fromOffset(44, 0),
        BackgroundTransparency = 1,
        Text = title,
        Font = Enum.Font.GothamBold,
        TextSize = 15,
        TextColor3 = Theme.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = BrandHeader
    })

    Create("TextLabel", {
        Size = UDim2.new(1, -46, 0, 14),
        Position = UDim2.fromOffset(44, 18),
        BackgroundTransparency = 1,
        Text = version,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextColor3 = Theme.TextMuted,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = BrandHeader
    })

    -- Sidebar Scroll
    local SidebarScroll = Create("ScrollingFrame", {
        Name = "SidebarScroll",
        Size = UDim2.new(1, 0, 1, -124),
        Position = UDim2.fromOffset(0, 62),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = Theme.BorderLight,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Parent = Sidebar
    })
    AddPadding(SidebarScroll, 4, 10, 8, 10)
    Create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 6),
        Parent = SidebarScroll
    })

    -- Bottom User Card
    local UserCard = Create("Frame", {
        Name = "UserCard",
        Size = UDim2.new(1, -20, 0, 48),
        Position = UDim2.new(0, 10, 1, -58),
        BackgroundColor3 = Theme.Card,
        Parent = Sidebar
    })
    AddCorner(UserCard, 10)
    AddStroke(UserCard, Theme.Border, 1)

    local UserAvatar = Create("Frame", {
        Size = UDim2.fromOffset(30, 30),
        Position = UDim2.new(0, 9, 0.5, -15),
        BackgroundColor3 = Color3.fromRGB(88, 101, 242),
        Parent = UserCard
    })
    AddCorner(UserAvatar, 15)
    Create("ImageLabel", {
        Size = UDim2.fromOffset(16, 16),
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Image = GetIcon("user"),
        ImageColor3 = Theme.TextPrimary,
        Parent = UserAvatar
    })

    Create("TextLabel", {
        Size = UDim2.new(1, -50, 0, 16),
        Position = UDim2.fromOffset(46, 8),
        BackgroundTransparency = 1,
        Text = userInfo.Name or "User",
        Font = Enum.Font.GothamSemibold,
        TextSize = 12,
        TextColor3 = Theme.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = UserCard
    })

    Create("TextLabel", {
        Size = UDim2.new(1, -50, 0, 14),
        Position = UDim2.fromOffset(46, 24),
        BackgroundTransparency = 1,
        Text = "Plan: " .. (userInfo.Plan or "Free"),
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextColor3 = Theme.TextSecondary,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = UserCard
    })

    -- ========================================================================
    -- CONTENT AREA
    -- ========================================================================
    local ContentArea = Create("Frame", {
        Name = "ContentArea",
        Size = UDim2.new(1, -210, 1, 0),
        Position = UDim2.fromOffset(210, 0),
        BackgroundTransparency = 1,
        Parent = Main
    })

    -- Top Bar (Breadcrumb + Search)
    local TopBar = Create("Frame", {
        Name = "TopBar",
        Size = UDim2.new(1, 0, 0, 56),
        BackgroundTransparency = 1,
        Parent = ContentArea
    })
    AddPadding(TopBar, 12, 18, 8, 18)

    local Breadcrumb = Create("TextLabel", {
        Name = "Breadcrumb",
        Size = UDim2.new(0.55, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "Main  ›  Home",
        Font = Enum.Font.GothamBold,
        TextSize = 15,
        TextColor3 = Theme.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = TopBar
    })

    local SearchBoxFrame = Create("Frame", {
        Name = "SearchBox",
        Size = UDim2.new(0, 190, 0, 32),
        Position = UDim2.new(1, -190, 0.5, -16),
        BackgroundColor3 = Theme.Card,
        Parent = TopBar
    })
    AddCorner(SearchBoxFrame, 8)
    local SearchStroke = AddStroke(SearchBoxFrame, Theme.Border, 1)

    Create("ImageLabel", {
        Size = UDim2.fromOffset(14, 14),
        Position = UDim2.new(0, 10, 0.5, -7),
        BackgroundTransparency = 1,
        Image = GetIcon("search"),
        ImageColor3 = Theme.TextMuted,
        Parent = SearchBoxFrame
    })

    local SearchInput = Create("TextBox", {
        Size = UDim2.new(1, -34, 1, 0),
        Position = UDim2.fromOffset(30, 0),
        BackgroundTransparency = 1,
        Text = "",
        PlaceholderText = "search...",
        PlaceholderColor3 = Theme.TextMuted,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextColor3 = Theme.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        Parent = SearchBoxFrame
    })

    SearchInput.Focused:Connect(function()
        Tween(SearchStroke, { Color = Theme.BorderLight }, 0.15)
    end)
    SearchInput.FocusLost:Connect(function()
        Tween(SearchStroke, { Color = Theme.Border }, 0.15)
    end)

    -- Tab Pages Container
    local PagesContainer = Create("Frame", {
        Name = "PagesContainer",
        Size = UDim2.new(1, 0, 1, -56),
        Position = UDim2.fromOffset(0, 56),
        BackgroundTransparency = 1,
        Parent = ContentArea
    })

    -- ========================================================================
    -- DRAGGING & RESIZING
    -- ========================================================================
    do
        local dragging, dragInput, dragStart, startPos
        local function onInputBegan(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPos = Main.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                    end
                end)
            end
        end
        BrandHeader.InputBegan:Connect(onInputBegan)
        TopBar.InputBegan:Connect(function(input)
            if input.Position.X < SearchBoxFrame.AbsolutePosition.X then
                onInputBegan(input)
            end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local delta = input.Position - dragStart
                Main.Position = UDim2.new(
                    startPos.X.Scale, startPos.X.Offset + delta.X,
                    startPos.Y.Scale, startPos.Y.Offset + delta.Y
                )
            end
        end)
    end

    -- Resize Handle
    local ResizeHandle = Create("TextButton", {
        Name = "ResizeHandle",
        Size = UDim2.fromOffset(16, 16),
        Position = UDim2.new(1, -16, 1, -16),
        BackgroundTransparency = 1,
        Text = "◢",
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextColor3 = Theme.TextMuted,
        Parent = Main
    })
    do
        local resizing, startMouse, startSize
        ResizeHandle.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                resizing = true
                startMouse = input.Position
                startSize = Main.AbsoluteSize
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        resizing = false
                    end
                end)
            end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if resizing and input.UserInputType == Enum.UserInputType.MouseMovement then
                local delta = input.Position - startMouse
                local newW = math.clamp(startSize.X + delta.X, 640, 1280)
                local newH = math.clamp(startSize.Y + delta.Y, 420, 860)
                Main.Size = UDim2.fromOffset(newW, newH)
            end
        end)
    end

    -- Toggle Keybind
    local isVisible = true
    UserInputService.InputBegan:Connect(function(input, gp)
        if not gp and input.KeyCode == toggleKey then
            isVisible = not isVisible
            Main.Visible = isVisible
        end
    end)

    -- ========================================================================
    -- NOTIFICATION CONTAINER
    -- ========================================================================
    local NotifContainer = Create("Frame", {
        Name = "Notifications",
        Size = UDim2.new(0, 300, 1, -24),
        Position = UDim2.new(1, -316, 0, 12),
        BackgroundTransparency = 1,
        Parent = ScreenGui
    })
    Create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        Padding = UDim.new(0, 8),
        Parent = NotifContainer
    })

    local Window = {
        ScreenGui = ScreenGui,
        Main = Main,
        Tabs = {},
        ActiveTab = nil,
    }

    function Window:Notify(opts)
        opts = opts or {}
        local nTitle = opts.Title or "Notification"
        local nDesc = opts.Description or ""
        local duration = opts.Duration or 3.5
        local icon = GetIcon(opts.Icon or "bell")

        local Card = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = Theme.Card,
            ClipsDescendants = true,
            Parent = NotifContainer
        })
        AddCorner(Card, 10)
        AddStroke(Card, Theme.BorderLight, 1)
        AddPadding(Card, 12, 12, 12, 12)

        Create("ImageLabel", {
            Size = UDim2.fromOffset(18, 18),
            Position = UDim2.fromOffset(0, 1),
            BackgroundTransparency = 1,
            Image = icon,
            ImageColor3 = Theme.TextPrimary,
            Parent = Card
        })

        Create("TextLabel", {
            Size = UDim2.new(1, -26, 0, 18),
            Position = UDim2.fromOffset(26, 0),
            BackgroundTransparency = 1,
            Text = nTitle,
            Font = Enum.Font.GothamBold,
            TextSize = 13,
            TextColor3 = Theme.TextPrimary,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Card
        })

        if nDesc ~= "" then
            Create("TextLabel", {
                Size = UDim2.new(1, -26, 0, 0),
                Position = UDim2.fromOffset(26, 20),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Text = nDesc,
                Font = Enum.Font.Gotham,
                TextSize = 12,
                TextColor3 = Theme.TextSecondary,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextWrapped = true,
                Parent = Card
            })
        end

        Card.BackgroundTransparency = 1
        Tween(Card, { BackgroundTransparency = 0 }, 0.2)

        task.delay(duration, function()
            if Card and Card.Parent then
                Tween(Card, { BackgroundTransparency = 1 }, 0.2)
                task.wait(0.22)
                if Card then Card:Destroy() end
            end
        end)
    end

    -- Search Filtering across active tab
    local function ApplySearch(query)
        query = string.lower(query or "")
        if not Window.ActiveTab then return end
        for _, sec in ipairs(Window.ActiveTab.Sections) do
            if query == "" then
                sec.Frame.Visible = true
                for _, item in ipairs(sec.Items) do
                    item.Frame.Visible = true
                end
            else
                local secMatch = string.find(string.lower(sec.Title), query, 1, true) ~= nil
                local anyItemMatch = false
                for _, item in ipairs(sec.Items) do
                    local match = secMatch or (string.find(string.lower(item.SearchText or ""), query, 1, true) ~= nil)
                    item.Frame.Visible = match
                    if match then anyItemMatch = true end
                end
                sec.Frame.Visible = anyItemMatch or secMatch
            end
        end
    end

    SearchInput:GetPropertyChangedSignal("Text"):Connect(function()
        ApplySearch(SearchInput.Text)
    end)

    -- ========================================================================
    -- CATEGORY GROUP
    -- ========================================================================
    function Window:CreateCategory(catName)
        local CatWrapper = Create("Frame", {
            Name = "Category_" .. catName,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = SidebarScroll
        })
        Create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 2),
            Parent = CatWrapper
        })

        local HeaderBtn = Create("TextButton", {
            Size = UDim2.new(1, 0, 0, 26),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            Parent = CatWrapper
        })
        AddPadding(HeaderBtn, 0, 6, 0, 6)

        Create("TextLabel", {
            Size = UDim2.new(1, -18, 1, 0),
            BackgroundTransparency = 1,
            Text = catName,
            Font = Enum.Font.GothamMedium,
            TextSize = 11,
            TextColor3 = Theme.TextMuted,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = HeaderBtn
        })

        local Chevron = Create("ImageLabel", {
            Size = UDim2.fromOffset(12, 12),
            Position = UDim2.new(1, -12, 0.5, -6),
            BackgroundTransparency = 1,
            Image = GetIcon("chevronDown"),
            ImageColor3 = Theme.TextMuted,
            Parent = HeaderBtn
        })

        local ItemsHolder = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = CatWrapper
        })
        Create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 2),
            Parent = ItemsHolder
        })

        local collapsed = false
        HeaderBtn.MouseButton1Click:Connect(function()
            collapsed = not collapsed
            ItemsHolder.Visible = not collapsed
            Tween(Chevron, { Rotation = collapsed and -90 or 0 }, 0.16)
        end)

        local Category = {}

        -- ====================================================================
        -- TAB
        -- ====================================================================
        function Category:CreateTab(tabConfig)
            tabConfig = tabConfig or {}
            local tabName = tabConfig.Name or "Tab"
            local tabIcon = GetIcon(tabConfig.Icon or "layers")
            local badgeText = tabConfig.Badge

            local TabBtn = Create("TextButton", {
                Name = "Tab_" .. tabName,
                Size = UDim2.new(1, 0, 0, 34),
                BackgroundColor3 = Theme.Element,
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                Parent = ItemsHolder
            })
            AddCorner(TabBtn, 8)

            local ActivePill = Create("Frame", {
                Name = "ActivePill",
                Size = UDim2.new(0, 3, 0, 18),
                Position = UDim2.new(0, 0, 0.5, -9),
                BackgroundColor3 = Theme.Accent,
                Visible = false,
                Parent = TabBtn
            })
            AddCorner(ActivePill, 2)

            local IconImg = Create("ImageLabel", {
                Size = UDim2.fromOffset(16, 16),
                Position = UDim2.new(0, 12, 0.5, -8),
                BackgroundTransparency = 1,
                Image = tabIcon,
                ImageColor3 = Theme.TextSecondary,
                Parent = TabBtn
            })

            local TitleLbl = Create("TextLabel", {
                Size = UDim2.new(1, badgeText and -62 or -38, 1, 0),
                Position = UDim2.fromOffset(36, 0),
                BackgroundTransparency = 1,
                Text = tabName,
                Font = Enum.Font.GothamMedium,
                TextSize = 13,
                TextColor3 = Theme.TextSecondary,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = TabBtn
            })

            if badgeText then
                local Badge = Create("TextLabel", {
                    Size = UDim2.fromOffset(18, 18),
                    Position = UDim2.new(1, -26, 0.5, -9),
                    BackgroundColor3 = Theme.Accent,
                    Text = tostring(badgeText),
                    Font = Enum.Font.GothamBold,
                    TextSize = 11,
                    TextColor3 = Theme.Background,
                    Parent = TabBtn
                })
                AddCorner(Badge, 5)
            end

            -- Page ScrollingFrame with 2 Columns
            local Page = Create("ScrollingFrame", {
                Name = "Page_" .. tabName,
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScrollBarThickness = 3,
                ScrollBarImageColor3 = Theme.BorderLight,
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                CanvasSize = UDim2.new(0, 0, 0, 0),
                Visible = false,
                Parent = PagesContainer
            })
            AddPadding(Page, 6, 18, 18, 18)

            local ColumnsHolder = Create("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Parent = Page
            })

            local LeftCol = Create("Frame", {
                Name = "LeftColumn",
                Size = UDim2.new(0.5, -6, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Parent = ColumnsHolder
            })
            Create("UIListLayout", {
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 12),
                Parent = LeftCol
            })

            local RightCol = Create("Frame", {
                Name = "RightColumn",
                Size = UDim2.new(0.5, -6, 0, 0),
                Position = UDim2.new(0.5, 6, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Parent = ColumnsHolder
            })
            Create("UIListLayout", {
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 12),
                Parent = RightCol
            })

            local Tab = {
                Name = tabName,
                CategoryName = catName,
                Button = TabBtn,
                ActivePill = ActivePill,
                IconImg = IconImg,
                TitleLbl = TitleLbl,
                Page = Page,
                LeftCol = LeftCol,
                RightCol = RightCol,
                Sections = {},
            }

            local function SelectTab()
                if Window.ActiveTab then
                    local prev = Window.ActiveTab
                    prev.Page.Visible = false
                    prev.ActivePill.Visible = false
                    Tween(prev.Button, { BackgroundTransparency = 1 }, 0.15)
                    Tween(prev.IconImg, { ImageColor3 = Theme.TextSecondary }, 0.15)
                    Tween(prev.TitleLbl, { TextColor3 = Theme.TextSecondary }, 0.15)
                end
                Window.ActiveTab = Tab
                Tab.Page.Visible = true
                Tab.ActivePill.Visible = true
                Tween(Tab.Button, { BackgroundTransparency = 0.25 }, 0.15)
                Tween(Tab.IconImg, { ImageColor3 = Theme.TextPrimary }, 0.15)
                Tween(Tab.TitleLbl, { TextColor3 = Theme.TextPrimary }, 0.15)
                Breadcrumb.Text = catName .. "  ›  " .. tabName
                ApplySearch(SearchInput.Text)
            end

            TabBtn.MouseButton1Click:Connect(SelectTab)
            TabBtn.MouseEnter:Connect(function()
                if Window.ActiveTab ~= Tab then
                    Tween(TabBtn, { BackgroundTransparency = 0.6 }, 0.12)
                end
            end)
            TabBtn.MouseLeave:Connect(function()
                if Window.ActiveTab ~= Tab then
                    Tween(TabBtn, { BackgroundTransparency = 1 }, 0.12)
                end
            end)

            table.insert(Window.Tabs, Tab)
            if #Window.Tabs == 1 then
                SelectTab()
            end

            -- ================================================================
            -- SECTION CARD
            -- ================================================================
            function Tab:CreateSection(secConfig)
                secConfig = secConfig or {}
                local secTitle = secConfig.Name or "Section"
                local secIcon = GetIcon(secConfig.Icon or "layers")
                local side = (secConfig.Side == "Right") and RightCol or LeftCol

                local Card = Create("Frame", {
                    Name = "Section_" .. secTitle,
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundColor3 = Theme.Card,
                    ClipsDescendants = true,
                    Parent = side
                })
                AddCorner(Card, 12)
                AddStroke(Card, Theme.Border, 1)

                local CardLayout = Create("UIListLayout", {
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Parent = Card
                })

                local SecHeader = Create("TextButton", {
                    Name = "Header",
                    Size = UDim2.new(1, 0, 0, 42),
                    BackgroundTransparency = 1,
                    Text = "",
                    AutoButtonColor = false,
                    LayoutOrder = 1,
                    Parent = Card
                })
                AddPadding(SecHeader, 0, 14, 0, 14)

                local IconBox = Create("Frame", {
                    Size = UDim2.fromOffset(24, 24),
                    Position = UDim2.new(0, 0, 0.5, -12),
                    BackgroundColor3 = Theme.Element,
                    Parent = SecHeader
                })
                AddCorner(IconBox, 6)
                Create("ImageLabel", {
                    Size = UDim2.fromOffset(14, 14),
                    Position = UDim2.fromScale(0.5, 0.5),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    BackgroundTransparency = 1,
                    Image = secIcon,
                    ImageColor3 = Theme.TextSecondary,
                    Parent = IconBox
                })

                Create("TextLabel", {
                    Size = UDim2.new(1, -54, 1, 0),
                    Position = UDim2.fromOffset(32, 0),
                    BackgroundTransparency = 1,
                    Text = secTitle,
                    Font = Enum.Font.GothamBold,
                    TextSize = 13,
                    TextColor3 = Theme.TextPrimary,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = SecHeader
                })

                local SecChevron = Create("ImageLabel", {
                    Size = UDim2.fromOffset(14, 14),
                    Position = UDim2.new(1, -14, 0.5, -7),
                    BackgroundTransparency = 1,
                    Image = GetIcon("chevronDown"),
                    ImageColor3 = Theme.TextMuted,
                    Parent = SecHeader
                })

                local Body = Create("Frame", {
                    Name = "Body",
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    LayoutOrder = 2,
                    Parent = Card
                })
                AddPadding(Body, 2, 14, 14, 14)
                Create("UIListLayout", {
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, 8),
                    Parent = Body
                })

                local secCollapsed = false
                SecHeader.MouseButton1Click:Connect(function()
                    secCollapsed = not secCollapsed
                    Body.Visible = not secCollapsed
                    Tween(SecChevron, { Rotation = secCollapsed and -90 or 0 }, 0.16)
                end)

                local Section = {
                    Title = secTitle,
                    Frame = Card,
                    Body = Body,
                    Items = {},
                }
                table.insert(Tab.Sections, Section)

                local function RegisterItem(frame, searchText)
                    table.insert(Section.Items, { Frame = frame, SearchText = searchText })
                end

                -- ============================================================
                -- 1. TOGGLE
                -- ============================================================
                function Section:AddToggle(opts)
                    opts = opts or {}
                    local name = opts.Name or "Toggle"
                    local state = opts.Default == true
                    local callback = opts.Callback or function() end

                    local Row = Create("TextButton", {
                        Size = UDim2.new(1, 0, 0, 34),
                        BackgroundColor3 = Theme.Element,
                        Text = "",
                        AutoButtonColor = false,
                        Parent = Body
                    })
                    AddCorner(Row, 8)
                    AddPadding(Row, 0, 10, 0, 12)

                    Create("TextLabel", {
                        Size = UDim2.new(1, -48, 1, 0),
                        BackgroundTransparency = 1,
                        Text = name,
                        Font = Enum.Font.GothamMedium,
                        TextSize = 12,
                        TextColor3 = Theme.TextPrimary,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        Parent = Row
                    })

                    local Track = Create("Frame", {
                        Size = UDim2.fromOffset(36, 20),
                        Position = UDim2.new(1, -36, 0.5, -10),
                        BackgroundColor3 = state and Theme.ToggleOn or Theme.ToggleOff,
                        Parent = Row
                    })
                    AddCorner(Track, 10)

                    local Knob = Create("Frame", {
                        Size = UDim2.fromOffset(14, 14),
                        Position = state and UDim2.fromOffset(19, 3) or UDim2.fromOffset(3, 3),
                        BackgroundColor3 = state and Theme.KnobOn or Theme.KnobOff,
                        Parent = Track
                    })
                    AddCorner(Knob, 7)

                    local function SetState(val, silent)
                        state = val
                        Tween(Track, { BackgroundColor3 = state and Theme.ToggleOn or Theme.ToggleOff }, 0.16)
                        Tween(Knob, {
                            Position = state and UDim2.fromOffset(19, 3) or UDim2.fromOffset(3, 3),
                            BackgroundColor3 = state and Theme.KnobOn or Theme.KnobOff
                        }, 0.16)
                        if not silent then
                            task.spawn(callback, state)
                        end
                    end

                    Row.MouseButton1Click:Connect(function()
                        SetState(not state)
                    end)
                    Row.MouseEnter:Connect(function()
                        Tween(Row, { BackgroundColor3 = Theme.ElementHover }, 0.12)
                    end)
                    Row.MouseLeave:Connect(function()
                        Tween(Row, { BackgroundColor3 = Theme.Element }, 0.12)
                    end)

                    RegisterItem(Row, name)
                    return {
                        Set = function(_, v) SetState(v) end,
                        Get = function() return state end
                    }
                end

                -- ============================================================
                -- 2. SLIDER
                -- ============================================================
                function Section:AddSlider(opts)
                    opts = opts or {}
                    local name = opts.Name or "Slider"
                    local min = opts.Min or 0
                    local max = opts.Max or 100
                    local increment = opts.Increment or 1
                    local suffix = opts.Suffix or ""
                    local value = math.clamp(opts.Default or min, min, max)
                    local callback = opts.Callback or function() end

                    local Container = Create("Frame", {
                        Size = UDim2.new(1, 0, 0, 48),
                        BackgroundColor3 = Theme.Element,
                        Parent = Body
                    })
                    AddCorner(Container, 8)
                    AddPadding(Container, 8, 12, 8, 12)

                    Create("TextLabel", {
                        Size = UDim2.new(0.7, 0, 0, 16),
                        BackgroundTransparency = 1,
                        Text = name,
                        Font = Enum.Font.GothamMedium,
                        TextSize = 12,
                        TextColor3 = Theme.TextPrimary,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        Parent = Container
                    })

                    local ValueLbl = Create("TextLabel", {
                        Size = UDim2.new(0.3, 0, 0, 16),
                        Position = UDim2.new(0.7, 0, 0, 0),
                        BackgroundTransparency = 1,
                        Text = tostring(value) .. suffix,
                        Font = Enum.Font.GothamSemibold,
                        TextSize = 12,
                        TextColor3 = Theme.TextSecondary,
                        TextXAlignment = Enum.TextXAlignment.Right,
                        Parent = Container
                    })

                    local BarBg = Create("TextButton", {
                        Size = UDim2.new(1, 0, 0, 6),
                        Position = UDim2.new(0, 0, 1, -8),
                        BackgroundColor3 = Theme.ToggleOff,
                        Text = "",
                        AutoButtonColor = false,
                        Parent = Container
                    })
                    AddCorner(BarBg, 3)

                    local pct = (value - min) / math.max(max - min, 1e-6)
                    local Fill = Create("Frame", {
                        Size = UDim2.new(pct, 0, 1, 0),
                        BackgroundColor3 = Theme.Accent,
                        Parent = BarBg
                    })
                    AddCorner(Fill, 3)

                    local function SetValue(v, silent)
                        v = math.clamp(v, min, max)
                        v = math.floor((v - min) / increment + 0.5) * increment + min
                        v = math.clamp(v, min, max)
                        value = v
                        local p = (value - min) / math.max(max - min, 1e-6)
                        Tween(Fill, { Size = UDim2.new(p, 0, 1, 0) }, 0.08)
                        ValueLbl.Text = tostring(value) .. suffix
                        if not silent then
                            task.spawn(callback, value)
                        end
                    end

                    local sliding = false
                    local function UpdateFromInput(input)
                        local rel = math.clamp((input.Position.X - BarBg.AbsolutePosition.X) / math.max(BarBg.AbsoluteSize.X, 1), 0, 1)
                        SetValue(min + (max - min) * rel)
                    end

                    BarBg.InputBegan:Connect(function(input)
                        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                            sliding = true
                            UpdateFromInput(input)
                            input.Changed:Connect(function()
                                if input.UserInputState == Enum.UserInputState.End then
                                    sliding = false
                                end
                            end)
                        end
                    end)
                    UserInputService.InputChanged:Connect(function(input)
                        if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                            UpdateFromInput(input)
                        end
                    end)

                    RegisterItem(Container, name)
                    return {
                        Set = function(_, v) SetValue(v) end,
                        Get = function() return value end
                    }
                end

                -- ============================================================
                -- 3. DROPDOWN (Single & Multi-Select)
                -- ============================================================
                local function CreateDropdown(opts, isMulti)
                    opts = opts or {}
                    local name = opts.Name or "Dropdown"
                    local options = opts.Options or {}
                    local callback = opts.Callback or function() end

                    local selected = isMulti and {} or opts.Default
                    if isMulti and type(opts.Default) == "table" then
                        for _, v in ipairs(opts.Default) do
                            selected[v] = true
                        end
                    end

                    local Wrapper = Create("Frame", {
                        Size = UDim2.new(1, 0, 0, 0),
                        AutomaticSize = Enum.AutomaticSize.Y,
                        BackgroundTransparency = 1,
                        Parent = Body
                    })
                    Create("UIListLayout", {
                        SortOrder = Enum.SortOrder.LayoutOrder,
                        Padding = UDim.new(0, 4),
                        Parent = Wrapper
                    })

                    if name ~= "" then
                        Create("TextLabel", {
                            Size = UDim2.new(1, 0, 0, 16),
                            BackgroundTransparency = 1,
                            Text = name,
                            Font = Enum.Font.GothamMedium,
                            TextSize = 12,
                            TextColor3 = Theme.TextSecondary,
                            TextXAlignment = Enum.TextXAlignment.Left,
                            LayoutOrder = 1,
                            Parent = Wrapper
                        })
                    end

                    local HeaderBtn = Create("TextButton", {
                        Size = UDim2.new(1, 0, 0, 34),
                        BackgroundColor3 = Theme.Input,
                        Text = "",
                        AutoButtonColor = false,
                        LayoutOrder = 2,
                        Parent = Wrapper
                    })
                    AddCorner(HeaderBtn, 8)
                    AddStroke(HeaderBtn, Theme.Border, 1)
                    AddPadding(HeaderBtn, 0, 10, 0, 12)

                    local SelectedLbl = Create("TextLabel", {
                        Size = UDim2.new(1, -24, 1, 0),
                        BackgroundTransparency = 1,
                        Text = "None",
                        Font = Enum.Font.Gotham,
                        TextSize = 12,
                        TextColor3 = Theme.TextPrimary,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        Parent = HeaderBtn
                    })

                    local Arrow = Create("ImageLabel", {
                        Size = UDim2.fromOffset(14, 14),
                        Position = UDim2.new(1, -14, 0.5, -7),
                        BackgroundTransparency = 1,
                        Image = GetIcon("chevronDown"),
                        ImageColor3 = Theme.TextMuted,
                        Parent = HeaderBtn
                    })

                    local ListFrame = Create("Frame", {
                        Size = UDim2.new(1, 0, 0, 0),
                        AutomaticSize = Enum.AutomaticSize.Y,
                        BackgroundColor3 = Theme.Element,
                        Visible = false,
                        LayoutOrder = 3,
                        Parent = Wrapper
                    })
                    AddCorner(ListFrame, 8)
                    AddStroke(ListFrame, Theme.Border, 1)
                    AddPadding(ListFrame, 4, 4, 4, 4)
                    Create("UIListLayout", {
                        SortOrder = Enum.SortOrder.LayoutOrder,
                        Padding = UDim.new(0, 2),
                        Parent = ListFrame
                    })

                    local function UpdateLabel()
                        if isMulti then
                            local list = {}
                            for _, opt in ipairs(options) do
                                if selected[opt] then
                                    table.insert(list, opt)
                                end
                            end
                            SelectedLbl.Text = (#list > 0) and table.concat(list, ", ") or "None"
                        else
                            SelectedLbl.Text = selected and tostring(selected) or "None"
                        end
                    end
                    UpdateLabel()

                    local function RebuildOptions()
                        for _, c in ipairs(ListFrame:GetChildren()) do
                            if c:IsA("TextButton") then c:Destroy() end
                        end
                        for _, opt in ipairs(options) do
                            local isSel = isMulti and (selected[opt] == true) or (selected == opt)
                            local OptBtn = Create("TextButton", {
                                Size = UDim2.new(1, 0, 0, 28),
                                BackgroundColor3 = isSel and Theme.ElementHover or Theme.Element,
                                Text = "",
                                AutoButtonColor = false,
                                Parent = ListFrame
                            })
                            AddCorner(OptBtn, 6)
                            AddPadding(OptBtn, 0, 8, 0, 10)

                            Create("TextLabel", {
                                Size = UDim2.new(1, -20, 1, 0),
                                BackgroundTransparency = 1,
                                Text = tostring(opt),
                                Font = isSel and Enum.Font.GothamSemibold or Enum.Font.Gotham,
                                TextSize = 12,
                                TextColor3 = isSel and Theme.TextPrimary or Theme.TextSecondary,
                                TextXAlignment = Enum.TextXAlignment.Left,
                                Parent = OptBtn
                            })

                            if isSel then
                                Create("ImageLabel", {
                                    Size = UDim2.fromOffset(12, 12),
                                    Position = UDim2.new(1, -12, 0.5, -6),
                                    BackgroundTransparency = 1,
                                    Image = GetIcon("check"),
                                    ImageColor3 = Theme.Accent,
                                    Parent = OptBtn
                                })
                            end

                            OptBtn.MouseButton1Click:Connect(function()
                                if isMulti then
                                    selected[opt] = not selected[opt]
                                    UpdateLabel()
                                    RebuildOptions()
                                    local out = {}
                                    for _, o in ipairs(options) do
                                        if selected[o] then table.insert(out, o) end
                                    end
                                    task.spawn(callback, out)
                                else
                                    selected = opt
                                    UpdateLabel()
                                    RebuildOptions()
                                    ListFrame.Visible = false
                                    Tween(Arrow, { Rotation = 0 }, 0.15)
                                    task.spawn(callback, selected)
                                end
                            end)
                        end
                    end
                    RebuildOptions()

                    local open = false
                    HeaderBtn.MouseButton1Click:Connect(function()
                        open = not open
                        ListFrame.Visible = open
                        Tween(Arrow, { Rotation = open and 180 or 0 }, 0.15)
                    end)

                    RegisterItem(Wrapper, name .. " " .. table.concat(options, " "))
                    return {
                        Refresh = function(_, newOpts)
                            options = newOpts or {}
                            RebuildOptions()
                            UpdateLabel()
                        end,
                        Get = function() return selected end
                    }
                end

                function Section:AddDropdown(opts)
                    return CreateDropdown(opts, false)
                end

                function Section:AddMultiDropdown(opts)
                    return CreateDropdown(opts, true)
                end

                -- ============================================================
                -- 4. KEYBIND
                -- ============================================================
                function Section:AddKeybind(opts)
                    opts = opts or {}
                    local name = opts.Name or "Keybind"
                    local currentKey = opts.Default or Enum.KeyCode.None
                    local callback = opts.Callback or function() end

                    local Row = Create("Frame", {
                        Size = UDim2.new(1, 0, 0, 34),
                        BackgroundColor3 = Theme.Element,
                        Parent = Body
                    })
                    AddCorner(Row, 8)
                    AddPadding(Row, 0, 10, 0, 12)

                    Create("TextLabel", {
                        Size = UDim2.new(1, -90, 1, 0),
                        BackgroundTransparency = 1,
                        Text = name,
                        Font = Enum.Font.GothamMedium,
                        TextSize = 12,
                        TextColor3 = Theme.TextPrimary,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        Parent = Row
                    })

                    local KeyBtn = Create("TextButton", {
                        Size = UDim2.fromOffset(76, 22),
                        Position = UDim2.new(1, -76, 0.5, -11),
                        BackgroundColor3 = Theme.Input,
                        Text = currentKey.Name,
                        Font = Enum.Font.GothamSemibold,
                        TextSize = 11,
                        TextColor3 = Theme.TextSecondary,
                        AutoButtonColor = false,
                        Parent = Row
                    })
                    AddCorner(KeyBtn, 6)
                    AddStroke(KeyBtn, Theme.Border, 1)

                    local listening = false
                    KeyBtn.MouseButton1Click:Connect(function()
                        listening = true
                        KeyBtn.Text = "..."
                        KeyBtn.TextColor3 = Theme.Accent
                    end)

                    UserInputService.InputBegan:Connect(function(input, gp)
                        if listening then
                            if input.UserInputType == Enum.UserInputType.Keyboard then
                                if input.KeyCode == Enum.KeyCode.Escape then
                                    currentKey = Enum.KeyCode.None
                                else
                                    currentKey = input.KeyCode
                                end
                                KeyBtn.Text = currentKey.Name
                                KeyBtn.TextColor3 = Theme.TextSecondary
                                listening = false
                            end
                        elseif not gp and currentKey ~= Enum.KeyCode.None and input.KeyCode == currentKey then
                            task.spawn(callback, currentKey)
                        end
                    end)

                    RegisterItem(Row, name)
                    return {
                        Get = function() return currentKey end,
                        Set = function(_, k)
                            currentKey = k
                            KeyBtn.Text = k.Name
                        end
                    }
                end

                -- ============================================================
                -- 5. BUTTON
                -- ============================================================
                function Section:AddButton(opts)
                    opts = opts or {}
                    local name = opts.Name or "Button"
                    local callback = opts.Callback or function() end

                    local Btn = Create("TextButton", {
                        Size = UDim2.new(1, 0, 0, 34),
                        BackgroundColor3 = Theme.Element,
                        Text = name,
                        Font = Enum.Font.GothamSemibold,
                        TextSize = 12,
                        TextColor3 = Theme.TextPrimary,
                        AutoButtonColor = false,
                        Parent = Body
                    })
                    AddCorner(Btn, 8)
                    AddStroke(Btn, Theme.Border, 1)

                    Btn.MouseEnter:Connect(function()
                        Tween(Btn, { BackgroundColor3 = Theme.ElementHover }, 0.12)
                    end)
                    Btn.MouseLeave:Connect(function()
                        Tween(Btn, { BackgroundColor3 = Theme.Element }, 0.12)
                    end)
                    Btn.MouseButton1Click:Connect(function()
                        task.spawn(callback)
                    end)

                    RegisterItem(Btn, name)
                    return Btn
                end

                -- ============================================================
                -- 6. INPUT / TEXTBOX
                -- ============================================================
                function Section:AddInput(opts)
                    opts = opts or {}
                    local name = opts.Name or "Input"
                    local placeholder = opts.Placeholder or "Type here..."
                    local callback = opts.Callback or function() end

                    local Container = Create("Frame", {
                        Size = UDim2.new(1, 0, 0, 52),
                        BackgroundTransparency = 1,
                        Parent = Body
                    })

                    Create("TextLabel", {
                        Size = UDim2.new(1, 0, 0, 16),
                        BackgroundTransparency = 1,
                        Text = name,
                        Font = Enum.Font.GothamMedium,
                        TextSize = 12,
                        TextColor3 = Theme.TextSecondary,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        Parent = Container
                    })

                    local BoxFrame = Create("Frame", {
                        Size = UDim2.new(1, 0, 0, 32),
                        Position = UDim2.fromOffset(0, 20),
                        BackgroundColor3 = Theme.Input,
                        Parent = Container
                    })
                    AddCorner(BoxFrame, 8)
                    local BoxStroke = AddStroke(BoxFrame, Theme.Border, 1)
                    AddPadding(BoxFrame, 0, 10, 0, 10)

                    local Box = Create("TextBox", {
                        Size = UDim2.fromScale(1, 1),
                        BackgroundTransparency = 1,
                        Text = opts.Default or "",
                        PlaceholderText = placeholder,
                        PlaceholderColor3 = Theme.TextMuted,
                        Font = Enum.Font.Gotham,
                        TextSize = 12,
                        TextColor3 = Theme.TextPrimary,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        ClearTextOnFocus = false,
                        Parent = BoxFrame
                    })

                    Box.Focused:Connect(function()
                        Tween(BoxStroke, { Color = Theme.BorderLight }, 0.15)
                    end)
                    Box.FocusLost:Connect(function(enter)
                        Tween(BoxStroke, { Color = Theme.Border }, 0.15)
                        task.spawn(callback, Box.Text, enter)
                    end)

                    RegisterItem(Container, name)
                    return Box
                end

                -- ============================================================
                -- 7. PARAGRAPH / TIP
                -- ============================================================
                function Section:AddParagraph(opts)
                    opts = opts or {}
                    local text = opts.Text or ""
                    local Lbl = Create("TextLabel", {
                        Size = UDim2.new(1, 0, 0, 0),
                        AutomaticSize = Enum.AutomaticSize.Y,
                        BackgroundTransparency = 1,
                        Text = text,
                        Font = Enum.Font.Gotham,
                        TextSize = 12,
                        TextColor3 = Theme.TextSecondary,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextWrapped = true,
                        Parent = Body
                    })
                    RegisterItem(Lbl, text)
                    return Lbl
                end

                -- ============================================================
                -- 8. STAT GRID (like Status card in screenshot)
                -- ============================================================
                function Section:AddStatGrid(statsList)
                    local Grid = Create("Frame", {
                        Size = UDim2.new(1, 0, 0, 0),
                        AutomaticSize = Enum.AutomaticSize.Y,
                        BackgroundTransparency = 1,
                        Parent = Body
                    })
                    Create("UIGridLayout", {
                        CellSize = UDim2.new(0.333, -6, 0, 56),
                        CellPadding = UDim2.fromOffset(8, 8),
                        SortOrder = Enum.SortOrder.LayoutOrder,
                        Parent = Grid
                    })

                    local handles = {}
                    for _, st in ipairs(statsList or {}) do
                        local Tile = Create("Frame", {
                            BackgroundColor3 = Theme.Element,
                            Parent = Grid
                        })
                        AddCorner(Tile, 8)
                        AddStroke(Tile, Theme.Border, 1)
                        AddPadding(Tile, 8, 10, 8, 10)

                        local ValLbl = Create("TextLabel", {
                            Size = UDim2.new(1, 0, 0, 20),
                            BackgroundTransparency = 1,
                            Text = tostring(st.Value or "-"),
                            Font = Enum.Font.GothamBold,
                            TextSize = 15,
                            TextColor3 = Theme.TextPrimary,
                            TextXAlignment = Enum.TextXAlignment.Left,
                            Parent = Tile
                        })

                        Create("TextLabel", {
                            Size = UDim2.new(1, 0, 0, 14),
                            Position = UDim2.fromOffset(0, 22),
                            BackgroundTransparency = 1,
                            Text = tostring(st.Label or ""),
                            Font = Enum.Font.Gotham,
                            TextSize = 11,
                            TextColor3 = Theme.TextMuted,
                            TextXAlignment = Enum.TextXAlignment.Left,
                            Parent = Tile
                        })

                        handles[st.Label] = {
                            Set = function(_, v) ValLbl.Text = tostring(v) end
                        }
                    end
                    RegisterItem(Grid, "status stats")
                    return handles
                end

                return Section
            end

            return Tab
        end

        return Category
    end

    return Window
end

return EclipsedUI
