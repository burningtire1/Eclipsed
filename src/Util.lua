--[[
	Util
	Instance creation, tweening, layout helpers, input/drag handling and small helpers.
]]

local Library = require("Library")
local Services = require("Services")
local Theme = require("Theme")
local Style = require("Style")

local UserInputService = Services.UserInputService
local TweenService = Services.TweenService
local GuiService = Services.GuiService

local Util = {}

--// Fonts ------------------------------------------------------------------

Util.Fonts = {}

local function DefaultFamily()
	local ok, family = pcall(function()
		return Font.fromEnum(Enum.Font.BuilderSans).Family
	end)
	if ok and typeof(family) == "string" and family ~= "" then
		return family
	end
	return "rbxasset://fonts/families/GothamSSm.json"
end

function Util.BuildFonts(family)
	family = family or Style.Font or Library.FontFamily or DefaultFamily()
	Util.Fonts.Regular = Font.new(family, Enum.FontWeight.Regular)
	Util.Fonts.Medium = Font.new(family, Enum.FontWeight.Medium)
	Util.Fonts.SemiBold = Font.new(family, Enum.FontWeight.SemiBold)
	Util.Fonts.Bold = Font.new(family, Enum.FontWeight.Bold)
end

Util.BuildFonts()

--// Instances --------------------------------------------------------------

-- Create("Frame", { Size = ..., Theme = { BackgroundColor3 = "Section" }, Parent = x }, { children })
function Util.Create(className, props, children)
	local object = Instance.new(className)

	if object:IsA("GuiObject") then
		object.BorderSizePixel = 0
	end
	if object:IsA("TextButton") then
		object.AutoButtonColor = false
		object.Text = ""
	end
	if object:IsA("TextBox") then
		object.ClearTextOnFocus = false
		object.Text = ""
	end
	if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
		object.FontFace = Util.Fonts.Medium
		object.TextSize = 14
	end

	local parent, theme
	if props then
		for key, value in pairs(props) do
			if key == "Parent" then
				parent = value
			elseif key == "Theme" then
				theme = value
			else
				object[key] = value
			end
		end
	end
	if theme then
		Theme.Bind(object, theme)
	end
	if Style.TextScale ~= 1 and (object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox")) then
		object.TextSize = math.floor(object.TextSize * Style.TextScale + 0.5)
	end
	if children then
		for _, child in ipairs(children) do
			child.Parent = object
		end
	end
	if parent then
		object.Parent = parent
	end
	return object
end

local Create = Util.Create

function Util.Text(props)
	local merged = {
		BackgroundTransparency = 1,
		FontFace = Util.Fonts.Medium,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		Theme = { TextColor3 = "Text" },
	}
	for key, value in pairs(props or {}) do
		merged[key] = value
	end
	return Create("TextLabel", merged)
end

-- Corner(8) or Corner("Section") -> Style.SectionRadius ("Window", "Section", "Element", "Small")
function Util.Corner(radius)
	if typeof(radius) == "string" then
		radius = Style[radius .. "Radius"]
	end
	return Create("UICorner", { CornerRadius = UDim.new(0, radius or Style.ElementRadius) })
end

function Util.Round()
	return Create("UICorner", { CornerRadius = UDim.new(1, 0) })
end

function Util.Stroke(key, thickness, transparency)
	return Create("UIStroke", {
		Theme = { Color = key or "Border" },
		Thickness = thickness or Style.StrokeThickness,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
end

-- Padding(all) or Padding(top, bottom, left, right)
function Util.Padding(top, bottom, left, right)
	if bottom == nil then
		bottom, left, right = top, top, top
	end
	return Create("UIPadding", {
		PaddingTop = UDim.new(0, top),
		PaddingBottom = UDim.new(0, bottom),
		PaddingLeft = UDim.new(0, left),
		PaddingRight = UDim.new(0, right),
	})
end

function Util.List(direction, padding, horizontal, vertical)
	return Create("UIListLayout", {
		FillDirection = Enum.FillDirection[direction or "Vertical"],
		Padding = UDim.new(0, padding or 0),
		HorizontalAlignment = Enum.HorizontalAlignment[horizontal or "Left"],
		VerticalAlignment = Enum.VerticalAlignment[vertical or "Top"],
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
end

function Util.Tween(object, props, duration, style, direction)
	local tween = TweenService:Create(
		object,
		TweenInfo.new(Style.Duration(duration), style or Style.EasingStyle, direction or Enum.EasingDirection.Out),
		props
	)
	tween:Play()
	return tween
end

-- Hover colour swap that keeps working across theme changes.
function Util.Hover(object, normalKey, hoverKey, property, target)
	property = property or "BackgroundColor3"
	target = target or object
	object.MouseEnter:Connect(function()
		Theme.Set(target, property, hoverKey, 0.12)
	end)
	object.MouseLeave:Connect(function()
		Theme.Set(target, property, normalKey, 0.12)
	end)
end

-- Assigns either a Color3 or a theme key to a property.
function Util.Color(object, property, color)
	if typeof(color) == "Color3" then
		Theme.Unbind(object, property)
		object[property] = color
	elseif typeof(color) == "string" then
		Theme.Set(object, property, color)
	end
end

local WebImages = {}

-- Downloads an image URL once, caches it in the workspace and returns a custom asset id.
-- Needs HttpGet + writefile + getcustomasset (most executors). Returns "" when unsupported.
function Util.WebImage(url)
	local cached = WebImages[url]
	if cached ~= nil then
		return cached
	end
	local getAsset = (typeof(getcustomasset) == "function" and getcustomasset)
		or (typeof(getsynasset) == "function" and getsynasset)
		or nil
	local result = ""
	if getAsset and Services.FS.Supported then
		local folder = "Eclipsed/assets"
		local name = string.sub(string.gsub(url, "[^%w%.]", "_"), -80)
		local path = folder .. "/" .. name
		if not Services.FS.Read(path) then
			local ok, data = pcall(function()
				return game:HttpGet(url)
			end)
			if ok and typeof(data) == "string" and #data > 0 then
				Services.FS.EnsureFolder(folder)
				Services.FS.Write(path, data)
			end
		end
		local ok, asset = pcall(getAsset, path)
		if ok and typeof(asset) == "string" then
			result = asset
		end
	end
	WebImages[url] = result
	return result
end

-- Accepts an asset id (number or digits), an rbxasset string or an http(s) URL.
function Util.Image(value)
	if value == nil then
		return ""
	end
	if typeof(value) == "number" or string.match(tostring(value), "^%d+$") then
		return "rbxassetid://" .. tostring(value)
	end
	if string.find(tostring(value), "^https?://") then
		return Util.WebImage(tostring(value))
	end
	return tostring(value)
end

--// Input ------------------------------------------------------------------

-- Screen-space pointer position matching AbsolutePosition (ScreenGuis use IgnoreGuiInset).
function Util.Pointer(input)
	if input and input.UserInputType == Enum.UserInputType.Touch then
		local inset = GuiService:GetGuiInset()
		return Vector2.new(input.Position.X, input.Position.Y) + inset
	end
	return UserInputService:GetMouseLocation()
end

local DragHandlers = {}

function Util.StartDrag(onMove, onEnd)
	local handler = { Move = onMove, End = onEnd }
	DragHandlers[handler] = true
	return handler
end

local function IsPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end
Util.IsPress = IsPress

-- Calls onMove(pointer, input) on press and while dragging; onEnd() on release.
function Util.BindDrag(object, onMove, onEnd)
	object.InputBegan:Connect(function(input)
		if not IsPress(input) then
			return
		end
		onMove(Util.Pointer(input), input, true)
		Util.StartDrag(function(changed)
			onMove(Util.Pointer(changed), changed, false)
		end, onEnd)
	end)
end

-- Drags `target` by holding `handle`.
function Util.MakeDraggable(handle, target, onEnd)
	handle.InputBegan:Connect(function(input)
		if not IsPress(input) then
			return
		end
		local start = Util.Pointer(input)
		local startPosition = target.Position
		Util.StartDrag(function(changed)
			local delta = Util.Pointer(changed) - start
			target.Position = UDim2.new(
				startPosition.X.Scale,
				startPosition.X.Offset + delta.X,
				startPosition.Y.Scale,
				startPosition.Y.Offset + delta.Y
			)
		end, onEnd)
	end)
end

function Util.InitInput()
	Library:_Connect(UserInputService.InputChanged, function(input)
		local inputType = input.UserInputType
		if inputType == Enum.UserInputType.MouseMovement or inputType == Enum.UserInputType.Touch then
			for handler in pairs(DragHandlers) do
				local ok, err = pcall(handler.Move, input)
				if not ok then
					warn("[Eclipsed] drag error: " .. tostring(err))
				end
			end
		end
	end)
	Library:_Connect(UserInputService.InputEnded, function(input)
		if not IsPress(input) then
			return
		end
		for handler in pairs(DragHandlers) do
			DragHandlers[handler] = nil
			if handler.End then
				pcall(handler.End, input)
			end
		end
	end)
end

--// Keys -------------------------------------------------------------------

local KeyShort = {
	LeftShift = "LShift", RightShift = "RShift",
	LeftControl = "LCtrl", RightControl = "RCtrl",
	LeftAlt = "LAlt", RightAlt = "RAlt",
	LeftSuper = "LWin", RightSuper = "RWin",
	MouseButton1 = "MB1", MouseButton2 = "MB2", MouseButton3 = "MB3",
	Return = "Enter", Backspace = "Back", CapsLock = "Caps",
	Insert = "Ins", Delete = "Del", PageUp = "PgUp", PageDown = "PgDn",
	Zero = "0", One = "1", Two = "2", Three = "3", Four = "4",
	Five = "5", Six = "6", Seven = "7", Eight = "8", Nine = "9",
	KeypadZero = "Num0", KeypadOne = "Num1", KeypadTwo = "Num2", KeypadThree = "Num3",
	KeypadFour = "Num4", KeypadFive = "Num5", KeypadSix = "Num6", KeypadSeven = "Num7",
	KeypadEight = "Num8", KeypadNine = "Num9",
	Backquote = "`", Minus = "-", Equals = "=", LeftBracket = "[", RightBracket = "]",
	BackSlash = "\\", Semicolon = ";", Quote = "'", Comma = ",", Period = ".", Slash = "/",
}

function Util.KeyName(name)
	return KeyShort[name] or name
end

function Util.NormalizeKey(key)
	if key == nil or key == false or key == "" then
		return "None"
	end
	if typeof(key) == "EnumItem" then
		return key.Name
	end
	return tostring(key)
end

--// Misc -------------------------------------------------------------------

function Util.Decimals(increment)
	local fraction = string.match(tostring(increment), "%.(%d+)$")
	return fraction and #fraction or 0
end

function Util.Snap(value, increment, minimum)
	minimum = minimum or 0
	if not increment or increment <= 0 then
		return value
	end
	local snapped = minimum + math.floor((value - minimum) / increment + 0.5) * increment
	return tonumber(string.format("%.10f", snapped))
end

function Util.Mask(name)
	name = tostring(name)
	if #name <= 2 then
		return name .. "***"
	end
	return string.sub(name, 1, 2) .. string.rep("*", math.min(#name - 2, 10))
end

function Util.Trim(text)
	text = string.gsub(tostring(text or ""), "^%s+", "")
	text = string.gsub(text, "%s+$", "")
	return text
end

function Util.Ping()
	local ok, value = pcall(function()
		return Services.Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
	end)
	if ok and typeof(value) == "number" then
		return math.floor(value + 0.5)
	end
	ok, value = pcall(function()
		return Services.LocalPlayer:GetNetworkPing() * 2000
	end)
	if ok and typeof(value) == "number" then
		return math.floor(value + 0.5)
	end
	return 0
end

return Util
