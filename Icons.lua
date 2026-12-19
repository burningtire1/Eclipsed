-- Icon registry: merges packs from Icons/ and supports rbxassetid:// or http URLs
local Icons = {}

function Icons.Register(pack)
    if type(pack) ~= "table" then return end
    for name, asset in pairs(pack) do
        Icons[name] = asset
    end
end

function Icons.Get(name)
    if not name then return nil end
    if string.sub(name, 1, 13) == "rbxassetid://" or string.sub(name, 1, 4) == "http" then
        return name
    end
    return Icons[name] or Icons.layers or "rbxassetid://10723424505"
end

return Icons
