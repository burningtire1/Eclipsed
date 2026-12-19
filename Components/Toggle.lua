return function(ctx, Body, RegisterItem, opts)
    local Theme, Utils = ctx.Theme, ctx.Utils
    opts = opts or {}
    local name = opts.Name or "Toggle"
    local state = opts.Default == true
    local callback = opts.Callback or function() end

    local Row = Utils.Create("TextButton", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = Theme.Element,
        Text = "",
        AutoButtonColor = false,
        Parent = Body
    })
    Utils.AddCorner(Row, 8)
    Utils.AddPadding(Row, 0, 10, 0, 12)

    Utils.Create("TextLabel", {
        Size = UDim2.new(1, -48, 1, 0),
        BackgroundTransparency = 1,
        Text = name,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = Theme.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Row
    })

    local Track = Utils.Create("Frame", {
        Size = UDim2.fromOffset(36, 20),
        Position = UDim2.new(1, -36, 0.5, -10),
        BackgroundColor3 = state and Theme.ToggleOn or Theme.ToggleOff,
        Parent = Row
    })
    Utils.AddCorner(Track, 10)

    local Knob = Utils.Create("Frame", {
        Size = UDim2.fromOffset(14, 14),
        Position = state and UDim2.fromOffset(19, 3) or UDim2.fromOffset(3, 3),
        BackgroundColor3 = state and Theme.KnobOn or Theme.KnobOff,
        Parent = Track
    })
    Utils.AddCorner(Knob, 7)

    local function SetState(val, silent)
        state = val
        Utils.Tween(Track, { BackgroundColor3 = state and Theme.ToggleOn or Theme.ToggleOff }, 0.16)
        Utils.Tween(Knob, {
            Position = state and UDim2.fromOffset(19, 3) or UDim2.fromOffset(3, 3),
            BackgroundColor3 = state and Theme.KnobOn or Theme.KnobOff
        }, 0.16)
        if not silent then
            task.spawn(callback, state)
        end
    end

    Row.MouseButton1Click:Connect(function() SetState(not state) end)
    Row.MouseEnter:Connect(function() Utils.Tween(Row, { BackgroundColor3 = Theme.ElementHover }, 0.12) end)
    Row.MouseLeave:Connect(function() Utils.Tween(Row, { BackgroundColor3 = Theme.Element }, 0.12) end)

    RegisterItem(Row, name)
    return {
        Set = function(_, v) SetState(v) end,
        Get = function() return state end
    }
end
