local binder = require("@packages/binder")
local Creator = require("../Utilities/Creator")
local utilities = require("../Utilities")
local Elements = require("./")

return function(
	Config: {
		Text: string,
	},
	Container,
	Library
)
	if not Config.Text or utilities:Trim(Config.Text) == "" then
		return task.spawn(
			error,
			"Starlight Interface Suite | Specify text for a label!\nStarlight Interface Suite | If you just want to create a keybind or color picker, consider creating it on a toggle."
		)
	end

	local New = function(Class, Properties, Children)
		Creator:New(Class, Properties, Children, Library)
	end

	local Label = {
		Type = "Label",
		InputBinds = {},
		ColorPickers = {},

		Config = Config,
	}

	Label = binder.Wrap(Label, {}, nil, { "Type" })
	Label.Config = binder.Wrap(Label.Config, {
		Text = function(value: string)
			Label.Instance.Text = value
			Label.Instance.Name = value:sub(1, 10)
		end,
	})

	Label.Instance = New("TextLabel", {
		Name = "LABEL_" .. Label.Config.Text:sub(1, 10),
		Parent = Container.ElementContainer,

		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.fromOffset(100, 20),
		ZIndex = Container.ElementContainer.ZIndex + 1,
		FontFace = Font.new("rbxasset://fonts/families/Inter.json", Enum.FontWeight.Bold),
		TextWrapped = true,
		ThemeData = {
			BackgroundColor3 = "Bad", -- error handling for color pickers and binds
			TextColor3 = "PrimaryText",
		},
	}, {
		New("UIPadding", {
			PaddingLeft = UDim.new(0, -2),
			PaddingRight = UDim.new(0, 4),
			PaddingTop = UDim.new(0, 4),
		}),
	})

	binder.Apply(Config, Label.Config)

	local zindexupd = Creator:AddSignal(
		Library.Windows.MainWindow.Instance:GetPropertyChangedSignal("ZIndex"),
		function()
			-- updating ZIndex cus fuck you roblox Shadows don't work on Sibling ZIndex. fuck u fuck u fuck u roblox
			Label.Instance.ZIndex = Container.ElementContainer.ZIndex + 1
		end
	)

	function Label:Destroy()
		Label.Instance:Destroy()
		zindexupd:Disconnect()
		Label = nil
	end

	-- sub elements
	function Label:_UpdatePositions() end

	function Toggle:CreateInputBind(Config)
		return Elements.Keybind(Config, Label, Library)
	end

	function Toggle:CreateColorPicker(...)
		return Elements.ColorPicker(Config, Label, Library)
	end

	return Label
end
