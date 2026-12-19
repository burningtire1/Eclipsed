return function(ctx, Body, RegisterItem, opts, isMulti)
    local Theme, Icons, Utils = ctx.Theme, ctx.Icons, ctx.Utils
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

    local Wrapper = Utils.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Parent = Body
    })
    Utils.Create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 4),
        Parent = Wrapper
    })

    if name ~= "" then
        Utils.Create("TextLabel", {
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

    local HeaderBtn = Utils.Create("TextButton", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = Theme.Input,
        Text = "",
        AutoButtonColor = false,
        LayoutOrder = 2,
        Parent = Wrapper
    })
    Utils.AddCorner(HeaderBtn, 8)
    Utils.AddStroke(HeaderBtn, Theme.Border, 1)
    Utils.AddPadding(HeaderBtn, 0, 10, 0, 12)

    local SelectedLbl = Utils.Create("TextLabel", {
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

    local Arrow = Utils.Create("ImageLabel", {
        Size = UDim2.fromOffset(14, 14),
        Position = UDim2.new(1, -14, 0.5, -7),
        BackgroundTransparency = 1,
        Image = Icons.Get("chevronDown"),
        ImageColor3 = Theme.TextMuted,
        Parent = HeaderBtn
    })

    local ListFrame = Utils.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = Theme.Element,
        Visible = false,
        LayoutOrder = 3,
        Parent = Wrapper
    })
    Utils.AddCorner(ListFrame, 8)
    Utils.AddStroke(ListFrame, Theme.Border, 1)
    Utils.AddPadding(ListFrame, 4, 4, 4, 4)
    Utils.Create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 2),
        Parent = ListFrame
    })

    local function UpdateLabel()
        if isMulti then
            local list = {}
            for _, opt in ipairs(options) do
                if selected[opt] then table.insert(list, opt) end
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
            local OptBtn = Utils.Create("TextButton", {
                Size = UDim2.new(1, 0, 0, 28),
                BackgroundColor3 = isSel and Theme.ElementHover or Theme.Element,
                Text = "",
                AutoButtonColor = false,
                Parent = ListFrame
            })
            Utils.AddCorner(OptBtn, 6)
            Utils.AddPadding(OptBtn, 0, 8, 0, 10)

            Utils.Create("TextLabel", {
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
                Utils.Create("ImageLabel", {
                    Size = UDim2.fromOffset(12, 12),
                    Position = UDim2.new(1, -12, 0.5, -6),
                    BackgroundTransparency = 1,
                    Image = Icons.Get("check"),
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
                    Utils.Tween(Arrow, { Rotation = 0 }, 0.15)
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
        Utils.Tween(Arrow, { Rotation = open and 180 or 0 }, 0.15)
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
