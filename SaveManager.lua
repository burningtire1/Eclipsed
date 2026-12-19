local HttpService = game:GetService("HttpService")

local SaveManager = {}
SaveManager.__index = SaveManager

function SaveManager.new(folderName, fileName)
    local self = setmetatable({}, SaveManager)
    self.Folder = folderName or "EclipsedUI"
    self.File = self.Folder .. "/" .. (fileName or "config.json")
    self.Data = {}

    if isfolder and not isfolder(self.Folder) and makefolder then
        pcall(makefolder, self.Folder)
    end
    self:Load()
    return self
end

function SaveManager:Load()
    if isfile and readfile and isfile(self.File) then
        local ok, decoded = pcall(function()
            return HttpService:JSONDecode(readfile(self.File))
        end)
        if ok and type(decoded) == "table" then
            self.Data = decoded
        end
    end
    return self.Data
end

function SaveManager:Save()
    if writefile then
        pcall(function()
            writefile(self.File, HttpService:JSONEncode(self.Data))
        end)
    end
end

function SaveManager:Set(key, value)
    if typeof(value) == "Color3" then
        self.Data[key] = { __type = "Color3", r = value.R, g = value.G, b = value.B }
    elseif typeof(value) == "EnumItem" then
        self.Data[key] = { __type = "EnumItem", name = value.Name }
    else
        self.Data[key] = value
    end
    self:Save()
end

function SaveManager:Get(key, default)
    local v = self.Data[key]
    if v == nil then return default end
    if type(v) == "table" and v.__type == "Color3" then
        return Color3.new(v.r, v.g, v.b)
    elseif type(v) == "table" and v.__type == "EnumItem" then
        return Enum.KeyCode[v.name] or default
    end
    return v
end

function SaveManager:ListConfigs()
    local list = {}
    if listfiles and isfolder and isfolder(self.Folder) then
        for _, path in ipairs(listfiles(self.Folder)) do
            local name = string.match(path, "([^/\\]+)%.json$")
            if name then
                table.insert(list, name)
            end
        end
    end
    return list
end

function SaveManager:SwitchConfig(name)
    if not name or name == "" then return end
    self.File = self.Folder .. "/" .. name .. ".json"
    self.Data = {}
    return self:Load()
end

function SaveManager:DeleteConfig(name)
    if not name or name == "" then return end
    local path = self.Folder .. "/" .. name .. ".json"
    if delfile and isfile and isfile(path) then
        pcall(delfile, path)
    end
end

return SaveManager
