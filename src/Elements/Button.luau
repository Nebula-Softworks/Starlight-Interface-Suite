local binder = require("@packages/binder")
local Creator = require("../Utilities/Creator")
local events = require("../Utilities/Events")
local services = require("../Utilities/Services")

return function(
	Config: {
		Name: string,
		DoubleClick: boolean?,
		Callback: () -> any,

		--ConfigFlag: any?,
		--IgnoreConfig: boolean?,
	},
	Container,
	Library
)
	local New = function(Class, Properties, Children)
		return Creator:New(Class, Properties, Children, Library)
	end

	local Button = {
		Type = "Button",
		Clicked = events(),

		Config = Config,
	}
	Button = binder.Wrap(Button, {}, nil, { "Type", "Clicked" })

	Button.Instance = New("Frame", {
		Parent = Container.ElementContainer,
		Name = "Button " .. Button.Config.Name,

		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(0, 28),
		ZIndex = Container.ElementContainer.ZIndex + 1,
	}, {
		New("UIListLayout", {
			Padding = UDim.new(0, 4),
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalFlex = Enum.UIFlexAlignment.Fill,
		}),
		New("UIPadding", {
			PaddingLeft = UDim.new(0, -2),
			PaddingRight = UDim.new(0, 3),
		}),

		New("Frame", {
			Name = "Primary",
			AnchorPoint = Vector2.new(0, 0.5),
			ThemeData = {
				BackgroundColor3 = "ElementBackground",
			},
			Size = UDim2.new(1, 0, 0, 28),
			ZIndex = Container.ElementContainer.ZIndex + 1,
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

			New("TextButton", {
				Name = "Interact",
				ZIndex = Container.ElementContainer.ZIndex + 3,
				Size = UDim2.fromScale(1, 1),
			}, {
				New("Frame", {
					Name = "FX",
					BackgroundTransparency = 0.9,
					Position = UDim2.fromScale(0.5, 0),
					AnchorPoint = Vector2.new(0.5, 0),
					Size = UDim2.fromScale(0, 1),
					ZIndex = Container.ElementContainer.ZIndex + 2,
					ThemeData = {
						BackgroundColor3 = "White",
					},
				}, {
					New("UICorner", {
						CornerRadius = UDim.new(0, 4),
					}),
				}),
			}),

			New("TextLabel", {
				Name = "Text",
				Size = UDim2.new(1, 0, 0, 28),
				ZIndex = Container.ElementContainer.ZIndex + 2,
				FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.Bold),
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Center,
				Text = Button.Config.Name,
				ThemeData = {
					TextColor3 = "PrimaryText",
				},
			}),

			New("Frame", {
				Name = "Error",
				BackgroundTransparency = 1, -- 0.7,
				Position = UDim2.fromOffset(-8, -6),
				Size = UDim2.fromScale(1, 1),
				ZIndex = Container.ElementContainer.ZIndex + 2,
				ThemeData = {
					BackgroundColor3 = "Bad",
				},
			}, {
				New("UICorner", {
					CornerRadius = UDim.new(0, 4),
				}),
			}),

			New("Folder", {
				Name = "HoverFX",
			}, {
				New("Frame", {
					Name = "Brighten",
					BackgroundTransparency = 1, -- 0.95,
					Position = UDim2.fromOffset(0, 0),
					Size = UDim2.fromScale(1, 1),
					ZIndex = Container.ElementContainer.ZIndex + 2,
					ThemeData = {
						BackgroundColor3 = "Accent",
					},
				}, {
					New("UICorner", {
						CornerRadius = UDim.new(0, 4),
					}),
				}),
				New("Frame", {
					Name = "Underline",
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.fromScale(0.5, 1),
					Size = UDim2.fromOffset(0, 1),
					ZIndex = Container.ElementContainer.ZIndex + 2,
					ThemeData = {
						BackgroundColor3 = "Accent",
					},
				}),
			}),
		}),
	})
	Creator:AddSignal((Button.Instance.Primary :: Frame).MouseEnter, function()
		services.TweenService
			:Create(
				Button.Instance.Primary.HoverFX.Brighten,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					BackgroundTransparency = 0.95,
				}
			)
			:Play()
		services.TweenService
			:Create(
				Button.Instance.Primary.UIStroke,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					Transparency = 0,
				}
			)
			:Play()
		services.TweenService
			:Create(
				Button.Instance.Primary.HoverFX.Underline,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					Size = UDim2.new(1, -3, 0, 1),
				}
			)
			:Play()
	end)
	Creator:AddSignal((Button.Instance.Primary :: Frame).MouseLeave, function()
		services.TweenService
			:Create(
				Button.Instance.Primary.HoverFX.Brighten,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					BackgroundTransparency = 1,
				}
			)
			:Play()
		services.TweenService
			:Create(
				Button.Instance.Primary.UIStroke,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					Transparency = 0.5,
				}
			)
			:Play()
		services.TweenService
			:Create(
				Button.Instance.Primary.HoverFX.Underline,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					Size = UDim2.fromOffset(0, 1),
				}
			)
			:Play()
	end)

	local hasBeenClickedOnce = false

	Creator:AddSignal((Button.Instance.Primary.Interact :: TextButton).MouseButton1Click, function()
		if Button.Config.DoubleClick and not hasBeenClickedOnce then
			hasBeenClickedOnce = true
			Button.Instance.Primary.Text.Text = "Are you sure?"
			task.delay(0.8, function()
				if hasBeenClickedOnce then
					hasBeenClickedOnce = false
					Button.Instance.Primary.Text.Text = Button.Config.Name
				end
			end)
			return
		end

		if Button.Config.DoubleClick then
			hasBeenClickedOnce = false
			Button.Instance.Primary.Text.Text = Button.Config.Name
		end

		local hasError = Button.Clicked:Fire()
		if hasError then
			Button.Instance.Primary.Text.Text = "Callback Error"
			services.TweenService
				:Create(
					Button.Instance.Primary.Error,
					TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
					{ BackgroundTransparency = 0.7 }
				)
				:Play()
			task.delay(1.5, function()
				Button.Instance.Primary.Text.Text = Button.Config.Name
				services.TweenService
					:Create(
						Button.Instance.Primary.Error,
						TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
						{ BackgroundTransparency = 1 }
					)
					:Play()
			end)
		end
	end)
	Creator:AddSignal((Button.Instance.Primary.Interact :: TextButton).MouseButton1Click, function()
		services.TweenService
			:Create(
				Button.Instance.Primary.Interact.FX,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					Size = UDim2.fromScale(1, 1),
				}
			)
			:Play()
		task.wait(0.3)
		local tween = services.TweenService:Create(
			Button.Instance.Primary.Interact.FX,
			TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
			{
				BackgroundTransparency = 1,
			}
		)
		tween.Completed:Connect(function()
			Button.Instance.Primary.Interact.FX.Size = UDim2.fromScale(0, 1)
			Button.Instance.Primary.Interact.FX.BackgroundTransparency = 0.9
		end)
		tween:Play()
	end)

	local zindexupd = Creator:AddSignal(Container.ElementContainer:GetPropertyChangedSignal("ZIndex"), function()
		-- updating ZIndex cus fuck you roblox Shadows don't work on Sibling ZIndex. fuck u fuck u fuck u roblox
		Button.Instance.ZIndex = Container.ElementContainer.ZIndex + 1
		Button.Instance.Primary.ZIndex = Container.ElementContainer.ZIndex + 1
		Button.Instance.Primary.Text.ZIndex = Container.ElementContainer.ZIndex + 2
		Button.Instance.Primary.Error.ZIndex = Container.ElementContainer.ZIndex + 2
		Button.Instance.Primary.HoverFX.Brighten.ZIndex = Container.ElementContainer.ZIndex + 2
		Button.Instance.Primary.HoverFX.Underline.ZIndex = Container.ElementContainer.ZIndex + 2
		Button.Instance.Primary.Interact.ZIndex = Container.ElementContainer.ZIndex + 3
		Button.Instance.Primary.Interact.FX.ZIndex = Container.ElementContainer.ZIndex + 3
	end)

	local currentCallbackConnection = nil
	Button.Config = binder.Wrap(Button.Config, {
		Name = function(value)
			Button.Instance.Primary.Text.Text = value
		end,
		Callback = function(value)
			if currentCallbackConnection then
				currentCallbackConnection:Disconnect()
			end
			currentCallbackConnection = Button.Clicked:Connect(value)
		end,
	})
	binder.Apply(Config, Button.Config)

	function Button:Destroy()
		Button.Instance:Destroy()
		zindexupd:Disconnect()
		Button = nil
	end

	-- Sub-button functionality
	function Button:CreateButton(
		Config: {
			Name: string,
			DoubleClick: boolean?,
			Callback: () -> any,

			--ConfigFlag: any?,
			--IgnoreConfig: boolean?,
		}
	)
		local Subbutton = {
			Type = "SubButton",
			Clicked = events(),

			Config = Config,
		}
		Subbutton = binder.Wrap(Subbutton, {}, nil, { "Type" })

		Subbutton.Instance = New("Frame", {
			Parent = Button.Instance,
			Name = "Secondary",
			AnchorPoint = Vector2.new(0, 0.5),
			LayoutOrder = 20,
			ThemeData = {
				BackgroundColor3 = "ElementBackground",
			},
			Size = UDim2.new(1, 0, 0, 28),
			ZIndex = Container.ElementContainer.ZIndex + 1,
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

			New("TextButton", {
				Name = "Interact",
				ZIndex = Container.ElementContainer.ZIndex + 3,
				Size = UDim2.fromScale(1, 1),
			}, {
				New("Frame", {
					Name = "FX",
					BackgroundTransparency = 0.9,
					AnchorPoint = Vector2.new(0.5, 0),
					Position = UDim2.fromScale(0.5, 0),
					Size = UDim2.fromScale(0, 1),
					ZIndex = Container.ElementContainer.ZIndex + 2,
					ThemeData = {
						BackgroundColor3 = "White",
					},
				}, {
					New("UICorner", {
						CornerRadius = UDim.new(0, 4),
					}),
				}),
			}),

			New("TextLabel", {
				Name = "Text",
				Size = UDim2.new(1, 0, 0, 28),
				ZIndex = Library.MainWindow.Instance.ZIndex + 4,
				FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.Bold),
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Center,
				Text = Subbutton.Config.Name,
				ThemeData = {
					TextColor3 = "PrimaryText",
				},
			}),

			New("Frame", {
				Name = "Error",
				BackgroundTransparency = 1, -- 0.7,
				Position = UDim2.fromOffset(-8, -6),
				Size = UDim2.fromScale(1, 1),
				ZIndex = Container.ElementContainer.ZIndex + 2,
				ThemeData = {
					BackgroundColor3 = "Bad",
				},
			}, {
				New("UICorner", {
					CornerRadius = UDim.new(0, 4),
				}),
			}),

			New("Folder", {
				Name = "HoverFX",
			}, {
				New("Frame", {
					Name = "Brighten",
					BackgroundTransparency = 1, -- 0.95,
					Position = UDim2.fromOffset(0, 0),
					Size = UDim2.fromScale(1, 1),
					ZIndex = Container.ElementContainer.ZIndex + 1,
					ThemeData = {
						BackgroundColor3 = "Accent",
					},
				}, {
					New("UICorner", {
						CornerRadius = UDim.new(0, 4),
					}),
				}),
				New("Frame", {
					Name = "Underline",
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.fromScale(0.5, 1),
					Size = UDim2.fromOffset(0, 2),
					ZIndex = Container.ElementContainer.ZIndex + 2,
					ThemeData = {
						BackgroundColor3 = "Accent",
					},
				}),
			}),
		})

		Creator:AddSignal((Subbutton.Instance :: Frame).MouseEnter, function()
			services.TweenService
				:Create(
					Subbutton.Instance.HoverFX.Brighten,
					TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
					{
						BackgroundTransparency = 0.95,
					}
				)
				:Play()
			services.TweenService
				:Create(
					Subbutton.Instance.UIStroke,
					TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
					{
						Transparency = 0,
					}
				)
				:Play()
			services.TweenService
				:Create(
					Subbutton.Instance.HoverFX.Underline,
					TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
					{
						Size = UDim2.new(1, -3, 0, 1),
					}
				)
				:Play()
		end)
		Creator:AddSignal((Subbutton.Instance :: Frame).MouseLeave, function()
			services.TweenService
				:Create(
					Subbutton.Instance.HoverFX.Brighten,
					TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
					{
						BackgroundTransparency = 1,
					}
				)
				:Play()
			services.TweenService
				:Create(
					Subbutton.Instance.UIStroke,
					TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
					{
						Transparency = 0.5,
					}
				)
				:Play()
			services.TweenService
				:Create(
					Subbutton.Instance.HoverFX.Underline,
					TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
					{
						Size = UDim2.fromOffset(0, 2),
					}
				)
				:Play()
		end)

		local hasBeenClickedOnce = false

		Creator:AddSignal((Subbutton.Instance.Interact :: TextButton).MouseButton1Click, function()
			if Subbutton.Config.DoubleClick and not hasBeenClickedOnce then
				hasBeenClickedOnce = true
				Subbutton.Instance.Text.Text = "Are you sure?"
				task.delay(0.8, function()
					if hasBeenClickedOnce then
						hasBeenClickedOnce = false
						Subbutton.Instance.Text.Text = Subbutton.Config.Name
					end
				end)
				return
			end

			if Subbutton.Config.DoubleClick then
				hasBeenClickedOnce = false
				Subbutton.Instance.Text.Text = Button.Config.Name
			end

			local hasError = Subbutton.Clicked:Fire()
			if hasError then
				Subbutton.Instance.Text.Text = "Callback Error"
				services.TweenService
					:Create(
						Subbutton.Instance.Error,
						TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
						{ BackgroundTransparency = 0.7 }
					)
					:Play()
				task.delay(1.5, function()
					Subbutton.Instance.Text.Text = Subbutton.Config.Name
					services.TweenService
						:Create(
							Subbutton.Instance.Error,
							TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
							{ BackgroundTransparency = 1 }
						)
						:Play()
				end)
			end
		end)
		Creator:AddSignal((Subbutton.Instance.Interact :: TextButton).MouseButton1Click, function()
			services.TweenService
				:Create(
					Subbutton.Instance.Interact.FX,
					TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
					{
						Size = UDim2.fromScale(1, 1),
					}
				)
				:Play()
			task.wait(0.3)
			local tween = services.TweenService:Create(
				Subbutton.Instance.Interact.FX,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					BackgroundTransparency = 1,
				}
			)
			tween.Completed:Connect(function()
				Subbutton.Instance.Interact.FX.Size = UDim2.fromScale(0, 1)
				Subbutton.Instance.Interact.FX.BackgroundTransparency = 0.9
			end)
			tween:Play()
		end)

		local zindexupd = Creator:AddSignal(Container.ElementContainer:GetPropertyChangedSignal("ZIndex"), function()
			-- updating ZIndex cus fuck you roblox Shadows don't work on Sibling ZIndex. fuck u fuck u fuck u roblox
			Subbutton.Instance.ZIndex = Container.ElementContainer.ZIndex + 1
			Subbutton.Instance.Text.ZIndex = Container.ElementContainer.ZIndex + 2
			Subbutton.Instance.Error.ZIndex = Container.ElementContainer.ZIndex + 2
			Subbutton.Instance.HoverFX.Brighten.ZIndex = Container.ElementContainer.ZIndex + 2
			Subbutton.Instance.HoverFX.Underline.ZIndex = Container.ElementContainer.ZIndex + 2
			Subbutton.Instance.Interact.ZIndex = Container.ElementContainer.ZIndex + 3
			Subbutton.Instance.Interact.FX.ZIndex = Container.ElementContainer.ZIndex + 2
		end)

		local currentCallbackConnection = nil
		Subbutton.Config = binder.Wrap(Subbutton.Config, {
			Name = function(value)
				Subbutton.Instance.Text.Text = value
			end,
			Callback = function(value)
				if currentCallbackConnection then
					currentCallbackConnection:Disconnect()
				end
				currentCallbackConnection = Button.Clicked:Connect(value)
			end,
		})
		binder.Apply(Config, Subbutton.Config)

		function Subbutton:Destroy()
			Subbutton.Instance:Destroy()
			zindexupd:Disconnect()
			Subbutton = nil
		end

		return Subbutton
	end

	return Button
end
