local Creator = require("../../Utilities/Creator")
local binder = require("@packages/binder")
local ElementContainer = require("./")

return function(
	ModalConfig: {
		Title: string,
		Content: string?,
		AllowBackgroundExit: boolean?,
		Actions: {
			Primary: {
				Name: string,
				Callback: (() -> nil)?,
			},
			Danger: {
				Name: string,
				Callback: (() -> nil)?,
			},
			[any]: {
				Name: string,
				Callback: (() -> nil)?,
			},
		},
	},
	holder,
	Library
)
	local New = function(Class, Properties, Children)
		return Creator:New(Class, Properties, Children, Library)
	end

	local Modal = setmetatable({
		Type = "Modal",

		ElementContainer = nil,
		Elements = {},

		Config = ModalConfig,
		Library = Library,
	}, ElementContainer)

	Modal = binder.Wrap(Modal, {}, nil, {
		"Type",
	})
	Modal.Config = binder.Wrap(Modal.Config, {
		Title = function(value)
			Modal.Instance.Name = "MODAL_" .. value
			Modal.Instance.Title.Text = value
		end,
		Content = function(value)
			Modal.Instance.Content.Text = value

			Modal.Instance.Content.Size = UDim2.new(1, 0, 0, math.huge)
			Modal.Instance.Size = UDim2.fromOffset(
				300,
				Modal.Instance.Content.TextBounds.Y
					+ (Modal.Instance.Content.TextBounds.Y > 0 and 8 or 0)
					+ (#ModalConfig.Actions < 1 and 45 or 90)
					+ Modal.Instance.Elements.AbsoluteSize.Y
			)
			Modal.Instance.Content.Size = UDim2.new(1, 0, 1, -66)
		end,
	})

	Modal.Instance = New("Frame", {
		Name = "MODAL_" .. Modal.Config.Title,
		Parent = holder,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(300, 90),
		ZIndex = holder.ZIndex + 2,
		ThemeData = {
			BackgroundColor3 = "WindowBackground",
		},
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 6),
		}),
		New("UIStroke", {
			Transparency = 0.77,
			Thickness = 1.5,
			ThemeData = {
				Color = "Stroke",
			},
		}),
		New("UIPadding", {
			PaddingBottom = UDim.new(0, 12),
			PaddingTop = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
			PaddingLeft = UDim.new(0, 12),
		}),

		-- Shadows
		New("Frame", {
			Name = "DropShadowHolder",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		}, {
			New("AntumbraShadow", {
				Size = UDim2.fromScale(1.34, 1.34),
				ZIndex = holder.ZIndex + 1,
				ThemeData = {
					ImageColor3 = "Shadow",
				},
			}),
			New("PenumbraShadow", {
				Size = UDim2.fromScale(1.25, 1.25),
				ZIndex = holder.ZIndex + 1,
				ThemeData = {
					ImageColor3 = "Shadow",
				},
			}),
			New("UmbraShadow", {
				Size = UDim2.new(1, 58, 1, 58),
				ZIndex = holder.ZIndex + 1,
				ThemeData = {
					ImageColor3 = "Shadow",
				},
			}),
		}),

		New("TextLabel", {
			Name = "Title",
			Size = UDim2.new(1, 0, 0, 18),
			ZIndex = holder.ZIndex + 3,
			Text = Modal.Config.Title,
			TextSize = 14,
			TextTransparency = 0.12,
			TextYAlignment = Enum.TextYAlignment.Top,
			ThemeData = {
				TextColor3 = "Header",
			},
		}, {
			New("UIPadding", {
				PaddingTop = UDim.new(0, 3),
				PaddingRight = UDim.new(0, 4),
				PaddingLeft = UDim.new(0, 4),
			}),
		}),

		New("TextLabel", {
			Name = "Content",
			Position = UDim2.fromOffset(0, 26),
			Size = UDim2.new(1, 0, 1, -66),
			ZIndex = holder.ZIndex + 3,
			Text = Modal.Config.Content,
			FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.Medium),
			TextSize = 14,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextWrapped = true,
			ThemeData = {
				TextColor3 = "PrimaryText",
			},
		}, {
			New("UIPadding", {
				PaddingRight = UDim.new(0, 4),
				PaddingLeft = UDim.new(0, 4),
			}),
		}),

		New("Frame", {
			Name = "Actions",
			AnchorPoint = Vector2.new(0, 1),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, 40),
			ZIndex = holder.ZIndex + 2,
		}, {
			New("UIListLayout", {
				Padding = UDim.new(0, 6),
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalFlex = Enum.UIFlexAlignment.Fill,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}),
			New("UIPadding", {
				PaddingRight = UDim.new(0, 4),
				PaddingLeft = UDim.new(0, 4),
			}),
		}),

		New("ScrollingFrame", {
			Name = "Elements",
			AnchorPoint = Vector2.new(0, 1),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 0, 1, -45),
			Size = UDim2.fromScale(1, 0),
			ZIndex = holder.ZIndex + 2,
		}, {
			New("UIListLayout", {
				Padding = UDim.new(0, 5),
				HorizontalFlex = Enum.UIFlexAlignment.Fill,
			}),
			New("UIPadding", {
				PaddingLeft = UDim.new(0, 6),
				PaddingRight = UDim.new(0, 1),
				PaddingTop = UDim.new(0, 6),
			}),
		}),
	})

	local zindexupd = Creator:AddSignal(holder:GetPropertyChangedSignal("ZIndex"), function()
		-- updating ZIndex cus fuck you roblox Shadows don't work on Sibling ZIndex. fuck u fuck u fuck u roblox
		Modal.Instance.ZIndex = holder.ZIndex + 2
		Modal.Instance.DropShadowHolder.AntumbraShadow.ZIndex = holder.ZIndex + 1
		Modal.Instance.DropShadowHolder.PenumbraShadow.ZIndex = holder.ZIndex + 1
		Modal.Instance.DropShadowHolder.UmbraShadow.ZIndex = holder.ZIndex + 1
		Modal.Instance.Title.ZIndex = holder.ZIndex + 3
		Modal.Instance.Content.ZIndex = holder.ZIndex + 3
		Modal.Instance.Actions.ZIndex = holder.ZIndex + 2
		for _, button in pairs(Modal.Instance.Actions:GetChildren()) do
			button.ZIndex = holder.ZIndex + 4
			button.Backdrop.ZIndex = holder.ZIndex + 3
			button.Header.ZIndex = holder.ZIndex + 4
		end
	end)

	function Modal:Destroy()
		Modal.Instance:Destroy()
		Modal = nil
		zindexupd:Disconnect()
	end

	local backgroundclick
	backgroundclick = Creator.AddSignal(holder.MouseButton1Click, function()
		if Modal.Config.AllowBackgroundExit then
			Modal:Destroy()
			backgroundclick:Disconnect()
		end
	end)

	for class, button in pairs(Modal.Config.Actions) do
		local btn
		if class == "Primary" then
			btn = New("TextButton", {
				Name = "Primary",
				Parent = Modal.Instance.Actions,
				LayoutOrder = -1,
				Size = UDim2.fromOffset(0, 34),
				ZIndex = holder.ZIndex + 4,
			}, {
				New("Frame", {
					Name = "Backdrop",
					BackgroundTransparency = 0.2,
					Size = UDim2.fromScale(1, 1),
					ZIndex = holder.ZIndex + 3,
					ThemeData = {
						BackgroundColor3 = "Accent",
					},
				}, {
					New("UICorner", {
						CornerRadius = UDim.new(0, 4),
					}),
					New("UIStroke", {
						ThemeData = {
							Color = "Accent",
						},
					}),
				}),
				New("TextLabel", {
					Name = "Header",
					Size = UDim2.fromScale(1, 1),
					ZIndex = holder.ZIndex + 4,
					TextSize = 14,
					TextXAlignment = Enum.TextXAlignment.Center,
					Text = button.Name,
					ThemeData = {
						TextColor3 = "Header",
					},
				}),
			})
		elseif class == "Danger" then
			btn = New("TextButton", {
				Name = "Danger",
				Parent = Modal.Instance.Actions,
				LayoutOrder = 1,
				Size = UDim2.fromOffset(0, 34),
				ZIndex = holder.ZIndex + 4,
			}, {
				New("Frame", {
					Name = "Backdrop",
					BackgroundTransparency = 0.2,
					Size = UDim2.fromScale(1, 1),
					ZIndex = holder.ZIndex + 3,
					ThemeData = {
						BackgroundColor3 = "Bad",
					},
				}, {
					New("UICorner", {
						CornerRadius = UDim.new(0, 4),
					}),
					New("UIStroke", {
						ThemeData = {
							Color = "Bad",
						},
					}),
				}),
				New("TextLabel", {
					Name = "Header",
					Size = UDim2.fromScale(1, 1),
					ZIndex = holder.ZIndex + 4,
					TextSize = 14,
					TextXAlignment = Enum.TextXAlignment.Center,
					Text = button.Name,
					ThemeData = {
						TextColor3 = "Header",
					},
				}),
			})
		else
			btn = New("TextButton", {
				Name = "Secondary",
				Parent = Modal.Instance.Actions,
				LayoutOrder = 0,
				Size = UDim2.fromOffset(0, 34),
				ZIndex = holder.ZIndex + 4,
			}, {
				New("Frame", {
					Name = "Backdrop",
					BackgroundTransparency = 0.2,
					Size = UDim2.fromScale(1, 1),
					ZIndex = holder.ZIndex + 3,
					ThemeData = {
						BackgroundColor3 = "ElementBackground",
					},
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
				}),
				New("TextLabel", {
					Name = "Header",
					Size = UDim2.fromScale(1, 1),
					ZIndex = holder.ZIndex + 4,
					TextSize = 14,
					TextXAlignment = Enum.TextXAlignment.Center,
					Text = button.Name,
					ThemeData = {
						TextColor3 = "PrimaryText",
					},
				}),
			})
		end

		Creator.AddSignal((btn :: TextButton).MouseButton1Click, function()
			button.Callback()
			Modal.Destroy()
		end)
	end

	if #Modal.Config.Actions < 1 then
		Modal.Instance.Elements.Position = UDim2.fromScale(0, 1)
	end

	Modal.ElementContainer = Modal.Instance.Elements
	Creator:AddSignal(Modal.Instance.Elements:GetPropertyChangedSignal("AbsoluteSize"), function()
		Modal.Instance.Size = UDim2.fromOffset(
			300,
			Modal.Instance.Content.TextBounds.Y
				+ (Modal.Instance.Content.TextBounds.Y > 0 and 8 or 0)
				+ (#ModalConfig.Actions < 1 and 45 or 90)
				+ Modal.Instance.Elements.AbsoluteSize.Y
		)
	end)

	local function updAutoSize()
		if Modal.Instance.Elements.UIListLayout.AbsoluteContentSize + 8 < 450 then
			Modal.Instance.Elements.AutomaticSize = Enum.AutomaticSize.Y
			Modal.Instance.Elements.Size = UDim2.fromScale(1, 0)
		else
			Modal.Instance.Elements.AutomaticSize = Enum.AutomaticSize.None
			Modal.Instance.Elements.Size = UDim2.new(1, 0, 0, 45)
		end
	end
	Creator:AddSignal(Modal.Instance.Elements.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"), updAutoSize)
	updAutoSize()

	return Modal
end
