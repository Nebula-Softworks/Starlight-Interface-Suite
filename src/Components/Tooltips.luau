local Utilities = require("../Utilities")
local services = require("../Utilities/Services")
local Creator = require("../Utilities/Creator")
local ImageParser = require("../Utilities/ImageParser")

local Camera = services.Camera

local module = {}

local New = function(Class, Properties, Children)
	return Creator:New(Class, Properties, Children, module.Library)
end

function module.Init(Library)
	-- create folder and dropdown and color picker folder
	module.Library = Library

	module.Instance = New("Folder", {
		Name = "Tooltips",
		Parent = Library.Instance,
	}, {
		New("Folder", {
			Name = "Popups",
		}),
	})
end

function module.AddTooltip(hoverobject, text)
	local Tooltip = {}

	Tooltip.Instance = New("Frame", {
		Name = hoverobject.Name,
		Parent = module.Instance,
		AnchorPoint = Vector2.new(1, 0),
		Size = UDim2.fromOffset(200, 24),
		ZIndex = 500,
		Visible = false,
		ThemeData = {
			BackgroundColor3 = "ElementBackground",
		},
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 8),
		}),
		New("UIStroke", {
			Thickness = 0.5,
			Transparency = 0.5,
			ThemeData = {
				Color = "Stroke",
			},
		}),
		New("UIPadding", {
			PaddingBottom = UDim.new(0, 6),
			PaddingTop = UDim.new(0, 6),
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
		}),
		New("TextLabel", {
			Name = "Text",
			ZIndex = 501,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.Bold),
			ThemeData = {
				TextColor3 = "PrimaryText",
			},
			TextWrapped = false,
			TextTransparency = 0.2,
			TextXAlignment = Enum.TextXAlignment.Center,
		}),
	})

	Tooltip.Hover = New("Frame", {
		Name = "Tooltip",
		Parent = hoverobject,
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -2, 0.5, 1),
		Size = UDim2.fromOffset(16, 16),
		ZIndex = hoverobject.ZIndex + 1,
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(1, 0),
		}),
		New("UIStroke", {
			Transparency = 0.5,
			ThemeData = {
				Color = "Stroke",
			},
		}),
		New("ImageLabel", {
			Name = "Icon",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(10, 10),
			ZIndex = hoverobject.ZIndex + 1,
			Image = ImageParser.GetAsset("TooltipIcon"),
			ThemeData = {
				ImageColor3 = "TooltipIcon",
			},
		}),
	})

	local delayThread = nil
	Creator:AddSignal((Tooltip.Hover :: Frame).MouseEnter, function()
		if delayThread then
			task.cancel(delayThread)
		end
		delayThread = task.delay(1, function()
			local x, y = Tooltip.Hover.AbsolutePosition.X + 16, Tooltip.Hover.AbsolutePosition.Y + 21

			if x - Tooltip.Instance.AbsoluteSize.X < 6 then
				x = 6 + Tooltip.Instance.AbsoluteSize.X
			end
			if y + Tooltip.Instance.AbsoluteSize.Y > Camera.ViewportSize.Y - 6 then
				y = Camera.ViewportSize.Y - 6
			end

			Tooltip.Instance.Position = UDim2.fromOffset(x, y)
			Tooltip.Instance.Visible = true
		end)
	end)
	Creator:AddSignal((Tooltip.Hover :: Frame).MouseLeave, function()
		if delayThread then
			task.cancel(delayThread)
		end
		Tooltip.Instance.Visible = false
	end)

	function Tooltip.UpdateText(newText: string)
		Tooltip.Hover.Visible = Utilities:Trim(newText or "") ~= ""

		Tooltip.Instance.Visible = true
		Tooltip.Instance.Text.Size = UDim2.fromOffset(176, math.huge)
		Tooltip.Instance.Text.Text = newText or ""
		Tooltip.Instance.Text.Size =
			UDim2.fromOffset(Tooltip.Instance.Text.TextBounds.X, Tooltip.Instance.Text.TextBounds.Y)
		Tooltip.Instance.Size =
			UDim2.fromOffset(Tooltip.Instance.Text.TextBounds.X + 48, Tooltip.Instance.Text.TextBounds.Y + 12)
		Tooltip.Instance.Visible = false
	end
	Tooltip.UpdateText(text)

	return Tooltip
end

return module
