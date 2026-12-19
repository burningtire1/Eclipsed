local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local Utils = {}

function Utils.Tween(obj, props, duration, style, direction)
    local info = TweenInfo.new(
        duration or 0.18,
        style or Enum.EasingStyle.Quart,
        direction or Enum.EasingDirection.Out
    )
    local t = TweenService:Create(obj, info, props)
    t:Play()
    return t
end

function Utils.Create(className, props, children)
    local inst = Instance.new(className)
    for k, v in pairs(props or {}) do
        inst[k] = v
    end
    for _, child in ipairs(children or {}) do
        child.Parent = inst
    end
    return inst
end

function Utils.AddCorner(parent, radius)
    return Utils.Create("UICorner", {
        CornerRadius = UDim.new(0, radius or 8),
        Parent = parent
    })
end

function Utils.AddStroke(parent, color, thickness, transparency, Theme)
    return Utils.Create("UIStroke", {
        Color = color or (Theme and Theme.Border) or Color3.fromRGB(38, 38, 46),
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent
    })
end

function Utils.AddPadding(parent, top, right, bottom, left)
    return Utils.Create("UIPadding", {
        PaddingTop = UDim.new(0, top or 0),
        PaddingRight = UDim.new(0, right or top or 0),
        PaddingBottom = UDim.new(0, bottom or top or 0),
        PaddingLeft = UDim.new(0, left or right or top or 0),
        Parent = parent
    })
end

function Utils.GetGuiParent()
    if gethui then
        return gethui()
    end
    local ok, cg = pcall(function()
        return CoreGui
    end)
    if ok and cg then
        return cg
    end
    return Players.LocalPlayer:WaitForChild("PlayerGui")
end

return Utils
