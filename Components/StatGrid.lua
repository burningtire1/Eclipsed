return function(ctx, Body, RegisterItem, statsList)
    local Theme, Utils = ctx.Theme, ctx.Utils

    local Grid = Utils.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Parent = Body
    })
    Utils.Create("UIGridLayout", {
        CellSize = UDim2.new(0.333, -6, 0, 56),
        CellPadding = UDim2.fromOffset(8, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = Grid
    })

    local handles = {}
    for _, st in ipairs(statsList or {}) do
        local Tile = Utils.Create("Frame", {
            BackgroundColor3 = Theme.Element,
            Parent = Grid
        })
        Utils.AddCorner(Tile, 8)
        Utils.AddStroke(Tile, Theme.Border, 1)
        Utils.AddPadding(Tile, 8, 10, 8, 10)

        local ValLbl = Utils.Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 20),
            BackgroundTransparency = 1,
            Text = tostring(st.Value or "-"),
            Font = Enum.Font.GothamBold,
            TextSize = 15,
            TextColor3 = Theme.TextPrimary,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Tile
        })

        Utils.Create("TextLabel", {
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
