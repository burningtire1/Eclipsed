return function(ctx, Body, RegisterItem, opts)
    local Theme, Utils = ctx.Theme, ctx.Utils
    opts = opts or {}
    local name = opts.Name or "Input"
    local placeholder = opts.Placeholder or "Type here..."
    local callback = opts.Callback or function() end

    local Container = Utils.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 52),
        BackgroundTransparency = 1,
        Parent = Body
    })

    Utils.Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 16),
        BackgroundTransparency = 1,
        Text = name,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = Theme.TextSecondary,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Container
    })

    local BoxFrame = Utils.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 32),
        Position = UDim2.fromOffset(0, 20),
        BackgroundColor3 = Theme.Input,
        Parent = Container
    })
    Utils.AddCorner(BoxFrame, 8)
    local BoxStroke = Utils.AddStroke(BoxFrame, Theme.Border, 1)
    Utils.AddPadding(BoxFrame, 0, 10, 0, 10)

    local Box = Utils.Create("TextBox", {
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

    Box.Focused:Connect(function() Utils.Tween(BoxStroke, { Color = Theme.BorderLight }, 0.15) end)
    Box.FocusLost:Connect(function(enter)
        Utils.Tween(BoxStroke, { Color = Theme.Border }, 0.15)
        task.spawn(callback, Box.Text, enter)
    end)

    RegisterItem(Container, name)
    return Box
end
