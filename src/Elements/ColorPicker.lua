--[[
	ColorPicker
	Section:AddColorPicker("Flag", {
		Title = "ESP Color",
		Default = Color3.fromRGB(167, 139, 250),
		Transparency = 0,                       -- omit to hide the transparency bar
		Callback = function(color, transparency) end,
	})

	picker:Set(Color3 | "#hex" | { Color = Color3, Transparency = n }, transparency?)
	picker.Value -> Color3, picker.Transparency -> number?
]]

local Theme = require("Theme")
local Util = require("Util")
local Base = require("Elements/Base")

local Create, Text = Util.Create, Util.Text
local Mixin = Base.Mixin

local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new(0, 0, 0)

local Rainbow
do
	local keypoints = {}
	for index = 0, 6 do
		table.insert(keypoints, ColorSequenceKeypoint.new(index / 6, Color3.fromHSV((index / 6) % 1, 1, 1)))
	end
	keypoints[#keypoints] = ColorSequenceKeypoint.new(1, Color3.fromHSV(1, 1, 1))
	Rainbow = ColorSequence.new(keypoints)
end

local function OutlineStroke(color, thickness)
	return Create("UIStroke", { Color = color, Thickness = thickness or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end

local function ToColor(value)
	if typeof(value) == "Color3" then
		return value
	end
	if typeof(value) == "string" then
		local ok, color = pcall(Color3.fromHex, (string.gsub(value, "#", "")))
		if ok then
			return color
		end
	end
	return nil
end

function Base.SetupColorPicker(element, swatchParent, expandParent, options, swatchOrder)
	local default = ToColor(options.Default) or WHITE
	local hue, sat, vib = default:ToHSV()
	element.Hue, element.Sat, element.Vib = hue, sat, vib
	element.Value = default
	element.Transparency = options.Transparency
	local hasAlpha = options.Transparency ~= nil

	local swatch = Create("TextButton", {
		Name = "Swatch",
		Size = UDim2.fromOffset(30, 18),
		BackgroundColor3 = default,
		LayoutOrder = swatchOrder or 1,
		Parent = swatchParent,
	}, { Util.Corner("Small"), Util.Stroke("Border") })
	if not element.Root then
		element.Root = swatch
	end

	local panel = Create("Frame", {
		Name = "Picker",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, hasAlpha and 172 or 152),
		Visible = false,
		LayoutOrder = 50,
		Parent = expandParent,
	})
	table.insert(element._extra, panel)

	local sv = Create("TextButton", {
		Name = "SaturationValue",
		Size = UDim2.new(1, -28, 0, 120),
		BackgroundColor3 = Color3.fromHSV(hue, 1, 1),
		Parent = panel,
	}, { Util.Corner("Element") })
	Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = WHITE,
		Parent = sv,
	}, { Util.Corner("Element"), Create("UIGradient", { Transparency = NumberSequence.new(0, 1) }) })
	Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = BLACK,
		Parent = sv,
	}, { Util.Corner("Element"), Create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }) })
	local svCursor = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(10, 10),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = sv,
	}, { Util.Round(), OutlineStroke(WHITE, 2) })

	local hueBar = Create("TextButton", {
		Name = "Hue",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.new(0, 18, 0, 120),
		BackgroundColor3 = WHITE,
		Parent = panel,
	}, { Util.Corner("Element"), Create("UIGradient", { Rotation = 90, Color = Rainbow }) })
	local hueCursor = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.new(1, 4, 0, 4),
		BackgroundColor3 = WHITE,
		Parent = hueBar,
	}, { Util.Corner(2), OutlineStroke(BLACK, 1) })

	local alphaBar, alphaCursor
	if hasAlpha then
		alphaBar = Create("TextButton", {
			Name = "Transparency",
			Position = UDim2.fromOffset(0, 130),
			Size = UDim2.new(1, 0, 0, 12),
			BackgroundColor3 = default,
			Parent = panel,
		}, { Util.Corner("Small"), Create("UIGradient", { Transparency = NumberSequence.new(0, 1) }) })
		alphaCursor = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.new(0, 4, 1, 4),
			BackgroundColor3 = WHITE,
			Parent = alphaBar,
		}, { Util.Corner(2), OutlineStroke(BLACK, 1) })
	end

	local bottom = hasAlpha and 148 or 128
	local hexBox = Create("TextBox", {
		Name = "Hex",
		Position = UDim2.fromOffset(0, bottom),
		Size = UDim2.new(0.5, -4, 0, 24),
		TextSize = 12,
		Theme = { BackgroundColor3 = "Element", TextColor3 = "Text" },
		Parent = panel,
	}, { Util.Corner("Small"), Util.Stroke("Border") })
	local rgbLabel = Text({
		Position = UDim2.new(0.5, 4, 0, bottom),
		Size = UDim2.new(0.5, -4, 0, 24),
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Center,
		Theme = { TextColor3 = "SubText" },
		Parent = panel,
	})

	local function Render()
		local color = Color3.fromHSV(element.Hue, element.Sat, element.Vib)
		element.Value = color
		swatch.BackgroundColor3 = color
		sv.BackgroundColor3 = Color3.fromHSV(element.Hue, 1, 1)
		svCursor.Position = UDim2.fromScale(element.Sat, 1 - element.Vib)
		hueCursor.Position = UDim2.fromScale(0.5, element.Hue)
		if alphaBar then
			alphaBar.BackgroundColor3 = color
			alphaCursor.Position = UDim2.fromScale(element.Transparency or 0, 0.5)
		end
		if not hexBox:IsFocused() then
			hexBox.Text = "#" .. string.upper(color:ToHex())
		end
		rgbLabel.Text = string.format("%d, %d, %d", math.floor(color.R * 255 + 0.5), math.floor(color.G * 255 + 0.5), math.floor(color.B * 255 + 0.5))
	end

	local function Emit(silent)
		element:_Emit(element.Value, silent, element.Transparency)
	end

	Util.BindDrag(sv, function(pointer)
		if element.Locked then
			return
		end
		local position, size = sv.AbsolutePosition, sv.AbsoluteSize
		element.Sat = math.clamp((pointer.X - position.X) / math.max(size.X, 1), 0, 1)
		element.Vib = 1 - math.clamp((pointer.Y - position.Y) / math.max(size.Y, 1), 0, 1)
		Render()
		Emit()
	end)

	Util.BindDrag(hueBar, function(pointer)
		if element.Locked then
			return
		end
		element.Hue = math.clamp((pointer.Y - hueBar.AbsolutePosition.Y) / math.max(hueBar.AbsoluteSize.Y, 1), 0, 1)
		Render()
		Emit()
	end)

	if alphaBar then
		Util.BindDrag(alphaBar, function(pointer)
			if element.Locked then
				return
			end
			local value = (pointer.X - alphaBar.AbsolutePosition.X) / math.max(alphaBar.AbsoluteSize.X, 1)
			element.Transparency = math.floor(math.clamp(value, 0, 1) * 100 + 0.5) / 100
			Render()
			Emit()
		end)
	end

	hexBox.FocusLost:Connect(function()
		local color = ToColor(hexBox.Text)
		if color and not element.Locked then
			element:Set(color)
		else
			Render()
		end
	end)

	function element:Get()
		return self.Value
	end

	function element:Set(value, transparency, silent)
		local color = ToColor(value)
		if typeof(value) == "table" then
			color = ToColor(value.Color or value.Hex)
			if value.Transparency ~= nil then
				transparency = value.Transparency
			end
		end
		if color then
			local h, s, v = color:ToHSV()
			-- keep the hue when the colour is grey so the picker doesn't jump
			if s > 0 and v > 0 then
				self.Hue = h
			end
			self.Sat, self.Vib = s, v
		end
		if transparency ~= nil and hasAlpha then
			self.Transparency = math.clamp(tonumber(transparency) or 0, 0, 1)
		end
		Render()
		Emit(silent)
		return self
	end

	function element:SetOpen(open)
		self.Open = open == true
		panel.Visible = self.Open
		Theme.Set(swatch:FindFirstChildOfClass("UIStroke"), "Color", self.Open and "Accent" or "Border", 0.12)
		return self
	end

	function element:Serialize()
		return { Hex = self.Value:ToHex(), Transparency = self.Transparency }
	end

	function element:Deserialize(value)
		if typeof(value) == "table" then
			self:Set(value.Hex or value.Color, value.Transparency)
		else
			self:Set(value)
		end
	end

	swatch.MouseButton1Click:Connect(function()
		if not element.Locked then
			element:SetOpen(not element.Open)
		end
	end)

	Render()
end

function Mixin:AddColorPicker(a, b)
	local flag, options = Base.ParseArgs(a, b)
	local element = Base.New(self, "ColorPicker", flag, options)
	local row, addons = Base.Row(element, 0)
	Base.SetupColorPicker(element, addons, element.Inner, options, 1)
	row.MouseButton1Click:Connect(function()
		if not element.Locked then
			element:SetOpen(not element.Open)
		end
	end)
	return element:_Finish()
end
Mixin.AddColorpicker = Mixin.AddColorPicker

return true
