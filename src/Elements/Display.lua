--[[
	Display elements (no flags, nothing saved)

	Section:AddLabel("Text" | { Text, Color = "SubText" | Color3, TextSize, Align = "Left" })
	Section:AddParagraph({ Title, Content })
	Section:AddDivider("optional text")
	Section:AddSpacer(height)
	Section:AddTable({
		Columns = { "What", "Now" }, Widths = { 0.4, 0.6 },
		Rows = { { "Coins", "31,800" }, { "Rep", { Text = "Starter", Color = "Accent" } } },
		Footer = true,               -- "4 rows" counter
	})
	Section:AddStats({ Columns = 3, Items = { { Id = "fps", Title = "fps", Value = "60" } } })
	Section:AddImage({ Image = "rbxassetid://...", Height = 100, Caption = "PROFILE" })
	Section:AddProgress({ Title = "Season Pass", Value = 40, Max = 100 })
]]

local Theme = require("Theme")
local Util = require("Util")
local Base = require("Elements/Base")

local Create, Text, Tween = Util.Create, Util.Text, Util.Tween
local Mixin = Base.Mixin

--// Label ------------------------------------------------------------------------

function Mixin:AddLabel(a, b)
	local options = typeof(a) == "table" and a or { Text = a }
	if typeof(b) == "table" then
		for key, value in pairs(b) do
			options[key] = value
		end
	end
	local element = Base.New(self, "Label", nil, options)
	element.Title = options.Text or options.Title or ""

	local label = Text({
		Name = "Label",
		Text = element.Title,
		TextSize = options.TextSize or 13,
		FontFace = Util.Fonts.Regular,
		RichText = true,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment[options.Align or "Left"],
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1,
		Theme = { TextColor3 = "SubText" },
		Parent = element.Inner,
	})
	if options.Color then
		Util.Color(label, "TextColor3", options.Color)
	end
	element.TitleLabel = label

	function element:SetText(text)
		self.Title = text
		label.Text = text
		return self
	end
	element.Set = element.SetText

	function element:SetColor(color)
		Util.Color(label, "TextColor3", color)
		return self
	end

	return element:_Finish()
end

--// Paragraph --------------------------------------------------------------------

function Mixin:AddParagraph(a, b)
	local options = typeof(a) == "table" and a or { Title = a, Content = b }
	options.Description = options.Content or options.Description
	local element = Base.New(self, "Paragraph", nil, options)
	element.Inner:FindFirstChildOfClass("UIListLayout").Padding = UDim.new(0, 3)
	Base.Title(element, element.Inner, 1, { FontFace = Util.Fonts.SemiBold })
	local body = Base.Desc(element, element.Inner, 2)
	body.TextSize = 13

	function element:SetContent(text)
		return self:SetDescription(text)
	end

	return element:_Finish()
end

--// Divider ----------------------------------------------------------------------

function Mixin:AddDivider(a)
	local options = typeof(a) == "table" and a or { Text = a }
	local element = Base.New(self, "Divider", nil, options)
	element.Title = options.Text or ""
	local holder = Create("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, options.Text and 16 or 7),
		LayoutOrder = 1,
		Parent = element.Inner,
	})
	Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.new(1, 0, 0, 1),
		Theme = { BackgroundColor3 = "Border" },
		Parent = holder,
	})
	if options.Text then
		element.TitleLabel = Text({
			Text = options.Text,
			TextSize = 12,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(0, 16),
			AutomaticSize = Enum.AutomaticSize.X,
			TextXAlignment = Enum.TextXAlignment.Center,
			BackgroundTransparency = 0,
			Theme = { TextColor3 = "SubText", BackgroundColor3 = "Section" },
			Parent = holder,
		}, nil)
		Create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), Parent = element.TitleLabel })
	end
	return element:_Finish()
end

function Mixin:AddSpacer(height)
	local element = Base.New(self, "Spacer", nil, {})
	Create("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, height or 6),
		Parent = element.Inner,
	})
	return element:_Finish()
end

--// Table ------------------------------------------------------------------------

local function CellValue(value)
	if typeof(value) == "table" then
		return tostring(value.Text or value[1] or ""), value.Color
	end
	return tostring(value == nil and "" or value), nil
end

function Mixin:AddTable(options)
	options = options or {}
	local element = Base.New(self, "Table", nil, options)
	element.Columns = options.Columns or {}
	element.Rows = {}
	element._rowFrames = {}

	local columnCount = math.max(#element.Columns, 1)
	local widths = options.Widths
	if not widths then
		widths = {}
		for index = 1, columnCount do
			widths[index] = 1 / columnCount
		end
	end
	element.Widths = widths
	local rowHeight = options.RowHeight or 28

	local function ColumnX(index)
		local x = 0
		for column = 1, index - 1 do
			x = x + (widths[column] or 0)
		end
		return x
	end

	local function Alignment(index)
		local align = options.Align and options.Align[index]
		return Enum.TextXAlignment[align or "Left"]
	end

	if options.Title then
		Base.Title(element, element.Inner, 0, { FontFace = Util.Fonts.SemiBold, TextSize = 13 })
	end

	if #element.Columns > 0 and options.ShowHeader ~= false then
		local header = Create("Frame", {
			Name = "Header",
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 18),
			LayoutOrder = 1,
			Parent = element.Inner,
		})
		for index, column in ipairs(element.Columns) do
			Text({
				Text = tostring(column),
				TextSize = 12,
				FontFace = Util.Fonts.Regular,
				TextXAlignment = Alignment(index),
				Position = UDim2.new(ColumnX(index), 10, 0, 0),
				Size = UDim2.new(widths[index] or 0, -14, 1, 0),
				Theme = { TextColor3 = "SubText" },
				Parent = header,
			})
		end
	end

	local body = Create("Frame", {
		Name = "Rows",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 2,
		Parent = element.Inner,
	}, { Util.List("Vertical", 3) })

	local footer = Text({
		Name = "Footer",
		TextSize = 11,
		FontFace = Util.Fonts.Regular,
		TextXAlignment = Enum.TextXAlignment.Right,
		Size = UDim2.new(1, 0, 0, 14),
		Visible = options.Footer ~= false,
		LayoutOrder = 3,
		Theme = { TextColor3 = "SubText" },
		Parent = element.Inner,
	})

	local function UpdateFooter()
		local count = #element.Rows
		footer.Text = count .. (count == 1 and " row" or " rows")
	end

	local function SetCellLabel(label, value)
		local text, color = CellValue(value)
		label.Text = text
		if color then
			Util.Color(label, "TextColor3", color)
		else
			Theme.Set(label, "TextColor3", "Text")
		end
	end

	function element:AddRow(row)
		local frame = Create("Frame", {
			Name = "Row",
			Size = UDim2.new(1, 0, 0, rowHeight),
			LayoutOrder = #self.Rows + 1,
			Theme = { BackgroundColor3 = "Element" },
			Parent = body,
		}, { Util.Corner("Small") })
		local cells = {}
		for index = 1, columnCount do
			local label = Text({
				TextSize = 13,
				RichText = true,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Alignment(index),
				Position = UDim2.new(ColumnX(index), 10, 0, 0),
				Size = UDim2.new(widths[index] or 0, -14, 1, 0),
				Parent = frame,
			})
			SetCellLabel(label, row[index])
			cells[index] = label
		end
		table.insert(self.Rows, row)
		table.insert(self._rowFrames, { Frame = frame, Cells = cells })
		UpdateFooter()
		return #self.Rows
	end

	function element:SetRows(rows)
		for _, info in ipairs(self._rowFrames) do
			info.Frame:Destroy()
		end
		self.Rows = {}
		self._rowFrames = {}
		for _, row in ipairs(rows or {}) do
			self:AddRow(row)
		end
		UpdateFooter()
		return self
	end

	function element:SetCell(rowIndex, columnIndex, value)
		local info = self._rowFrames[rowIndex]
		if info and info.Cells[columnIndex] then
			SetCellLabel(info.Cells[columnIndex], value)
			self.Rows[rowIndex][columnIndex] = value
		end
		return self
	end

	function element:RemoveRow(rowIndex)
		local rows = table.clone(self.Rows)
		table.remove(rows, rowIndex)
		return self:SetRows(rows)
	end

	function element:Clear()
		return self:SetRows({})
	end

	element:SetRows(options.Rows or {})
	return element:_Finish()
end

--// Stats ------------------------------------------------------------------------

function Mixin:AddStats(options)
	options = options or {}
	local element = Base.New(self, "Stats", nil, options)
	local columns = options.Columns or 3
	local gap = 6
	element._tiles = {}

	local grid = Create("Frame", {
		Name = "Grid",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1,
		Parent = element.Inner,
	}, {
		Create("UIGridLayout", {
			CellSize = UDim2.new(1 / columns, -math.ceil(gap * (columns - 1) / columns), 0, options.Height or 54),
			CellPadding = UDim2.fromOffset(gap, gap),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	function element:Add(item)
		local id = item.Id or item.Title
		local tile = Create("Frame", {
			Name = tostring(id),
			LayoutOrder = #grid:GetChildren(),
			Theme = { BackgroundColor3 = "Element" },
			Parent = grid,
		}, { Util.Corner("Element") })
		local value = Text({
			Text = tostring(item.Value or "-"),
			FontFace = Util.Fonts.Bold,
			TextSize = 17,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Position = UDim2.fromOffset(12, 9),
			Size = UDim2.new(1, -20, 0, 20),
			Parent = tile,
		})
		local label = Text({
			Text = tostring(item.Title or id),
			TextSize = 12,
			FontFace = Util.Fonts.Regular,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Position = UDim2.fromOffset(12, 30),
			Size = UDim2.new(1, -20, 0, 14),
			Theme = { TextColor3 = "SubText" },
			Parent = tile,
		})
		if item.Color then
			Util.Color(value, "TextColor3", item.Color)
		end
		self._tiles[id] = { Frame = tile, Value = value, Label = label }
		return self
	end

	function element:Set(id, value, title)
		local tile = self._tiles[id]
		if tile then
			tile.Value.Text = tostring(value)
			if title then
				tile.Label.Text = tostring(title)
			end
		end
		return self
	end

	function element:Get(id)
		local tile = self._tiles[id]
		return tile and tile.Value.Text or nil
	end

	for _, item in ipairs(options.Items or {}) do
		element:Add(item)
	end

	return element:_Finish()
end

--// Image ------------------------------------------------------------------------

function Mixin:AddImage(options)
	options = typeof(options) == "table" and options or { Image = options }
	local element = Base.New(self, "Image", nil, options)
	element.Title = options.Caption or options.Title or ""

	local image = Create("ImageLabel", {
		Name = "Image",
		Image = Util.Image(options.Image),
		ScaleType = Enum.ScaleType[options.ScaleType or "Crop"],
		Size = UDim2.new(1, 0, 0, options.Height or 100),
		ClipsDescendants = true,
		LayoutOrder = 1,
		Theme = { BackgroundColor3 = "Element" },
		Parent = element.Inner,
	}, { Util.Corner("Element") })

	local shade = Create("Frame", {
		Name = "Shade",
		BackgroundColor3 = Color3.new(0, 0, 0),
		Size = UDim2.fromScale(1, 1),
		Visible = options.Caption ~= nil,
		Parent = image,
	}, {
		Util.Corner("Element"),
		Create("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.5, 0.8),
				NumberSequenceKeypoint.new(1, 0.25),
			}),
		}),
	})

	local caption = Text({
		Name = "Caption",
		Text = options.Caption or "",
		FontFace = Util.Fonts.Bold,
		TextSize = 15,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 12, 1, -10),
		Size = UDim2.new(1, -24, 0, 18),
		Theme = {},
		TextColor3 = Color3.new(1, 1, 1),
		Parent = image,
	})

	if options.AccentLine ~= false then
		Create("Frame", {
			Name = "Line",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 2, 1, 0),
			Size = UDim2.new(1, -4, 0, 2),
			Theme = { BackgroundColor3 = "Accent" },
			Parent = image,
		})
	end

	function element:SetImage(value)
		image.Image = Util.Image(value)
		return self
	end

	function element:SetCaption(text)
		caption.Text = text or ""
		shade.Visible = text ~= nil and text ~= ""
		return self
	end

	element.Image = image
	return element:_Finish()
end

--// Progress ---------------------------------------------------------------------

function Mixin:AddProgress(options)
	options = options or {}
	local element = Base.New(self, "Progress", nil, options)
	element.Value = options.Value or options.Default or 0
	element.Max = options.Max or 100

	local top = Create("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 18),
		LayoutOrder = 1,
		Parent = element.Inner,
	})
	Base.Title(element, top, 1, {
		Size = UDim2.new(1, -70, 1, 0),
		AutomaticSize = Enum.AutomaticSize.None,
		TextSize = 13,
		TextWrapped = false,
	})
	local valueLabel = Text({
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0, 70, 1, 0),
		Theme = { TextColor3 = "SubText" },
		Parent = top,
	})
	local track = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 6),
		LayoutOrder = 2,
		Theme = { BackgroundColor3 = "Element" },
		Parent = element.Inner,
	}, { Util.Round() })
	local fill = Create("Frame", {
		Size = UDim2.fromScale(0, 1),
		Theme = { BackgroundColor3 = "Accent" },
		Parent = track,
	}, { Util.Round() })
	if options.Color then
		Util.Color(fill, "BackgroundColor3", options.Color)
	end
	Base.Desc(element, element.Inner, 3)

	function element:SetValue(value)
		self.Value = math.clamp(tonumber(value) or 0, 0, self.Max)
		local alpha = self.Max > 0 and self.Value / self.Max or 0
		Tween(fill, { Size = UDim2.fromScale(alpha, 1) }, 0.2)
		if options.Format then
			valueLabel.Text = tostring(options.Format(self.Value, self.Max))
		else
			valueLabel.Text = string.format("%d%%", math.floor(alpha * 100 + 0.5))
		end
		return self
	end
	element.Set = element.SetValue

	function element:SetMax(value)
		self.Max = value
		return self:SetValue(self.Value)
	end

	element:SetValue(element.Value)
	return element:_Finish()
end

return true
