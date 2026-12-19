--[[
	Classes
	Empty class tables shared between modules so they can add methods without circular requires.
]]

local Classes = {}

for _, name in ipairs({ "Window", "Category", "Tab", "Section", "Panel", "Element" }) do
	local class = {}
	class.__index = class
	Classes[name] = class
end

return Classes
