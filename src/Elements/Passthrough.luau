local binder = require("@packages/binder")
local Creator = require("../Utilities/Creator")
local utilities = require("../Utilities")
local Enums = require("../Utilities/Enums")

return function(
	Config: {
		Height: number?,
		HeightMethod: Enums.HeightMethod?,
		Instance: GuiObject,
	},
	Container,
	Library
)
	local New = function(Class, Properties, Children)
		Creator:New(Class, Properties, Children, Library)
	end

	local Passthrough = {
		Type = "Passthrough",
		Config = Config,
	}

	Passthrough = binder.Wrap(Passthrough, {}, nil, { "Type" })
	Passthrough.Config = binder.Wrap(Passthrough.Config, {
		Height = function(value)
			if not value then
				value = 1
			end

			if Passthrough.Config.HeightMethod == Enums.HeightMethods.Absolute then
				Passthrough.Instance.Size = UDim2.fromOffset(0, value)
			else
				Passthrough.Instance.Size = UDim2.fromOffset(0, (Passthrough.Instance.AbsoluteSize.X - 2) * value)
			end
		end,
		Instance = function(value)
			for _, instance in pairs(Passthrough.Instance:GetChildren()) do
				instance:Destroy()
			end
			value.Parent = Passthrough.Instance
		end,
	})

	Passthrough.Instance = New("Frame", {
		Name = "Passthrough",
		Parent = Container.ElementContainer,

		BackgroundTransparency = 1,
		ZIndex = Library.Windows.MainWindow.Instance.ZIndex + 3,
		ClipsDescendants = true,
	}, {
		New("UIPadding", {
			PaddingLeft = UDim.new(0, 1),
			PaddingRight = UDim.new(0, 1),
		}),
	})

	binder.Apply(Config, Passthrough.Config)

	Creator:AddSignal(Passthrough.Instance:GetPropertyChangedSignal("AbsoluteSize"), function()
		if not (Passthrough.Config.HeightMethod == Enums.HeightMethods.AspectRatio) then
			return
		end

		if
			Passthrough.Instance.Size.Y.Offset
			== (Passthrough.Instance.AbsoluteSize.X - 2) * Passthrough.Config.Height
		then
			return
		end
		Passthrough.Instance.Size =
			UDim2.fromOffset(0, (Passthrough.Instance.AbsoluteSize.X - 2) * Passthrough.Config.Height)
	end)

	-- user is required to have their instance auto update zindex and ensure it doesnt error when its destroyed
	local zindexupd = Creator:AddSignal(
		Library.Windows.MainWindow.Instance:GetPropertyChangedSignal("ZIndex"),
		function()
			Passthrough.Instance.ZIndex = Library.Windows.MainWindow.Instance.ZIndex + 3
		end
	)

	function Passthrough:Destroy()
		Passthrough.Instance:Destroy()
		zindexupd:Disconnect()
		Passthrough = nil
	end

	return Passthrough
end
