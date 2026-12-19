return function(ctx, Body, RegisterItem, opts)
    local Theme, Utils = ctx.Theme, ctx.Utils
    opts = opts or {}
    local title = opts.Title or "PROFILE"
    local image = opts.Image or ""

    local Banner = Utils.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 96),
        BackgroundColor3 = Theme.Element,
        ClipsDescendants = true,
        Parent = Body
    })
    Utils.AddCorner(Banner, 8)
    Utils.AddStroke(Banner, Theme.Border, 1)

    if image ~= "" then
        Utils.Create("ImageLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Image = image,
            ScaleType = Enum.ScaleType.Crop,
            Parent = Banner
        })
    end

    local Overlay = Utils.Create("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.35,
        Parent = Banner
    })
    Utils.Create("UIGradient", {
        Rotation = 90,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.7),
            NumberSequenceKeypoint.new(1, 0.1)
        }),
        Parent = Overlay
    })

    Utils.Create("TextLabel", {
        Size = UDim2.new(1, -24, 0, 22),
        Position = UDim2.new(0, 12, 1, -30),
        BackgroundTransparency = 1,
        Text = title,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextColor3 = Theme.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Banner
    })

    RegisterItem(Banner, title)
    return Banner
end
