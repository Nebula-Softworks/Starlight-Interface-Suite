local binder = require("@packages/binder")
local Creator = require("../../Utilities/Creator")

return function(state: { [any]: boolean }, Container, Library, ElementContainer)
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
		Parent = Container.ElementContainer,
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, {
		New("UIListLayout", {
			Padding = UDim.new(0, 5),
			HorizontalFlex = Enum.UIFlexAlignment.Fill,
		}),
	})
	DependencyBox.ElementContainer = DependencyBox.Instance

	local function UpdateZIndex()
		DependencyBox.Instance.ZIndex = Container.ElementContainer.ZIndex
	end
	Creator:AddSignal(Container.ElementContainer:GetPropertyChangedSignal("ZIndex"), UpdateZIndex)
	UpdateZIndex()

	function DependencyBox:UpdateVisibility(v)
		if v == nil and state.CurrentValue or v then
			UpdateZIndex()
			DependencyBox.Instance.Visible = true
			DependencyBox.Instance.AutomaticSize = Enum.AutomaticSize.Y
			for _, element in DependencyBox.Instance:GetChildren() do
				if element:IsA("TextLabel") then
					element.TextWrapped = not element.TextWrapped
				end
			end
			task.delay(0.1, function()
				for _, element in DependencyBox.Instance:GetChildren() do
					if element:IsA("TextLabel") then
						element.TextWrapped = not element.TextWrapped
					end
				end
			end)
			return
		end
		DependencyBox.Instance.AutomaticSize = Enum.AutomaticSize.None
		task.delay(1 / 999, function()
			DependencyBox.Instance.Visible = false
		end)
	end
	DependencyBox:UpdateVisibility()

	return DependencyBox
end
