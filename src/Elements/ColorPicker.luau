local binder = require("@packages/binder")
local Creator = require("../Utilities/Creator")
local utilities = require("../Utilities")
local events = require("../Utilities/Events")
local services = require("../Utilities/Services")
local imageparser = require("../Utilities/ImageParser")

local rainbowPickers = {}
local linkPickers = {}
Creator:AddSignal(services.RunService.RenderStepped, function()
	local hue = tick() % 6 / 6
	for _, picker in rainbowPickers do
		picker.Config.CurrentValue = Color3.fromHSV(hue, 1, 1)
	end
end)

return function(
	Config: {
		CurrentValue: Color3,
		Transparency: number?,
		Rainbow: boolean?,
		-- no callback, set manually via events.

		ConfigFlag: any?,
		IgnoreConfig: boolean?,
	},
	ParentElement,
	Library
)
	local New = function(Class, Properties, Children)
		return Creator:New(Class, Properties, Children, Library)
	end

	-- class and events
	local ColorPicker = {
		Type = "ColorPicker",

		ColorChanged = events(),
		TransparencyChanged = events(),

		Config = Config,
	}

	ColorPicker = binder.Wrap(ColorPicker, {}, nil, {
		"Type",
		"ColorChanged",
		"TransparencyChanged",
	})

	ColorPicker.Config = binder.Wrap(ColorPicker.Config, {
		CurrentValue = function(value: Color3)
			if not value then
				ColorPicker.Config.CurrentValue = Color3.new(1, 1, 1)
				return
			end
			local hasError = ColorPicker.ColorChanged:Fire(value)
			if hasError then
				ParentElement.Instance.Text = "Callback Error"
				services.TweenService
					:Create(
						ParentElement.Instance,
						TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
						{ BackgroundTransparency = 0.7 }
					)
					:Play()
				task.delay(1.5, function()
					ParentElement.Instance.Text = ParentElement.Config.Name
					services.TweenService
						:Create(
							ParentElement.Instance,
							TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
							{ BackgroundTransparency = 1 }
						)
						:Play()
				end)
			end

			local h, s, v = value:ToHSV()
			ColorPicker.PopupInstance.Container.ColorPicker.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
			ColorPicker.PopupInstance.Container.TransparencySlider.Color.BackgroundColor3 = value
			ColorPicker.Instance.BackgroundColor3 = value
			services.TweenService
				:Create(
					ColorPicker.PopupInstance.Container.HueSlider.Value,
					TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
					{ Size = UDim2.fromScale(h, 1) }
				)
				:Play()
			services.TweenService
				:Create(
					ColorPicker.PopupInstance.Container.ColorPicker.Point,
					TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
					{ Position = UDim2.fromScale(s, 1 - v) }
				)
				:Play()
			ColorPicker.PopupInstance.Container.Input.Header.Text = "#"
				.. string.format("%x", Config.Transparency * 255)
				.. value:ToHex()

			if s * 255 < 30 then
				if v * 255 > 90 and v * 255 < 180 then
					ColorPicker.PopupInstance.Container.ColorPicker.Point.UIStroke.Color = Color3.new(1, 1, 1)
				else
					ColorPicker.PopupInstance.Container.ColorPicker.Point.UIStroke.Color = Color3.fromRGB(165, 165, 165)
				end
				if v * 255 > 250 then
					ColorPicker.PopupInstance.Container.TransparencySlider.Value.Knob.BackgroundColor3 = Color3.new()
					ColorPicker.PopupInstance.Container.TransparencySlider.ImageColor3 = Color3.new()
				else
					ColorPicker.PopupInstance.Container.TransparencySlider.Value.Knob.BackgroundColor3 =
						Color3.new(1, 1, 1)
					ColorPicker.PopupInstance.Container.TransparencySlider.ImageColor3 = Color3.new(1, 1, 1)
				end
			else
				ColorPicker.PopupInstance.Container.TransparencySlider.Value.Knob.BackgroundColor3 = Color3.new(1, 1, 1)
				ColorPicker.PopupInstance.Container.TransparencySlider.ImageColor3 = Color3.new(1, 1, 1)
				ColorPicker.PopupInstance.Container.ColorPicker.Point.UIStroke.Color = Color3.fromRGB(165, 165, 165)
			end
			ColorPicker.PopupInstance.Container.ColorPicker.Point.BackgroundColor3 = value
		end,
		Transparency = function(value)
			if not value then
				local hasError = ColorPicker.TransparencyChanged:Fire(value)
				if hasError then
					ParentElement.Instance.Text = "Callback Error"
					services.TweenService
						:Create(
							ParentElement.Instance,
							TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
							{ BackgroundTransparency = 0.7 }
						)
						:Play()
					task.delay(1.5, function()
						ParentElement.Instance.Text = ParentElement.Config.Name
						services.TweenService
							:Create(
								ParentElement.Instance,
								TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
								{ BackgroundTransparency = 1 }
							)
							:Play()
					end)
				end
				ColorPicker.Instance.BackgroundTransparency = 0
				ColorPicker.PopupInstance.Container.TransparencySlider.Visible = false
				return
			end
			ColorPicker.PopupInstance.Container.TransparencySlider.Visible = true

			if value > 1 or value < 0 then
				ColorPicker.Config.Transparency = math.clamp(value, 0, 1)
				return
			end
			local hasError = ColorPicker.TransparencyChanged:Fire(value)
			if hasError then
				ParentElement.Instance.Text = "Callback Error"
				services.TweenService
					:Create(
						ParentElement.Instance,
						TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
						{ BackgroundTransparency = 0.7 }
					)
					:Play()
				task.delay(1.5, function()
					ParentElement.Instance.Text = ParentElement.Config.Name
					services.TweenService
						:Create(
							ParentElement.Instance,
							TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
							{ BackgroundTransparency = 1 }
						)
						:Play()
				end)
			end
			ColorPicker.Instance.BackgroundTransparency = value
			services.TweenService
				:Create(
					ColorPicker.PopupInstance.Container.TransparencySlider.Value,
					TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
					{ Size = UDim2.fromScale(1 - (ColorPicker.Config.Transparency or 0), 1) }
				)
				:Play()
			ColorPicker.PopupInstance.Container.Input.Header.Text = "#"
				.. string.format("%x", value * 255)
				.. ColorPicker.Config.CurrentValue:ToHex()
		end,
		Rainbow = function(value)
			if not value then
				Creator:AddThemeObject(
					ColorPicker.PopupInstance.Container.Buttons.Rainbow,
					{ ImageColor3 = "PrimaryText" },
					Library
				)

				services.TweenService
					:Create(
						ColorPicker.PopupInstance.Container.Buttons.Rainbow,
						TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
						{
							ImageTransparency = 0,
						}
					)
					:Play()
				if table.find(rainbowPickers, ColorPicker) then
					table.remove(rainbowPickers, table.find(rainbowPickers, ColorPicker))
				end
			else
				table.insert(rainbowPickers, ColorPicker)
				Creator:AddThemeObject(
					ColorPicker.PopupInstance.Container.Buttons.Rainbow,
					{ ImageColor3 = "Accent" },
					Library
				)
			end
		end,
	})

	ColorPicker.Instance = New("Frame", {
		Name = "ColorDisplay",
		Parent = ParentElement.Instance.ColorDisplay,

		AnchorPoint = Vector2.new(1, 0.5),
		Size = UDim2.fromOffset(18, 18),
		ZIndex = ParentElement.Instance.ZIndex + 1,
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 6),
		}),
		New("TextButton", {
			Name = "Interact",
			Size = UDim2.fromScale(1, 1),
			ZIndex = ParentElement.Instance.ZIndex + 2,
		}),
		New("ImageLabel", {
			BackgroundTransparency = 0.7,
			Size = UDim2.fromScale(1, 1),
			ZIndex = ParentElement.Instance.ZIndex,
			Image = imageparser.GetAsset("TransparencyTexture"),
			ScaleType = Enum.ScaleType.Tile,
			TileSize = UDim2.fromOffset(75, 75),
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, 6),
			}),
		}),
	})

	ColorPicker.LinkDropped = New("BindableEvent", {
		Name = "LinkDropped",
		Parent = ColorPicker.Instance,
	})
	ColorPicker.LinkDropped.Event:Connect(function(value: Color3)
		ColorPicker.Config.CurrentValue = value
	end)

	ColorPicker.PopupInstance = New("TextButton", {
		Name = "COLORPICKER",
		AnchorPoint = Vector2.new(1, 0),
		Parent = Library.Instance.Tooltips.Popups,

		BackgroundTransparency = 0,
		ZIndex = 500,
		ThemeData = {
			BackgroundColor3 = "WindowBackground",
		},
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 4),
		}),
		New("UIStroke", {
			Transparency = 0,
			ThemeData = {
				Color = "ElementBackground",
			},
		}),
		New("Frame", {
			Name = "Background",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, -2, 1, -2),
			ZIndex = 501,
			ThemeData = {
				BackgroundColor3 = "GroupboxBackground",
			},
		}),

		-- Shadows
		New("Frame", {
			Name = "DropShadowHolder",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		}, {
			New("AntumbraShadow", {
				Size = UDim2.fromScale(1.34, 1.34),
				ZIndex = 499,
				ThemeData = {
					ImageColor3 = "Shadow",
				},
			}),
			New("PenumbraShadow", {
				Size = UDim2.fromScale(1.25, 1.25),
				ZIndex = 499,
				ThemeData = {
					ImageColor3 = "Shadow",
				},
			}),
			New("UmbraShadow", {
				Size = UDim2.new(1, 58, 1, 58),
				ZIndex = 499,
				ThemeData = {
					ImageColor3 = "Shadow",
				},
			}),
		}),

		New("Frame", {
			Name = "Container",
			BackgroundTransparency = 1,
			-- i made this with weird offsets and im LAZY to change it
			Position = UDim2.fromOffset(0, 30),
			Size = UDim2.new(1, 0, 1, -30),
		}, {
			New("Frame", {
				Name = "Buttons",
				AnchorPoint = Vector2.new(1, 1),
				BackgroundTransparency = 1,
				Position = UDim2.new(1, -10, 1, -10),
				Size = UDim2.fromOffset(40, 20),
				ZIndex = 501,
			}, {
				New("UIListLayout", {
					Padding = UDim.new(0, 4),
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Right,
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}),
				New("ImageButton", {
					Name = "Link",
					AnchorPoint = Vector2.new(1, 0.5),
					Size = UDim2.fromOffset(18, 18),
					ZIndex = 502,
					ImageTransparency = 0.3,
					Image = imageparser.GetAsset("LinkIcon"),
					ThemeData = {
						ImageColor3 = "PrimaryText",
					},
				}),
				New("ImageButton", {
					Name = "Rainbow",
					AnchorPoint = Vector2.new(1, 0.5),
					Size = UDim2.fromOffset(18, 18),
					ZIndex = 502,
					ImageTransparency = 0.3,
					Image = imageparser.GetAsset("RainbowIcon"),
					ThemeData = {
						ImageColor3 = "PrimaryText",
					},
				}),
			}),

			New("Frame", {
				Name = "Input",
				BackgroundTransparency = 0.65,
				Position = UDim2.new(0, 12, 1, -10),
				Size = UDim2.new(1, -72, 0, 20),
				ClipsDescendants = true,
				ZIndex = 502,

				ThemeData = {
					BackgroundColor3 = "GroupboxBackground",
				},
			}, {
				New("UIPadding", {
					PaddingLeft = UDim.new(0, 8),
					PaddingRight = UDim.new(0, 8),
					PaddingTop = UDim.new(0, 6),
					PaddingBottom = UDim.new(0, 6),
				}),

				New("UIStroke", {
					Transparency = 0.5,
					ThemeData = {
						Color = "Stroke",
					},
				}),

				New("UICorner", {
					CornerRadius = UDim.new(0, 4),
				}),

				New("TextBox", {
					Name = "Header",
					AnchorPoint = Vector2.new(0.5, 0.5),
					AutomaticSize = Enum.AutomaticSize.X,
					ClearTextOnFocus = false,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromOffset(0, 20),
					ZIndex = 503,
					TextEditable = false,
					TextTransparency = 0.2,
					TextYAlignment = Enum.TextYAlignment.Center,
					TextXAlignment = Enum.TextXAlignment.Center,
					ThemeData = {
						TextColor3 = "PrimaryText",
					},
				}),
			}),

			New("ImageButton", {
				Name = "ColorPicker",
				BackgroundTransparency = 0,
				Position = UDim2.fromOffset(12, -15),
				Size = UDim2.fromOffset(245, 190),
				ZIndex = 502,
				Image = imageparser.GetAsset("SaturationMap"),
			}, {
				New("UICorner", {
					CornerRadius = UDim.new(0, 4),
				}),
				New("Frame", {
					Name = "Point",
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 0,
					Size = UDim2.fromOffset(5, 5),
					ZIndex = 503,
				}, {
					New("UICorner", {
						CornerRadius = UDim.new(1, 0),
					}),
					New("UIStroke", {
						Color = Color3.fromRGB(165, 165, 165),
					}),
				}),
			}),

			New("ImageButton", {
				Name = "HueSlider",
				AnchorPoint = Vector2.new(0, 1),
				BackgroundTransparency = 0,
				Position = UDim2.fromOffset(12, 190),
				Size = UDim2.fromOffset(245, 8),
				ZIndex = 502,
				Image = "",
			}, {
				New("UICorner", {
					CornerRadius = UDim.new(1, 0),
				}),
				New("UIPadding", {
					PaddingLeft = UDim.new(0, 4),
					PaddingRight = UDim.new(0, 4),
				}),
				New("UIGradient", {
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
						ColorSequenceKeypoint.new(0.10, Color3.fromRGB(255, 153, 0)),
						ColorSequenceKeypoint.new(0.20, Color3.fromRGB(203, 255, 0)),
						ColorSequenceKeypoint.new(0.30, Color3.fromRGB(50, 255, 0)),
						ColorSequenceKeypoint.new(0.40, Color3.fromRGB(0, 255, 102)),
						ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
						ColorSequenceKeypoint.new(0.60, Color3.fromRGB(0, 101, 255)),
						ColorSequenceKeypoint.new(0.70, Color3.fromRGB(50, 0, 255)),
						ColorSequenceKeypoint.new(0.80, Color3.fromRGB(204, 0, 255)),
						ColorSequenceKeypoint.new(0.90, Color3.fromRGB(255, 0, 153)),
						ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
					}),
				}),
				New("Frame", {
					Name = "TintAdder",
					BackgroundColor3 = Color3.new(),
					BackgroundTransparency = 0.92,
					ZIndex = 503,
					Position = UDim2.fromOffset(-4, 0),
					Size = UDim2.new(1, 8, 1, 0),
				}, {
					New("UICorner", {
						CornerRadius = UDim.new(1, 0),
					}),
				}),
				New("Frame", {
					Name = "Value",
					BackgroundTransparency = 1,
				}, {
					New("Frame", {
						Name = "Knob",
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
						Size = UDim2.fromOffset(6, 6),
						ZIndex = 503,
					}, {
						New("UICorner", {
							CornerRadius = UDim.new(1, 0),
						}),
						New("UIStroke", {
							Color = Color3.new(1, 1, 1),
						}),
					}),
				}),
			}),
			New("ImageButton", {
				Name = "TransparencySlider",
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromOffset(12, 202),
				Size = UDim2.fromOffset(245, 8),
				ZIndex = 502,
				Image = imageparser.GetAsset("TransparencyTexture"),
				ScaleType = Enum.ScaleType.Title,
				TileSize = UDim2.fromOffset(60, 60),
			}, {
				New("UICorner", {
					CornerRadius = UDim.new(1, 0),
				}),
				New("UIPadding", {
					PaddingLeft = UDim.new(0, 4),
					PaddingRight = UDim.new(0, 4),
				}),
				New("Frame", {
					Name = "Color",
					BackgroundTransparency = 0,
					ZIndex = 503,
					Position = UDim2.fromOffset(-4, 0),
					Size = UDim2.new(1, 8, 1, 0),
				}, {
					New("UICorner", {
						CornerRadius = UDim.new(1, 0),
					}),
					New("UIGradient", {
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0.00, 0.00),
							NumberSequenceKeypoint.new(1.00, 1.00),
						}),
						Roation = 180,
					}),
				}),
				New("Frame", {
					Name = "Value",
					BackgroundTransparency = 1,
				}, {
					New("Frame", {
						Name = "Knob",
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 0,
						Size = UDim2.fromOffset(6, 6),
						ZIndex = 503,
					}, {
						New("UICorner", {
							CornerRadius = UDim.new(1, 0),
						}),
					}),
				}),
			}),
		}),
	})

	binder.Apply(Config, ColorPicker.Config)

	Creator:AddSignal(
		ColorPicker.PopupInstance.Container.TransparencySlider:GetPropertyChangedSignal("Visible"),
		function()
			if ColorPicker.PopupInstance.Visible then
				ColorPicker.PopupInstance.Size = UDim2.fromOffset(
					ColorPicker.PopupInstance.Size.X.Offset,
					ColorPicker.PopupInstance.Container.TransparencySlider.Visible and 270 or 258
				)
			end
		end
	)

	local function updPos()
		if
			ColorPicker.Instance.Dropdown.AbsolutePosition.Y
				+ 28
				+ (ColorPicker.PopupInstance.Container.TransparencySlider.Visible and 270 or 258)
			>= services.Camera.ViewportSize.Y
		then
			ColorPicker.PopupInstance.AnchorPoint = Vector2.new(1, 1)
			ColorPicker.PopupInstance.Position = UDim2.fromOffset(
				math.ceil(ColorPicker.Instance.AbsolutePosition.X + 18),
				math.ceil(ColorPicker.Instance.AbsolutePosition.Y) - 5
			)
		else
			ColorPicker.PopupInstance.AnchorPoint = Vector2.new(1, 0)
			ColorPicker.PopupInstance.Position = UDim2.fromOffset(
				math.ceil(ColorPicker.Instance.AbsolutePosition.X + 18),
				math.ceil(ColorPicker.Instance.AbsolutePosition.Y) + 28
			)
		end
	end
	local function close()
		services.TweenService
			:Create(ColorPicker.PopupInstance, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				Size = UDim2.fromOffset(0, 0),
			})
			:Play()
		task.wait(0.4)
		ColorPicker.PopupInstance.Visible = false
	end
	local function open()
		ColorPicker.PopupInstance.Visible = true
		services.TweenService
			:Create(ColorPicker.PopupInstance, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				Size = UDim2.fromOffset(
					270,
					ColorPicker.PopupInstance.Container.TransparencySlider.Visible and 270 or 258
				),
			})
			:Play()
		local connection
		connection = Creator:AddSignal(services.UserInputService.InputBegan, function(i)
			if
				i.UserInputType ~= Enum.UserInputType.MouseButton1
				or utilities:MouseIsOverFrame(ColorPicker.PopupInstance, i.Position)
			then
				connection:Disconnect()
				return
			end
			close()
		end)
	end

	Creator:AddSignal(ColorPicker.Instance:GetPropertyChangedSignal("AbsolutePosition"), close)
	Creator:AddSignal(ColorPicker.Instance:GetPropertyChangedSignal("AbsolutePosition"), updPos)

	close()
	updPos()

	Creator:AddSignal((ColorPicker.Instance.Interact :: TextButton).MouseButton1Click, function()
		if ColorPicker.PopupInstance.Visible then
			close()
		else
			open()
		end
	end)

	local h, s, v = ColorPicker.Config.CurrentValue:ToHSV()

	local mainDragging = false
	local mainHover = false
	Creator:AddSignal(ColorPicker.PopupInstance.Container.ColorPicker.MouseButton1Down, function()
		mainDragging = true
		services.TweenService
			:Create(
				ColorPicker.PopupInstance.Container.ColorPicker.Point,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					Size = UDim2.fromOffset(5, 5),
				}
			)
			:Play()
	end)
	Creator:AddSignal(ColorPicker.PopupInstance.Container.ColorPicker.MouseLeave, function()
		mainHover = false
		if mainDragging then
			return
		end
		services.TweenService
			:Create(
				ColorPicker.PopupInstance.Container.ColorPicker.Point,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					Size = UDim2.fromOffset(7, 7),
				}
			)
			:Play()
	end)
	Creator:AddSignal(ColorPicker.PopupInstance.Container.ColorPicker.MouseEnter, function()
		mainHover = true
		if mainDragging then
			return
		end
		services.TweenService
			:Create(
				ColorPicker.PopupInstance.Container.ColorPicker.Point,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					Size = UDim2.fromOffset(9, 9),
				}
			)
			:Play()
	end)
	Creator:AddSignal(ColorPicker.PopupInstance.Container.ColorPicker.MouseButton1Down, function()
		local Loop
		Loop = services.RunService.RenderStepped:Connect(function()
			if mainDragging then
				s = math.clamp(
					services.Mouse.X - ColorPicker.PopupInstance.Container.ColorPicker.AbsolutePosition.X,
					0,
					ColorPicker.PopupInstance.Container.ColorPicker.AbsoluteSize.X
				) / ColorPicker.PopupInstance.Container.ColorPicker.AbsoluteSize.X
				v = 1
					- (
						math.clamp(
							services.Mouse.Y - ColorPicker.PopupInstance.Container.ColorPicker.AbsolutePosition.Y,
							0,
							ColorPicker.PopupInstance.Container.ColorPicker.AbsoluteSize.Y
						) / ColorPicker.PopupInstance.Container.ColorPicker.AbsoluteSize.Y
					)
				ColorPicker.Config.CurrentValue = Color3.fromHSV(h, s, v)
			else
				Loop:Disconnect()
			end
		end)
	end)

	local sliderDragging = false
	local sliderHover = false
	Creator:AddSignal(ColorPicker.PopupInstance.Container.HueSlider.MouseButton1Down, function()
		sliderDragging = true
		services.TweenService
			:Create(
				ColorPicker.PopupInstance.Container.HueSlider.Knob.Value,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					Size = UDim2.fromOffset(4, 4),
				}
			)
			:Play()
	end)
	Creator:AddSignal(ColorPicker.PopupInstance.Container.HueSlider.MouseLeave, function()
		sliderHover = false
		if sliderDragging then
			return
		end
		services.TweenService
			:Create(
				ColorPicker.PopupInstance.Container.HueSlider.Knob.Value,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					Size = UDim2.fromOffset(6, 6),
				}
			)
			:Play()
	end)
	Creator:AddSignal(ColorPicker.PopupInstance.Container.HueSlider.MouseEnter, function()
		sliderHover = true
		if sliderDragging then
			return
		end
		services.TweenService
			:Create(
				ColorPicker.PopupInstance.Container.HueSlider.Knob.Value,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					Size = UDim2.fromOffset(8, 8),
				}
			)
			:Play()
	end)
	Creator:AddSignal(ColorPicker.PopupInstance.Container.HueSlider.MouseButton1Down, function()
		local Loop
		Loop = services.RunService.RenderStepped:Connect(function()
			if sliderDragging then
				h = math.clamp(
					services.Mouse.X - ColorPicker.PopupInstance.Container.HueSlider.AbsolutePosition.X,
					0,
					ColorPicker.PopupInstance.Container.HueSlider.AbsoluteSize.X
				) / ColorPicker.PopupInstance.Container.HueSlider.AbsoluteSize.X
				ColorPicker.Config.CurrentValue = Color3.fromHSV(h, s, v)
			else
				Loop:Disconnect()
			end
		end)
	end)

	local alphaDragging = false
	local alphaHover = false
	Creator:AddSignal(ColorPicker.PopupInstance.Container.TransparencySlider.MouseButton1Down, function()
		alphaDragging = true
		services.TweenService
			:Create(
				ColorPicker.PopupInstance.Container.TransparencySlider.Knob.Value,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					Size = UDim2.fromOffset(4, 4),
				}
			)
			:Play()
	end)
	Creator:AddSignal(ColorPicker.PopupInstance.Container.TransparencySlider.MouseLeave, function()
		alphaHover = false
		if alphaDragging then
			return
		end
		services.TweenService
			:Create(
				ColorPicker.PopupInstance.Container.TransparencySlider.Knob.Value,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					Size = UDim2.fromOffset(6, 6),
				}
			)
			:Play()
	end)
	Creator:AddSignal(ColorPicker.PopupInstance.Container.TransparencySlider.MouseEnter, function()
		alphaHover = true
		if alphaDragging then
			return
		end
		services.TweenService
			:Create(
				ColorPicker.PopupInstance.Container.TransparencySlider.Knob.Value,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					Size = UDim2.fromOffset(8, 8),
				}
			)
			:Play()
	end)
	Creator:AddSignal(ColorPicker.PopupInstance.Container.TransparencySlider.MouseButton1Down, function()
		local Loop
		Loop = services.RunService.RenderStepped:Connect(function()
			if alphaDragging then
				if not ColorPicker.Config.Transparency then
					return
				end
				ColorPicker.Config.Transparency = 1
					- (
						math.clamp(
							services.Mouse.X - ColorPicker.PopupInstance.Container.TransparencySlider.AbsolutePosition.X,
							0,
							ColorPicker.PopupInstance.Container.TransparencySlider.AbsoluteSize.X
						) / ColorPicker.PopupInstance.Container.ransparencySlider.AbsoluteSize.X
					)
			else
				Loop:Disconnect()
			end
		end)
	end)

	local releasesignal = Creator:AddSignal(services.UserInputService.InputEnded, function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			if mainDragging then
				services.TweenService
					:Create(
						ColorPicker.PopupInstance.Container.ColorPicker.Point,
						TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
						{
							Size = mainHover and UDim2.fromOffset(10, 10) or UDim2.fromOffset(7, 7),
						}
					)
					:Play()
			end
			if sliderDragging then
				services.TweenService
					:Create(
						ColorPicker.PopupInstance.Container.HueSlider.Value.Knob,
						TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
						{
							Size = sliderHover and UDim2.fromOffset(8, 8) or UDim2.fromOffset(6, 6),
						}
					)
					:Play()
			end
			if alphaDragging then
				services.TweenService
					:Create(
						ColorPicker.PopupInstance.Container.TransparencySlider.Value.Knob,
						TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
						{
							Size = alphaHover and UDim2.fromOffset(8, 8) or UDim2.fromOffset(6, 6),
						}
					)
					:Play()
			end
			mainDragging = false
			sliderDragging = false
			alphaDragging = false
		end
	end)

	Creator:AddSignal(ColorPicker.PopupInstance.Container.Buttons.Rainbow.MouseEnter, function()
		if ColorPicker.Config.Rainbow then
			return
		end
		services.TweenService
			:Create(
				ColorPicker.PopupInstance.Container.Buttons.Rainbow,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					ImageTransparency = 0,
				}
			)
			:Play()
	end)
	Creator:AddSignal(ColorPicker.PopupInstance.Container.Buttons.Rainbow.MouseLeave, function()
		if ColorPicker.Config.Rainbow then
			return
		end
		services.TweenService
			:Create(
				ColorPicker.PopupInstance.Container.Buttons.Rainbow,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					ImageTransparency = 0.3,
				}
			)
			:Play()
	end)
	Creator:AddSignal(ColorPicker.PopupInstance.Container.Buttons.Rainbow.MouseButton1Click, function()
		ColorPicker.Config.Rainbow = not ColorPicker.Config.Rainbow
	end)

	-- link dragging logic (hover logic color)
	Creator:AddSignal(ColorPicker.PopupInstance.Container.Buttons.Link.MouseEnter, function()
		services.TweenService
			:Create(
				ColorPicker.PopupInstance.Container.Buttons.Link,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					ImageTransparency = 0,
				}
			)
			:Play()
	end)
	Creator:AddSignal(ColorPicker.PopupInstance.Container.Buttons.Link.MouseLeave, function()
		services.TweenService
			:Create(
				ColorPicker.PopupInstance.Container.Buttons.Link,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					ImageTransparency = 0.3,
				}
			)
			:Play()
	end)

	table.insert(linkPickers, ColorPicker)

	local linkDragging = false
	local dragOverlay = nil
	local dragPositionConnection = nil
	local function stopLinkDrag(dropPosition: Vector2)
		if not linkDragging then
			return
		end

		linkDragging = false
		if dragPositionConnection then
			dragPositionConnection:Disconnect()
			dragPositionConnection = nil
		end
		if dragOverlay then
			dragOverlay:Destroy()
			dragOverlay = nil
		end

		local dropTarget = nil
		local dropTargetZIndex = -1
		for _, picker in ipairs(linkPickers) do
			if
				picker ~= ColorPicker
				and picker.Instance.Parent
				and picker.Instance.Visible
				and utilities:MouseIsOverFrame(picker.Instance, dropPosition)
				and picker.Instance.ZIndex >= dropTargetZIndex
			then
				dropTarget = picker
				dropTargetZIndex = picker.Instance.ZIndex
			end
		end

		if dropTarget then
			dropTarget.LinkDropped:Fire(ColorPicker.Config.CurrentValue)
		end
	end

	Creator:AddSignal(ColorPicker.PopupInstance.Container.Buttons.Link.MouseButton1Down, function()
		if linkDragging then
			return
		end

		linkDragging = true
		dragOverlay = New("Frame", {
			Name = "ColorPickerLinkDrag",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(services.Mouse.X, services.Mouse.Y),
			Size = UDim2.fromOffset(22, 22),
			ZIndex = 1000,
			Parent = Library.Instance.Tooltips.Popups,
		}, {
			New("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Image = imageparser.GetAsset("LinkIcon"),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(14, 14),
				ZIndex = 1001,
				ThemeData = {
					ImageColor3 = "PrimaryText",
				},
			}),
		})
		dragPositionConnection = services.RunService.RenderStepped:Connect(function()
			if dragOverlay then
				services.TweenService
					:Create(dragOverlay, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
						Position = UDim2.fromOffset(services.Mouse.X, services.Mouse.Y),
					})
					:Play()
			end
		end)
	end)

	local linkReleaseConnection = Creator:AddSignal(services.UserInputService.InputEnded, function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			stopLinkDrag(Vector2.new(services.Mouse.X, services.Mouse.Y))
		end
	end)

	local zindexupd = Creator:AddSignal(Library.MainWindow.Instance:GetPropertyChangedSignal("ZIndex"), function()
		-- updating ZIndex cus fuck you roblox Shadows don't work on Sibling ZIndex. fuck u fuck u fuck u roblox
		ColorPicker.Instance.ZIndex = ParentElement.Instance.ZIndex + 1
		ColorPicker.Instance.Interact.ZIndex = ParentElement.Instance.ZIndex + 2
		ColorPicker.Instance.ImageLabel.ZIndex = ParentElement.Instance.ZIndex + 1
	end)

	function ColorPicker:Destroy()
		ColorPicker.Instance:Destroy()
		ColorPicker.PopupInstance:Destroy()
		zindexupd:Disconnect()
		releasesignal:Disconnect()
		linkReleaseConnection:Disconnect()
		if dragPositionConnection then
			dragPositionConnection:Disconnect()
			dragPositionConnection = nil
		end
		if dragOverlay then
			dragOverlay:Destroy()
			dragOverlay = nil
		end
		local pickerIndex = table.find(rainbowPickers, ColorPicker)
		if pickerIndex then
			table.remove(rainbowPickers, pickerIndex)
		end
		for index, picker in ipairs(linkPickers) do
			if picker == ColorPicker then
				table.remove(linkPickers, index)
				break
			end
		end
		ParentElement:_UpdatePositions()
		ColorPicker = nil
	end

	ParentElement:_UpdatePositions()
	table.insert(ParentElement.ColorPickers, ColorPicker)
	return ColorPicker
end
