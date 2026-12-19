return function(ctx, Body, RegisterItem, opts)
    local Theme, Utils = ctx.Theme, ctx.Utils
    opts = opts or {}
    local name = opts.Name or "Color"
    local current = opts.Default or Color3.fromRGB(255, 255, 255)
    local callback = opts.Callback or function() end

    local Presets = {
        Color3.fromRGB(255, 255, 255),
        Color3.fromRGB(244, 63, 94),
        Color3.fromRGB(249, 115, 22),
        Color3.fromRGB(250, 204, 21),
        Color3.fromRGB(74, 222, 128),
        Color3.fromRGB(56, 189, 248),
        Color3.fromRGB(96, 165, 250),
        Color3.fromRGB(167, 139, 250),
        Color3.fromRGB(236, 72, 153),
    }

    local Wrapper = Utils.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Parent = Body
    })
    Utils.Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4), Parent = Wrapper })

    local Row = Utils.Create("TextButton", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = Theme.Element,
        Text = "",
        AutoButtonColor = false,
        LayoutOrder = 1,
        Parent = Wrapper
    })
    Utils.AddCorner(Row, 8)
    Utils.AddPadding(Row, 0, 10, 0, 12)

    Utils.Create("TextLabel", {
        Size = UDim2.new(1, -44, 1, 0),
        BackgroundTransparency = 1,
        Text = name,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = Theme.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Row
    })

    local Swatch = Utils.Create("Frame", {
        Size = UDim2.fromOffset(26, 18),
        Position = UDim2.new(1, -26, 0.5, -9),
        BackgroundColor3 = current,
        Parent = Row
    })
    Utils.AddCorner(Swatch, 5)
    Utils.AddStroke(Swatch, Theme.BorderLight, 1)

    local PaletteFrame = Utils.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = Theme.Input,
        Visible = false,
        LayoutOrder = 2,
        Parent = Wrapper
    })
    Utils.AddCorner(PaletteFrame, 8)
    Utils.AddStroke(PaletteFrame, Theme.Border, 1)
    Utils.AddPadding(PaletteFrame, 6, 8, 6, 8)
    Utils.Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.SpaceBetween,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Parent = PaletteFrame
    })

    for _, col in ipairs(Presets) do
        local Dot = Utils.Create("TextButton", {
            Size = UDim2.fromOffset(20, 20),
            BackgroundColor3 = col,
            Text = "",
            AutoButtonColor = false,
            Parent = PaletteFrame
        })
        Utils.AddCorner(Dot, 10)
        Dot.MouseButton1Click:Connect(function()
            current = col
            Swatch.BackgroundColor3 = col
            task.spawn(callback, col)
        end)
    end

    Row.MouseButton1Click:Connect(function()
        PaletteFrame.Visible = not PaletteFrame.Visible
    end)

    RegisterItem(Wrapper, name)
    return {
        Get = function() return current end,
        Set = function(_, col)
            current = col
            Swatch.BackgroundColor3 = col
            task.spawn(callback, col)
        end
    }
end
