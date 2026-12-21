local binder = require("@packages/binder")
local Creator = require("../Utilities/Creator")
local utilities = require("../Utilities")
local services = require("../Utilities/Services")
local imageparser = require("../Utilities/ImageParser")

return function(
	Config: {
		ID: string?,
		Image: string? | number?,
		AspectRatio: number?,
	},
	Container,
	Library
)
	if not Config.Image or (typeof(Config.Image) == "string" and utilities:Trim(Config.Image) == "") then
		return task.spawn(error, "Starlight Interface Suite | Specify an image!")
	end
	if typeof(Config.Image) == "string" and not Config.ID then
		return task.spawn(error, "Starlight Interface Suite | Specify an ID for string images!")
	end

	local New = function(Class, Properties, Children)
		Creator:New(Class, Properties, Children, Library)
	end

	local Image = {
		Type = "Image",

		Config = Config,
	}

	Image = binder.Wrap(Image, {}, nil, { "Type" })
	Image.Config = binder.Wrap(Image.Config, {
		Image = function(value: string | number)
			imageparser.AddAsset(
				Image.Config.ID,
				typeof(value) == "number" and value or nil,
				typeof(value) ~= "number" and value or nil,
				typeof(value) ~= "number",
				true
			)
			Image.Instance.Background.Image.Image = imageparser.GetAsset(Image.Config.ID)
		end,
		AspectRatio = function(value: number)
			Image.Instance.Size = UDim2.fromOffset(0, (Image.Instance.AbsoluteSize.X - 2) * value)
		end,
	})

	Image.Instance = New("Frame", {
		Name = "IMAGE_" .. tostring(Image.Config.Image):sub(1, 10),
		Parent = Container.ElementContainer,

		BackgroundTransparency = 1,
		ZIndex = Library.Windows.MainWindow.Instance.ZIndex + 3,
	}, {
		New("Frame", { -- if this seems stupid its so that the frame erm wont be extra long
			Name = "Background",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(-2, 0),
			Size = UDim2.new(1, -2, 1, -2),
			ZIndex = Library.Windows.MainWindow.Instance.ZIndex + 3,
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, 4),
			}),
			New("UIStroke", {
				Transparency = 0.5,
				ThemeData = {
					Color = "Stroke",
				},
			}),

			New("ImageLabel", {
				Name = "Image",
				Position = UDim2.fromOffset(1, 1),
				Size = UDim2.new(1, -2, 1, -2),
				ZIndex = Library.Windows.MainWindow.Instance.ZIndex + 4,
			}, {
				New("UICorner", {
					CornerRadius = UDim.new(0, 4),
				}),
			}),
		}),
	})

	binder.Apply(Config, Image.Config)

	-- slightly inefficient since it will repeat call itself again but uh idk
	-- if u have a idea/change pull request
	Creator:AddSignal((Image.Instance :: Frame):GetPropertyChangedSignal("AbsoluteSize"), function()
		if Image.Instance.Size.Y.Offset == (Image.Instance.AbsoluteSize.X - 2) * Image.Config.AspectRatio then
			return
		end
		Image.Instance.Size = UDim2.fromOffset(0, (Image.Instance.AbsoluteSize.X - 2) * Image.Config.AspectRatio)
	end)

	local zindexupd = Creator:AddSignal(
		Library.Windows.MainWindow.Instance:GetPropertyChangedSignal("ZIndex"),
		function()
			Image.Instance.ZIndex = Library.Windows.MainWindow.Instance.ZIndex + 3
			Image.Instance.Background.ZIndex = Library.Windows.MainWindow.Instance.ZIndex + 3
			Image.Instance.Background.Image.ZIndex = Library.Windows.MainWindow.Instance.ZIndex + 4
		end
	)

	function Image:Destroy()
		Image.Instance:Destroy()
		zindexupd:Disconnect()
		Image = nil
	end

	return Image
end
