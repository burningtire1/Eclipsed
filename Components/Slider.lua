local UserInputService = game:GetService("UserInputService")

return function(ctx, Body, RegisterItem, opts)
    local Theme, Utils = ctx.Theme, ctx.Utils
    opts = opts or {}
    local name = opts.Name or "Slider"
    local min = opts.Min or 0
    local max = opts.Max or 100
    local increment = opts.Increment or 1
    local suffix = opts.Suffix or ""
    local value = math.clamp(opts.Default or min, min, max)
    local callback = opts.Callback or function() end

    local Container = Utils.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 48),
        BackgroundColor3 = Theme.Element,
        Parent = Body
    })
    Utils.AddCorner(Container, 8)
    Utils.AddPadding(Container, 8, 12, 8, 12)

    Utils.Create("TextLabel", {
        Size = UDim2.new(0.7, 0, 0, 16),
        BackgroundTransparency = 1,
        Text = name,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = Theme.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Container
    })

    local ValueLbl = Utils.Create("TextLabel", {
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

    local BarBg = Utils.Create("TextButton", {
        Size = UDim2.new(1, 0, 0, 6),
        Position = UDim2.new(0, 0, 1, -8),
        BackgroundColor3 = Theme.ToggleOff,
        Text = "",
        AutoButtonColor = false,
        Parent = Container
    })
    Utils.AddCorner(BarBg, 3)

    local pct = (value - min) / math.max(max - min, 1e-6)
    local Fill = Utils.Create("Frame", {
        Size = UDim2.new(pct, 0, 1, 0),
        BackgroundColor3 = Theme.Accent,
        Parent = BarBg
    })
    Utils.AddCorner(Fill, 3)

    local function SetValue(v, silent)
        v = math.clamp(v, min, max)
        v = math.floor((v - min) / increment + 0.5) * increment + min
        v = math.clamp(v, min, max)
        value = v
        local p = (value - min) / math.max(max - min, 1e-6)
        Utils.Tween(Fill, { Size = UDim2.new(p, 0, 1, 0) }, 0.08)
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
