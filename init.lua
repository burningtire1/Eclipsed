--[[
    EclipsedUI - Modular Entry Point (init.lua)
    Load from GitHub:
        local EclipsedUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/burningtire1/Eclipsed/main/init.lua"))()
]]

local BaseURL = "https://raw.githubusercontent.com/burningtire1/Eclipsed/main/"

local function LoadModule(path)
    if typeof(script) == "Instance" and script:FindFirstChild(path) then
        return require(script:FindFirstChild(path))
    end
    local ok, src = pcall(function()
        return game:HttpGet(BaseURL .. path)
    end)
    if not ok or not src then
        error("[EclipsedUI] Failed to load module: " .. tostring(path))
    end
    return loadstring(src)()
end

local ThemeManager = LoadModule("Theme.lua")
local Theme = ThemeManager.Get("Obsidian")
local Icons = LoadModule("Icons.lua")
Icons.Register(LoadModule("Icons/Basics.lua"))
Icons.Register(LoadModule("Icons/Combat.lua"))
Icons.Register(LoadModule("Icons/Tools.lua"))
Icons.Register(LoadModule("Icons/UI.lua"))
local Utils = LoadModule("Utils.lua")
local SaveManager = LoadModule("SaveManager.lua")

local Components = {
    Toggle    = LoadModule("Components/Toggle.lua"),
    Slider    = LoadModule("Components/Slider.lua"),
    Dropdown  = LoadModule("Components/Dropdown.lua"),
    Keybind   = LoadModule("Components/Keybind.lua"),
    Button    = LoadModule("Components/Button.lua"),
    Input       = LoadModule("Components/Input.lua"),
    ColorPicker = LoadModule("Components/ColorPicker.lua"),
    Table       = LoadModule("Components/Table.lua"),
    Banner      = LoadModule("Components/Banner.lua"),
    Divider     = LoadModule("Components/Divider.lua"),
    StatGrid    = LoadModule("Components/StatGrid.lua"),
    Paragraph = LoadModule("Components/Paragraph.lua"),
}

local ctx = {
    Theme = Theme,
    Icons = Icons,
    Utils = Utils,
}

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local EclipsedUI = {}
EclipsedUI.__index = EclipsedUI

function EclipsedUI:CreateWindow(config)
    config = config or {}
    if config.Theme then
        Theme = ThemeManager.Get(config.Theme)
        ctx.Theme = Theme
    end
    local title = config.Title or "Eclipsed"
    local version = config.Version or "v1.0.0"
    local size = config.Size or UDim2.fromOffset(820, 540)
    local toggleKey = config.ToggleKey or Enum.KeyCode.RightShift
    local userInfo = config.User or {
        Name = LocalPlayer and LocalPlayer.DisplayName or "User",
        Plan = "Free",
    }

    local ScreenGui = Utils.Create("ScreenGui", {
        Name = "EclipsedUI_" .. title,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
        Parent = Utils.GetGuiParent()
    })

    local Main = Utils.Create("Frame", {
        Name = "Main",
        Size = size,
        Position = UDim2.new(0.5, -size.X.Offset / 2, 0.5, -size.Y.Offset / 2),
        BackgroundColor3 = Theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Parent = ScreenGui
    })
    Utils.AddCorner(Main, 12)
    Utils.AddStroke(Main, Theme.Border, 1)

    -- Sidebar
    local Sidebar = Utils.Create("Frame", {
        Name = "Sidebar",
        Size = UDim2.new(0, 210, 1, 0),
        BackgroundColor3 = Theme.Sidebar,
        BorderSizePixel = 0,
        Parent = Main
    })
    Utils.Create("Frame", {
        Size = UDim2.new(0, 1, 1, 0),
        Position = UDim2.new(1, -1, 0, 0),
        BackgroundColor3 = Theme.Border,
        BorderSizePixel = 0,
        Parent = Sidebar
    })

    -- Brand Header
    local BrandHeader = Utils.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 62),
        BackgroundTransparency = 1,
        Parent = Sidebar
    })
    Utils.AddPadding(BrandHeader, 14, 14, 10, 14)

    local LogoBadge = Utils.Create("Frame", {
        Size = UDim2.fromOffset(34, 34),
        BackgroundColor3 = Theme.Element,
        Parent = BrandHeader
    })
    Utils.AddCorner(LogoBadge, 9)
    Utils.AddStroke(LogoBadge, Theme.BorderLight, 1)
    Utils.Create("ImageLabel", {
        Size = UDim2.fromOffset(18, 18),
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Image = Icons.Get(config.Icon or "zap"),
        ImageColor3 = Theme.TextPrimary,
        Parent = LogoBadge
    })

    local TitleLbl = Utils.Create("TextLabel", {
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
    local VersionLbl = Utils.Create("TextLabel", {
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

    local SidebarScroll = Utils.Create("ScrollingFrame", {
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
    Utils.AddPadding(SidebarScroll, 4, 10, 8, 10)
    Utils.Create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 6),
        Parent = SidebarScroll
    })

    -- Bottom User Card
    local UserCard = Utils.Create("Frame", {
        Size = UDim2.new(1, -20, 0, 48),
        Position = UDim2.new(0, 10, 1, -58),
        BackgroundColor3 = Theme.Card,
        Parent = Sidebar
    })
    Utils.AddCorner(UserCard, 10)
    Utils.AddStroke(UserCard, Theme.Border, 1)

    local UserAvatar = Utils.Create("Frame", {
        Size = UDim2.fromOffset(30, 30),
        Position = UDim2.new(0, 9, 0.5, -15),
        BackgroundColor3 = Color3.fromRGB(88, 101, 242),
        Parent = UserCard
    })
    Utils.AddCorner(UserAvatar, 15)
    Utils.Create("ImageLabel", {
        Size = UDim2.fromOffset(16, 16),
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Image = Icons.Get("user"),
        ImageColor3 = Theme.TextPrimary,
        Parent = UserAvatar
    })

    Utils.Create("TextLabel", {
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
    Utils.Create("TextLabel", {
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

    -- Content Area
    local ContentArea = Utils.Create("Frame", {
        Size = UDim2.new(1, -210, 1, 0),
        Position = UDim2.fromOffset(210, 0),
        BackgroundTransparency = 1,
        Parent = Main
    })

    local TopBar = Utils.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 56),
        BackgroundTransparency = 1,
        Parent = ContentArea
    })
    Utils.AddPadding(TopBar, 12, 18, 8, 18)

    local Breadcrumb = Utils.Create("TextLabel", {
        Size = UDim2.new(0.55, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "Main  ›  Home",
        Font = Enum.Font.GothamBold,
        TextSize = 15,
        TextColor3 = Theme.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = TopBar
    })

    local SearchBoxFrame = Utils.Create("Frame", {
        Size = UDim2.new(0, 190, 0, 32),
        Position = UDim2.new(1, -190, 0.5, -16),
        BackgroundColor3 = Theme.Card,
        Parent = TopBar
    })
    Utils.AddCorner(SearchBoxFrame, 8)
    local SearchStroke = Utils.AddStroke(SearchBoxFrame, Theme.Border, 1)

    Utils.Create("ImageLabel", {
        Size = UDim2.fromOffset(14, 14),
        Position = UDim2.new(0, 10, 0.5, -7),
        BackgroundTransparency = 1,
        Image = Icons.Get("search"),
        ImageColor3 = Theme.TextMuted,
        Parent = SearchBoxFrame
    })

    local SearchInput = Utils.Create("TextBox", {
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
    SearchInput.Focused:Connect(function() Utils.Tween(SearchStroke, { Color = Theme.BorderLight }, 0.15) end)
    SearchInput.FocusLost:Connect(function() Utils.Tween(SearchStroke, { Color = Theme.Border }, 0.15) end)

    local PagesContainer = Utils.Create("Frame", {
        Size = UDim2.new(1, 0, 1, -56),
        Position = UDim2.fromOffset(0, 56),
        BackgroundTransparency = 1,
        Parent = ContentArea
    })

    -- Dragging
    do
        local dragging, dragStart, startPos
        local function onInputBegan(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPos = Main.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then dragging = false end
                end)
            end
        end
        BrandHeader.InputBegan:Connect(onInputBegan)
        TopBar.InputBegan:Connect(function(input)
            if input.Position.X < SearchBoxFrame.AbsolutePosition.X then onInputBegan(input) end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local delta = input.Position - dragStart
                Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            end
        end)
    end

    -- Resize Handle
    local ResizeHandle = Utils.Create("TextButton", {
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
                    if input.UserInputState == Enum.UserInputState.End then resizing = false end
                end)
            end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if resizing and input.UserInputType == Enum.UserInputType.MouseMovement then
                local delta = input.Position - startMouse
                Main.Size = UDim2.fromOffset(math.clamp(startSize.X + delta.X, 640, 1280), math.clamp(startSize.Y + delta.Y, 420, 860))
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

    -- Notifications
    local NotifContainer = Utils.Create("Frame", {
        Size = UDim2.new(0, 300, 1, -24),
        Position = UDim2.new(1, -316, 0, 12),
        BackgroundTransparency = 1,
        Parent = ScreenGui
    })
    Utils.Create("UIListLayout", {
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
        SaveManager = SaveManager.new(config.ConfigFolder or "EclipsedUI", config.ConfigFile or "config.json"),
    }

    -- Floating Watermark
    local Watermark = Utils.Create("Frame", {
        Name = "Watermark",
        Size = UDim2.new(0, 0, 0, 28),
        Position = UDim2.fromOffset(16, 16),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundColor3 = Theme.Card,
        Visible = false,
        Parent = ScreenGui
    })
    Utils.AddCorner(Watermark, 8)
    Utils.AddStroke(Watermark, Theme.BorderLight, 1)
    Utils.AddPadding(Watermark, 0, 12, 0, 12)

    local WatermarkLbl = Utils.Create("TextLabel", {
        Size = UDim2.new(0, 0, 1, 0),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        Text = title .. " | " .. version,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = Theme.TextPrimary,
        Parent = Watermark
    })

    do
        local wDrag, wStart, wPos
        Watermark.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                wDrag = true
                wStart = input.Position
                wPos = Watermark.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then wDrag = false end
                end)
            end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if wDrag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local d = input.Position - wStart
                Watermark.Position = UDim2.new(wPos.X.Scale, wPos.X.Offset + d.X, wPos.Y.Scale, wPos.Y.Offset + d.Y)
            end
        end)
    end

    function Window:SetWatermark(text, visible)
        if text ~= nil then WatermarkLbl.Text = tostring(text) end
        if visible ~= nil then Watermark.Visible = visible else Watermark.Visible = true end
    end

    function Window:SetTitle(newTitle, newVersion)
        if newTitle ~= nil then TitleLbl.Text = tostring(newTitle) end
        if newVersion ~= nil then VersionLbl.Text = tostring(newVersion) end
    end

    function Window:SetToggleKey(newKey)
        if typeof(newKey) == "EnumItem" then toggleKey = newKey end
    end

    function Window:Destroy()
        ScreenGui:Destroy()
    end

    function Window:Dialog(opts)
        opts = opts or {}
        local dTitle = opts.Title or "Confirm Action"
        local dDesc = opts.Description or "Are you sure you want to continue?"
        local onConfirm = opts.OnConfirm or function() end
        local onCancel = opts.OnCancel or function() end

        local Backdrop = Utils.Create("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = 0.45,
            ZIndex = 50,
            Parent = Main
        })
        local Modal = Utils.Create("Frame", {
            Size = UDim2.fromOffset(320, 140),
            Position = UDim2.fromScale(0.5, 0.5),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = Theme.Card,
            ZIndex = 51,
            Parent = Backdrop
        })
        Utils.AddCorner(Modal, 12)
        Utils.AddStroke(Modal, Theme.BorderLight, 1)
        Utils.AddPadding(Modal, 16, 16, 16, 16)

        Utils.Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 20),
            BackgroundTransparency = 1,
            Text = dTitle,
            Font = Enum.Font.GothamBold,
            TextSize = 14,
            TextColor3 = Theme.TextPrimary,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 52,
            Parent = Modal
        })
        Utils.Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 40),
            Position = UDim2.fromOffset(0, 26),
            BackgroundTransparency = 1,
            Text = dDesc,
            Font = Enum.Font.Gotham,
            TextSize = 12,
            TextColor3 = Theme.TextSecondary,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            ZIndex = 52,
            Parent = Modal
        })

        local CancelBtn = Utils.Create("TextButton", {
            Size = UDim2.new(0.5, -6, 0, 32),
            Position = UDim2.new(0, 0, 1, -32),
            BackgroundColor3 = Theme.Element,
            Text = opts.CancelText or "Cancel",
            Font = Enum.Font.GothamSemibold,
            TextSize = 12,
            TextColor3 = Theme.TextSecondary,
            AutoButtonColor = false,
            ZIndex = 52,
            Parent = Modal
        })
        Utils.AddCorner(CancelBtn, 8)

        local ConfirmBtn = Utils.Create("TextButton", {
            Size = UDim2.new(0.5, -6, 0, 32),
            Position = UDim2.new(0.5, 6, 1, -32),
            BackgroundColor3 = opts.Danger and Theme.Danger or Theme.Accent,
            Text = opts.ConfirmText or "Confirm",
            Font = Enum.Font.GothamBold,
            TextSize = 12,
            TextColor3 = opts.Danger and Color3.new(1, 1, 1) or Theme.Background,
            AutoButtonColor = false,
            ZIndex = 52,
            Parent = Modal
        })
        Utils.AddCorner(ConfirmBtn, 8)

        CancelBtn.MouseButton1Click:Connect(function()
            Backdrop:Destroy()
            task.spawn(onCancel)
        end)
        ConfirmBtn.MouseButton1Click:Connect(function()
            Backdrop:Destroy()
            task.spawn(onConfirm)
        end)
    end

    function Window:Notify(opts)
        opts = opts or {}
        local nTitle = opts.Title or "Notification"
        local nDesc = opts.Description or ""
        local duration = opts.Duration or 3.5

        local Card = Utils.Create("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = Theme.Card,
            ClipsDescendants = true,
            Parent = NotifContainer
        })
        Utils.AddCorner(Card, 10)
        Utils.AddStroke(Card, Theme.BorderLight, 1)
        Utils.AddPadding(Card, 12, 12, 12, 12)

        Utils.Create("ImageLabel", {
            Size = UDim2.fromOffset(18, 18),
            Position = UDim2.fromOffset(0, 1),
            BackgroundTransparency = 1,
            Image = Icons.Get(opts.Icon or "bell"),
            ImageColor3 = Theme.TextPrimary,
            Parent = Card
        })
        Utils.Create("TextLabel", {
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
            Utils.Create("TextLabel", {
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
        Utils.Tween(Card, { BackgroundTransparency = 0 }, 0.2)
        task.delay(duration, function()
            if Card and Card.Parent then
                Utils.Tween(Card, { BackgroundTransparency = 1 }, 0.2)
                task.wait(0.22)
                if Card then Card:Destroy() end
            end
        end)
    end

    local function ApplySearch(query)
        query = string.lower(query or "")
        if not Window.ActiveTab then return end
        for _, sec in ipairs(Window.ActiveTab.Sections) do
            if query == "" then
                sec.Frame.Visible = true
                for _, item in ipairs(sec.Items) do item.Frame.Visible = true end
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

    function Window:CreateCategory(catName)
        local CatWrapper = Utils.Create("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = SidebarScroll
        })
        Utils.Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2), Parent = CatWrapper })

        local HeaderBtn = Utils.Create("TextButton", {
            Size = UDim2.new(1, 0, 0, 26),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            Parent = CatWrapper
        })
        Utils.AddPadding(HeaderBtn, 0, 6, 0, 6)
        Utils.Create("TextLabel", {
            Size = UDim2.new(1, -18, 1, 0),
            BackgroundTransparency = 1,
            Text = catName,
            Font = Enum.Font.GothamMedium,
            TextSize = 11,
            TextColor3 = Theme.TextMuted,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = HeaderBtn
        })
        local Chevron = Utils.Create("ImageLabel", {
            Size = UDim2.fromOffset(12, 12),
            Position = UDim2.new(1, -12, 0.5, -6),
            BackgroundTransparency = 1,
            Image = Icons.Get("chevronDown"),
            ImageColor3 = Theme.TextMuted,
            Parent = HeaderBtn
        })

        local ItemsHolder = Utils.Create("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = CatWrapper
        })
        Utils.Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2), Parent = ItemsHolder })

        local collapsed = false
        HeaderBtn.MouseButton1Click:Connect(function()
            collapsed = not collapsed
            ItemsHolder.Visible = not collapsed
            Utils.Tween(Chevron, { Rotation = collapsed and -90 or 0 }, 0.16)
        end)

        local Category = {}

        function Category:CreateTab(tabConfig)
            tabConfig = tabConfig or {}
            local tabName = tabConfig.Name or "Tab"
            local tabIcon = Icons.Get(tabConfig.Icon or "layers")
            local badgeText = tabConfig.Badge

            local TabBtn = Utils.Create("TextButton", {
                Size = UDim2.new(1, 0, 0, 34),
                BackgroundColor3 = Theme.Element,
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                Parent = ItemsHolder
            })
            Utils.AddCorner(TabBtn, 8)

            local ActivePill = Utils.Create("Frame", {
                Size = UDim2.new(0, 3, 0, 18),
                Position = UDim2.new(0, 0, 0.5, -9),
                BackgroundColor3 = Theme.Accent,
                Visible = false,
                Parent = TabBtn
            })
            Utils.AddCorner(ActivePill, 2)

            local IconImg = Utils.Create("ImageLabel", {
                Size = UDim2.fromOffset(16, 16),
                Position = UDim2.new(0, 12, 0.5, -8),
                BackgroundTransparency = 1,
                Image = tabIcon,
                ImageColor3 = Theme.TextSecondary,
                Parent = TabBtn
            })

            local TitleLbl = Utils.Create("TextLabel", {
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
                local Badge = Utils.Create("TextLabel", {
                    Size = UDim2.fromOffset(18, 18),
                    Position = UDim2.new(1, -26, 0.5, -9),
                    BackgroundColor3 = Theme.Accent,
                    Text = tostring(badgeText),
                    Font = Enum.Font.GothamBold,
                    TextSize = 11,
                    TextColor3 = Theme.Background,
                    Parent = TabBtn
                })
                Utils.AddCorner(Badge, 5)
            end

            local Page = Utils.Create("ScrollingFrame", {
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
            Utils.AddPadding(Page, 6, 18, 18, 18)

            local ColumnsHolder = Utils.Create("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Parent = Page
            })
            local LeftCol = Utils.Create("Frame", {
                Size = UDim2.new(0.5, -6, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Parent = ColumnsHolder
            })
            Utils.Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 12), Parent = LeftCol })

            local RightCol = Utils.Create("Frame", {
                Size = UDim2.new(0.5, -6, 0, 0),
                Position = UDim2.new(0.5, 6, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Parent = ColumnsHolder
            })
            Utils.Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 12), Parent = RightCol })

            local Tab = {
                Name = tabName,
                Button = TabBtn,
                ActivePill = ActivePill,
                IconImg = IconImg,
                TitleLbl = TitleLbl,
                Page = Page,
                Sections = {},
            }

            local function SelectTab()
                if Window.ActiveTab then
                    local prev = Window.ActiveTab
                    prev.Page.Visible = false
                    prev.ActivePill.Visible = false
                    Utils.Tween(prev.Button, { BackgroundTransparency = 1 }, 0.15)
                    Utils.Tween(prev.IconImg, { ImageColor3 = Theme.TextSecondary }, 0.15)
                    Utils.Tween(prev.TitleLbl, { TextColor3 = Theme.TextSecondary }, 0.15)
                end
                Window.ActiveTab = Tab
                Tab.Page.Visible = true
                Tab.ActivePill.Visible = true
                Utils.Tween(Tab.Button, { BackgroundTransparency = 0.25 }, 0.15)
                Utils.Tween(Tab.IconImg, { ImageColor3 = Theme.TextPrimary }, 0.15)
                Utils.Tween(Tab.TitleLbl, { TextColor3 = Theme.TextPrimary }, 0.15)
                Breadcrumb.Text = catName .. "  ›  " .. tabName
                ApplySearch(SearchInput.Text)
            end

            TabBtn.MouseButton1Click:Connect(SelectTab)
            TabBtn.MouseEnter:Connect(function()
                if Window.ActiveTab ~= Tab then Utils.Tween(TabBtn, { BackgroundTransparency = 0.6 }, 0.12) end
            end)
            TabBtn.MouseLeave:Connect(function()
                if Window.ActiveTab ~= Tab then Utils.Tween(TabBtn, { BackgroundTransparency = 1 }, 0.12) end
            end)

            table.insert(Window.Tabs, Tab)
            if #Window.Tabs == 1 then SelectTab() end

            function Tab:CreateSection(secConfig)
                secConfig = secConfig or {}
                local secTitle = secConfig.Name or "Section"
                local secIcon = Icons.Get(secConfig.Icon or "layers")
                local side = (secConfig.Side == "Right") and RightCol or LeftCol

                local Card = Utils.Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundColor3 = Theme.Card,
                    ClipsDescendants = true,
                    Parent = side
                })
                Utils.AddCorner(Card, 12)
                Utils.AddStroke(Card, Theme.Border, 1)
                Utils.Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = Card })

                local SecHeader = Utils.Create("TextButton", {
                    Size = UDim2.new(1, 0, 0, 42),
                    BackgroundTransparency = 1,
                    Text = "",
                    AutoButtonColor = false,
                    LayoutOrder = 1,
                    Parent = Card
                })
                Utils.AddPadding(SecHeader, 0, 14, 0, 14)

                local IconBox = Utils.Create("Frame", {
                    Size = UDim2.fromOffset(24, 24),
                    Position = UDim2.new(0, 0, 0.5, -12),
                    BackgroundColor3 = Theme.Element,
                    Parent = SecHeader
                })
                Utils.AddCorner(IconBox, 6)
                Utils.Create("ImageLabel", {
                    Size = UDim2.fromOffset(14, 14),
                    Position = UDim2.fromScale(0.5, 0.5),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    BackgroundTransparency = 1,
                    Image = secIcon,
                    ImageColor3 = Theme.TextSecondary,
                    Parent = IconBox
                })

                Utils.Create("TextLabel", {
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

                local SecChevron = Utils.Create("ImageLabel", {
                    Size = UDim2.fromOffset(14, 14),
                    Position = UDim2.new(1, -14, 0.5, -7),
                    BackgroundTransparency = 1,
                    Image = Icons.Get("chevronDown"),
                    ImageColor3 = Theme.TextMuted,
                    Parent = SecHeader
                })

                local Body = Utils.Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    LayoutOrder = 2,
                    Parent = Card
                })
                Utils.AddPadding(Body, 2, 14, 14, 14)
                Utils.Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8), Parent = Body })

                local secCollapsed = false
                SecHeader.MouseButton1Click:Connect(function()
                    secCollapsed = not secCollapsed
                    Body.Visible = not secCollapsed
                    Utils.Tween(SecChevron, { Rotation = secCollapsed and -90 or 0 }, 0.16)
                end)

                local Section = { Title = secTitle, Frame = Card, Body = Body, Items = {} }
                table.insert(Tab.Sections, Section)

                local function RegisterItem(frame, searchText)
                    table.insert(Section.Items, { Frame = frame, SearchText = searchText })
                end

                function Section:AddToggle(opts)        return Components.Toggle(ctx, Body, RegisterItem, opts) end
                function Section:AddSlider(opts)        return Components.Slider(ctx, Body, RegisterItem, opts) end
                function Section:AddDropdown(opts)      return Components.Dropdown(ctx, Body, RegisterItem, opts, false) end
                function Section:AddMultiDropdown(opts) return Components.Dropdown(ctx, Body, RegisterItem, opts, true) end
                function Section:AddKeybind(opts)       return Components.Keybind(ctx, Body, RegisterItem, opts) end
                function Section:AddButton(opts)        return Components.Button(ctx, Body, RegisterItem, opts) end
                function Section:AddInput(opts)         return Components.Input(ctx, Body, RegisterItem, opts) end
                function Section:AddColorPicker(opts)   return Components.ColorPicker(ctx, Body, RegisterItem, opts) end
                function Section:AddTable(opts)         return Components.Table(ctx, Body, RegisterItem, opts) end
                function Section:AddBanner(opts)        return Components.Banner(ctx, Body, RegisterItem, opts) end
                function Section:AddDivider(text)       return Components.Divider(ctx, Body, RegisterItem, text) end
                function Section:AddStatGrid(stats)     return Components.StatGrid(ctx, Body, RegisterItem, stats) end
                function Section:AddParagraph(opts)     return Components.Paragraph(ctx, Body, RegisterItem, opts) end

                return Section
            end

            return Tab
        end

        return Category
    end

    return Window
end

return EclipsedUI
