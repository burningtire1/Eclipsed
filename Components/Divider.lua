return function(ctx, Body, RegisterItem, text)
    local Theme, Utils = ctx.Theme, ctx.Utils

    local Holder = Utils.Create("Frame", {
        Size = UDim2.new(1, 0, 0, text and 18 or 10),
        BackgroundTransparency = 1,
        Parent = Body
    })

    if text and text ~= "" then
        Utils.Create("Frame", {
            Size = UDim2.new(1, 0, 0, 1),
            Position = UDim2.new(0, 0, 0.5, 0),
            BackgroundColor3 = Theme.Border,
            BorderSizePixel = 0,
            Parent = Holder
        })
        local Lbl = Utils.Create("TextLabel", {
            Size = UDim2.new(0, 0, 1, 0),
            Position = UDim2.fromScale(0.5, 0),
            AnchorPoint = Vector2.new(0.5, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = Theme.Card,
            Text = "  " .. text .. "  ",
            Font = Enum.Font.GothamMedium,
            TextSize = 11,
            TextColor3 = Theme.TextMuted,
            Parent = Holder
        })
        RegisterItem(Holder, text)
    else
        Utils.Create("Frame", {
            Size = UDim2.new(1, 0, 0, 1),
            Position = UDim2.new(0, 0, 0.5, 0),
            BackgroundColor3 = Theme.Border,
            BorderSizePixel = 0,
            Parent = Holder
        })
    end

    return Holder
end
