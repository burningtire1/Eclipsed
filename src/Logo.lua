--[[
	Logo
	The Eclipsed logo drawn with rotated, rounded Frames instead of an image, so it needs
	no upload, no download and no getcustomasset. It works on every executor (PC and mobile),
	stays sharp at any size and follows the theme colour.

	Logo.Create(size, themeKey, props) -> Frame
]]

local Util = require("Util")

local Create = Util.Create

local Logo = {}

-- Bars measured from the original 256x256 artwork, normalised to a 140px box at (58, 58).
-- { centerX, centerY, length }, all bars are 13px thick and rotated -45 degrees.
local BOX_ORIGIN, BOX_SIZE, THICKNESS = 58, 140, 13
local BARS = {
	{ 108.8, 105.7, 118.8 },
	{ 141.5, 106.5, 117.4 },
	{ 138.8, 142.7, 138.6 },
	{ 155.8, 158.8, 91.9 },
	{ 81.3, 166.2, 33.9 },
}

function Logo.Create(size, themeKey, props)
	local holder = Create("Frame", {
		Name = "Logo",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(size or 24, size or 24),
	})
	for index, bar in ipairs(BARS) do
		Create("Frame", {
			Name = "Bar" .. index,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale((bar[1] - BOX_ORIGIN) / BOX_SIZE, (bar[2] - BOX_ORIGIN) / BOX_SIZE),
			Size = UDim2.fromScale(bar[3] / BOX_SIZE, THICKNESS / BOX_SIZE),
			Rotation = -45,
			Theme = { BackgroundColor3 = themeKey or "Text" },
			Parent = holder,
		}, { Util.Round() })
	end
	local parent
	if props then
		for key, value in pairs(props) do
			if key == "Parent" then
				parent = value
			else
				holder[key] = value
			end
		end
	end
	if parent then
		holder.Parent = parent
	end
	return holder
end

return Logo
