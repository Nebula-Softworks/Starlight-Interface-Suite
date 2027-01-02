local binder = require("@packages/binder")
local Creator = require("../../Utilities/Creator")

return function(state: { [any]: boolean }, autoUpdate, Library, ElementContainer)
	local New = function(Class, Properties, Children)
		return Creator:New(Class, Properties, Children, Library)
	end

	local DependencyBox = setmetatable({
		Instance = nil,
		Config = {},
		ElementContainer = nil,
		Elements = {},

		Type = "DependencyBox",

		Library = Library,
	}, ElementContainer)
	DependencyBox = binder.Wrap(DependencyBox, {}, nil, { "Type" })

	DependencyBox.Instance = New("Frame", {
		Name = "DependencyBox",
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, {
		New("UIListLayout", {
			Padding = UDim.new(0, 5),
			HorizontalFlex = Enum.UIFlexAlignment.Fill,
		}),
	})

	Creator:AddSignal(Library.MainWindow.Instance:GetPropertyChangedSignal("ZIndex"), function()
		-- updating ZIndex cus fuck you roblox Shadows don't work on Sibling ZIndex. fuck u fuck u fuck u roblox
		DependencyBox.Instance.ZIndex = Library.MainWindow.Instance.ZIndex + 2
	end)

	function DependencyBox:UpdateVisbility()
		DependencyBox.Instance.Visible = state.Value
	end
	DependencyBox:UpdateVisbility()

	if autoUpdate then
		state = binder.Wrap(state, {
			Value = function()
				DependencyBox:UpdateVisbility()
			end,
		})
	end

	return DependencyBox
end
