local UserInputService = game:GetService("UserInputService")

return function(ctx, Body, RegisterItem, opts)
    local Theme, Utils = ctx.Theme, ctx.Utils
    opts = opts or {}
    local name = opts.Name or "Keybind"
    local currentKey = opts.Default or Enum.KeyCode.None
    local callback = opts.Callback or function() end

    local Row = Utils.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = Theme.Element,
        Parent = Body
    })
    Utils.AddCorner(Row, 8)
    Utils.AddPadding(Row, 0, 10, 0, 12)

    Utils.Create("TextLabel", {
        Size = UDim2.new(1, -90, 1, 0),
        BackgroundTransparency = 1,
        Text = name,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = Theme.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Row
    })

    local KeyBtn = Utils.Create("TextButton", {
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
    Utils.AddCorner(KeyBtn, 6)
    Utils.AddStroke(KeyBtn, Theme.Border, 1)

    local listening = false
    KeyBtn.MouseButton1Click:Connect(function()
        listening = true
        KeyBtn.Text = "..."
        KeyBtn.TextColor3 = Theme.Accent
    end)

    UserInputService.InputBegan:Connect(function(input, gp)
        if listening then
            if input.UserInputType == Enum.UserInputType.Keyboard then
                currentKey = (input.KeyCode == Enum.KeyCode.Escape) and Enum.KeyCode.None or input.KeyCode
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
