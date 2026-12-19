return function(ctx, Body, RegisterItem, opts)
    local Theme, Utils = ctx.Theme, ctx.Utils
    opts = opts or {}
    local columns = opts.Columns or { "Name", "Value" }
    local rows = opts.Rows or {}

    local Wrapper = Utils.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Parent = Body
    })
    Utils.Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4), Parent = Wrapper })

    local Header = Utils.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 22),
        BackgroundTransparency = 1,
        LayoutOrder = 1,
        Parent = Wrapper
    })
    local colCount = math.max(#columns, 1)
    for i, colName in ipairs(columns) do
        Utils.Create("TextLabel", {
            Size = UDim2.new(1 / colCount, 0, 1, 0),
            Position = UDim2.new((i - 1) / colCount, 0, 0, 0),
            BackgroundTransparency = 1,
            Text = tostring(colName),
            Font = Enum.Font.GothamMedium,
            TextSize = 11,
            TextColor3 = Theme.TextMuted,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Header
        })
    end

    local RowsContainer = Utils.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = 2,
        Parent = Wrapper
    })
    Utils.Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3), Parent = RowsContainer })

    local function RenderRows(newRows)
        for _, c in ipairs(RowsContainer:GetChildren()) do
            if c:IsA("Frame") then c:Destroy() end
        end
        for _, row in ipairs(newRows or {}) do
            local RowFrame = Utils.Create("Frame", {
                Size = UDim2.new(1, 0, 0, 28),
                BackgroundColor3 = Theme.Element,
                Parent = RowsContainer
            })
            Utils.AddCorner(RowFrame, 6)
            Utils.AddPadding(RowFrame, 0, 8, 0, 8)

            for i = 1, colCount do
                local cell = row[i]
                local text = type(cell) == "table" and tostring(cell.Text or "") or tostring(cell or "-")
                local color = (type(cell) == "table" and cell.Color) or (i == 1 and Theme.TextPrimary or Theme.TextSecondary)
                Utils.Create("TextLabel", {
                    Size = UDim2.new(1 / colCount, -4, 1, 0),
                    Position = UDim2.new((i - 1) / colCount, 0, 0, 0),
                    BackgroundTransparency = 1,
                    Text = text,
                    Font = Enum.Font.GothamMedium,
                    TextSize = 11,
                    TextColor3 = color,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Parent = RowFrame
                })
            end
        end
    end

    RenderRows(rows)
    RegisterItem(Wrapper, table.concat(columns, " "))
    return {
        SetRows = function(_, newRows) RenderRows(newRows) end
    }
end
