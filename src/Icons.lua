--[[
	Icons
	Icon lookup through Molto (https://molto.pages.dev), an icon registry for Roblox executors.
	Names are plain kebab-case Lucide names by default ("house", "settings", "sword").
	Also accepts rbxassetid strings / numbers directly. If Molto can't load, icons are hidden
	and layouts collapse around them, so the UI keeps working without icons.
]]

local Util = require("Util")
local Theme = require("Theme")

local Icons = {
	Provider = "lucide",
	Source = "https://molto.pages.dev/source.lua",
	_molto = nil,
	_tried = false,
	_cache = {},
}

function Icons.Load()
	if Icons._tried then
		return Icons._molto
	end
	Icons._tried = true
	local ok, molto = pcall(function()
		return loadstring(game:HttpGet(Icons.Source))()
	end)
	if ok and typeof(molto) == "table" and typeof(molto.GetAsset) == "function" then
		Icons._molto = molto
		if typeof(molto.SetProvider) == "function" then
			pcall(molto.SetProvider, Icons.Provider)
		end
	else
		warn("[Eclipsed] Molto icons unavailable, continuing without icons.")
	end
	return Icons._molto
end

-- lucide (default), tabler, heroicons, phosphor, solar, material, fluent
function Icons.SetProvider(provider)
	Icons.Provider = provider
	local molto = Icons._molto
	if molto and typeof(molto.SetProvider) == "function" then
		pcall(molto.SetProvider, provider)
	end
end

-- Returns { Image, RectSize, RectOffset } or nil.
function Icons.Get(name)
	if name == nil or name == "" or name == false then
		return nil
	end
	if typeof(name) == "number" or string.match(tostring(name), "^%d+$") or string.find(tostring(name), "rbxasset", 1, true) or string.find(tostring(name), "^https?://") then
		local image = Util.Image(name)
		return image ~= "" and { Image = image } or nil
	end
	local key = Icons.Provider .. ":" .. name
	local cached = Icons._cache[key]
	if cached ~= nil then
		return cached or nil
	end
	local molto = Icons.Load()
	if not molto then
		return nil
	end
	local ok, asset = pcall(molto.GetAsset, name, Icons.Provider)
	if ok and typeof(asset) == "table" and asset.Url then
		local result = { Image = asset.Url, RectSize = asset.ImageRectSize, RectOffset = asset.ImageRectOffset }
		Icons._cache[key] = result
		return result
	end
	Icons._cache[key] = false
	return nil
end

function Icons.Apply(image, name)
	local asset = Icons.Get(name)
	if asset then
		image.Image = asset.Image
		image.ImageRectSize = asset.RectSize or Vector2.zero
		image.ImageRectOffset = asset.RectOffset or Vector2.zero
		image.Visible = true
		return true
	end
	image.Visible = false
	return false
end

-- Creates an ImageLabel icon. Returns (image, found).
function Icons.Create(name, size, themeKey, props)
	local image = Util.Create("ImageLabel", {
		Name = "Icon",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(size or 16, size or 16),
		ScaleType = Enum.ScaleType.Fit,
		Theme = { ImageColor3 = themeKey or "Text" },
	})
	local parent
	if props then
		for key, value in pairs(props) do
			if key == "Parent" then
				parent = value
			else
				image[key] = value
			end
		end
	end
	local found = Icons.Apply(image, name)
	if parent then
		image.Parent = parent
	end
	return image, found
end

-- Small square icon button with a text fallback when the icon is missing.
function Icons.Button(name, fallback, parent, order, size)
	size = size or 30
	local button = Util.Create("TextButton", {
		Name = name or "Button",
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
		TextSize = 18,
		LayoutOrder = order or 1,
		Theme = { BackgroundColor3 = "Element", TextColor3 = "SubText" },
		Parent = parent,
	}, { Util.Corner("Element") })
	local image, found = Icons.Create(name, 16, "SubText", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Parent = button,
	})
	if not found then
		button.Text = fallback or ""
	end
	button.MouseEnter:Connect(function()
		Util.Tween(button, { BackgroundTransparency = 0 }, 0.12)
		Theme.Set(image, "ImageColor3", "Text", 0.12)
		Theme.Set(button, "TextColor3", "Text", 0.12)
	end)
	button.MouseLeave:Connect(function()
		Util.Tween(button, { BackgroundTransparency = 1 }, 0.12)
		Theme.Set(image, "ImageColor3", "SubText", 0.12)
		Theme.Set(button, "TextColor3", "SubText", 0.12)
	end)
	return button, image
end

return Icons
