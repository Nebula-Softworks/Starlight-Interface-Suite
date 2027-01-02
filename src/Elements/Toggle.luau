local binder = require("@packages/binder")
local KeybindList = require("../Components/KeybindList")
local Creator = require("../Utilities/Creator")
local events = require("../Utilities/Events")
local Enums = require("../Utilities/Enums")
local services = require("../Utilities/Services")
local Tooltips = require("../Components/Tooltips")

return function(
	Config: {
		Name: string,
		CurrentValue: boolean?,
		Tooltip: string?,
		Enabled: boolean?,
		Callback: (value: boolean) -> any,

		ConfigFlag: any?,
		IgnoreConfig: boolean?,
	},
	Container,
	Library
)
	local New = function(Class, Properties, Children)
		return Creator:New(Class, Properties, Children, Library)
	end

	local Toggle = {
		Type = "Toggle",
		InputBinds = {},
		ColorPickers = {},

		OnChecked = events(),

		Config = Config,
	}
	Toggle = binder.Wrap(Toggle, {}, nil, { "Type", "OnChecked" })
	local currentCallbackConnection = nil
	local Tooltip
	Toggle.Config = binder.Wrap(Toggle.Config, {
		CurrentValue = function(value)
			local hasError
			if #Toggle.InputBinds > 0 then
				if Toggle.InputBinds[1].Config.Mode == Enums.KeybindTypes.Always then
					hasError = Toggle.OnChecked:Fire(value)
				else
					if not value then
						Toggle.InputBinds[1].Active = false
						hasError = Toggle.OnChecked:Fire(value)
					end
				end

				task.delay(0.2, KeybindList.Update)
			else
				hasError = Toggle.OnChecked:Fire(value)
			end
			if hasError then
				Toggle.Instance.Text = "Callback Error"
				services.TweenService
					:Create(
						Toggle.Instance,
						TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
						{ BackgroundTransparency = 0.7 }
					)
					:Play()
				task.delay(1.5, function()
					Toggle.Instance.Text = Toggle.Config.Name
					services.TweenService
						:Create(
							Toggle.Instance,
							TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
							{ BackgroundTransparency = 1 }
						)
						:Play()
				end)
			end
			services.TweenService
				:Create(
					Toggle.Instance.Checkbox,
					TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
					{ BackgroundTransparency = value and 0 or 0.9 }
				)
				:Play()
		end,
		Enabled = function(value)
			Toggle.Instance.Interactable = value
			if not value then
				Toggle.Instance.TextTransparency = 0.5
				Toggle.Instance.Checkbox.UIStroke.Transparency = 0.75
				Toggle.Instance.Checkbox.DropShadowHolder.DropShadow.ImageTransparency = 0.75
				Toggle.Instance.Checkbox.BackgroundTransparency = 1
			else
				Toggle.Instance.TextTransparency = 0
				Toggle.Instance.Checkbox.UIStroke.Transparency = 0.5
				Toggle.Instance.Checkbox.DropShadowHolder.DropShadow.ImageTransparency = 0.5
				Toggle.Instance.Checkbox.BackgroundTransparency = 0.9
			end
		end,
		Name = function(value)
			Toggle.Instance.Text = value
			Toggle.Instance.Name = "TOGGLE_" .. value
		end,
		Tooltip = function(value)
			Tooltip.UpdateText(value)
		end,
		Callback = function(value)
			if currentCallbackConnection then
				currentCallbackConnection:Disconnect()
			end
			currentCallbackConnection = Toggle.OnChecked:Connect(value)
		end,
	})

	Toggle.Instance = New("TextLabel", {
		Parent = Container.ElementContainer,
		Name = "Toggle_" .. Toggle.Config.Name,

		Size = UDim2.fromOffset(100, 20),
		ZIndex = Container.ElementContainer.ZIndex + 1,
		FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.Bold),
		ThemeData = {
			BackgroundColor3 = "Bad", -- error handling
			TextColor3 = "PrimaryText",
		},
		Text = Toggle.Config.Name,
	}, {
		New("UIPadding", {
			PaddingLeft = UDim.new(0, 23),
			PaddingRight = UDim.new(0, 4),
		}),

		New("Frame", {
			Name = "Checkbox",
			AnchorPoint = Vector2.new(0, 0.5),
			ThemeData = {
				BackgroundColor3 = "Accent",
			},
			BackgroundTransparency = 0.9,
			Position = UDim2.new(0, -24, 0.5, 0),
			Size = UDim2.fromOffset(16, 16),
			ZIndex = Container.ElementContainer.ZIndex + 2,
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, 4),
			}),
			New("UIStroke", {
				ThemeData = {
					Color = "Accent",
				},
				Transparency = 0.5,
			}),
			New("Frame", {
				Name = "DropShadowHolder",
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
			}, {
				New("Glow", {
					Size = UDim2.new(1, 18, 1, 18),
					ZIndex = Container.ElementContainer.ZIndex + 1,
					ThemeData = {
						ImageColor3 = "Accent",
					},
				}),
			}),
		}),
		New("TextButton", {
			Name = "Interact",
			ZIndex = Container.ElementContainer.ZIndex + 3,
			Size = UDim2.new(1, 27, 1, 0),
			Position = UDim2.fromOffset(-23, 0),
		}),
	})

	binder.Apply(Config, Toggle.Config)

	Creator:AddSignal(Toggle.Instance.MouseEnter, function()
		if Toggle.Config.CurrentValue then
			return
		end
		Toggle.Instance.Checkbox.BackgroundTransparency = 0.8
	end)
	Creator:AddSignal(Toggle.Instance.MouseLeave, function()
		if Toggle.Config.CurrentValue then
			return
		end
		Toggle.Instance.Checkbox.BackgroundTransparency = 0.9
	end)

	Creator:AddSignal((Toggle.Instance.Interact :: TextButton).MouseButton1Click, function()
		Toggle.Config.CurrentValue = not Toggle.Config.CurrentValue
	end)

	-- tooltip
	Tooltip = Tooltips.AddTooltip(Toggle.Instance, Toggle.Config.Tooltip)

	local zindexupd = Creator:AddSignal(Container.ElementContainer:GetPropertyChangedSignal("ZIndex"), function()
		-- updating ZIndex cus fuck you roblox Shadows don't work on Sibling ZIndex. fuck u fuck u fuck u roblox
		Toggle.Instance.ZIndex = Container.ElementContainer.ZIndex + 1
		Tooltip.Hover.ZIndex = Container.ElementContainer.ZIndex + 2
		Tooltip.Hover.Icon.ZIndex = Container.ElementContainer.ZIndex + 2
		Toggle.Instance.Checkbox.ZIndex = Container.ElementContainer.ZIndex + 2
		Toggle.Instance.Checkbox.DropShadowHolder.DropShadow.ZIndex = Container.ElementContainer.ZIndex + 1
		Toggle.Instance.Interact.ZIndex = Container.ElementContainer.ZIndex + 3
	end)

	function Toggle:Destroy()
		Toggle.Instance:Destroy()
		Tooltip.Instance:Destroy()
		for _, color in pairs(Toggle.ColorPickers) do
			color:Destroy()
		end
		for _, bind in pairs(Toggle.InputBinds) do
			bind:Destroy()
		end
		Tooltip = nil
		zindexupd:Disconnect()
		Toggle = nil
	end

	-- sub elements
	function Toggle:UpdatePositions()
		if #Toggle.InputBinds > 0 then
			Toggle.InputBinds[1].Instance.Position = UDim2.new(
				1,
				-2 - (#Toggle.ColorPickers > 0 and Toggle.Instance.ColorPickers.AbsoluteSize.X + 4 or 0),
				0.5,
				1
			)
		end
	end

	function Toggle:CreateInputBind(Config)
		return require("./Keybind")(Config, Toggle, Library)
	end

	function Toggle:CreateColorPicker(Config)
		if not Toggle.Instance:FindFirstChild("ColorPickers") then
			New("Frame", {
				Name = "ColorPickers",
				Parent = Toggle.Instance,

				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.fromScale(1, 0.5),
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.fromScale(0, 0),
				ZIndex = Container.ElementContainer.ZIndex + 1,
			}, {
				New("UIListLayout", {
					Padding = UDim.new(0, 4),
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Right,
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}),
			})
		end

		return require("./ColorPicker")(Config, Toggle, Library)
	end

	return Toggle
end
