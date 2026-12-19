return function(ctx, Body, RegisterItem, opts)
    local Theme, Utils = ctx.Theme, ctx.Utils
    opts = opts or {}
    local name = opts.Name or "Button"
    local callback = opts.Callback or function() end

    local Btn = Utils.Create("TextButton", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = Theme.Element,
        Text = name,
        Font = Enum.Font.GothamSemibold,
        TextSize = 12,
        TextColor3 = Theme.TextPrimary,
        AutoButtonColor = false,
        Parent = Body
    })
    Utils.AddCorner(Btn, 8)
    Utils.AddStroke(Btn, Theme.Border, 1)

    Btn.MouseEnter:Connect(function() Utils.Tween(Btn, { BackgroundColor3 = Theme.ElementHover }, 0.12) end)
    Btn.MouseLeave:Connect(function() Utils.Tween(Btn, { BackgroundColor3 = Theme.Element }, 0.12) end)
    Btn.MouseButton1Click:Connect(function() task.spawn(callback) end)

    RegisterItem(Btn, name)
    return Btn
end
