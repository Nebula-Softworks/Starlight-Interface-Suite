local binder = require("@packages/binder")
local services = require("../Utilities/Services")
local Creator = require("../Utilities/Creator")
local utilities = require("../Utilities")
local Tab = require("./Tab")
local Modal = require("./ElementContainer/Modal")

return function(
	Config: {
		Title: string,
		Subtitle: string,
		Tags: {
			[any]: {
				Title: string,
				Color: Color3,
			},
		},
		Footer: string,

		Icon: string | number,

		Discord: {
			Enabled: boolean,
			Invite: string,
			RememberJoins: boolean,
		},

		Theme: string | {
			[any]: Color3,
		},
	},
	Library
)
	if Config.Icon == nil then
		Config.Icon = 112910337033330
	end
	local Size = UDim2.fromOffset(560, 750)
	local Window = {
		Type = "MainWindow",

		Instance = nil,
		Tabs = {},
		CurrentSize = Size,
		CurrentPosition = UDim2.fromOffset(
			services.Camera.ViewportSize.X / 2 - Size.X.Offset / 2,
			services.Camera.ViewportSize.Y / 2 - Size.Y.Offset / 2
		),

		Minimized = false,
		IsBypassLibraryMinimized = false,

		Config = Config,
	}
	Window = binder.Wrap(Window, {}, nil, {
		"Type",
	})

	-- this exists cus I am so fucking tired of passing Library into the Creator function. Fuck you cyclic module dependency errors
	local New = function(Class, Properties, Children)
		return Creator:New(Class, Properties, Children, Library)
	end

	local WindowInstance = New("Frame", {
		Name = "MainWindow",
		Parent = Library.Instance,
		Size = Size,
		Position = Window.CurrentPosition,
		LayoutOrder = #Library.Windows,
		ZIndex = 0,
		ThemeData = {
			BackgroundColor3 = "WindowBackground",
		},
	}, {

		New("UICorner", {
			CornerRadius = UDim.new(0, 10),
		}),
		New("UIStroke", {
			Color = Color3.new(1, 1, 1),
			Thickness = 2,
			Transparency = 0.78,
		}, {
			New("UIGradient", {
				Rotation = 0,
				ThemeData = {
					"Accent",
					"WindowBackground",
				},
			}),
		}),

		-- Shadows
		New("Frame", {
			Name = "DropShadowHolder",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		}, {
			New("AntumbraShadow", {
				Size = UDim2.fromScale(1.34, 1.34),
				ZIndex = -1,
				ThemeData = {
					ImageColor3 = "Shadow",
				},
			}),
			New("PenumbraShadow", {
				Size = UDim2.fromScale(1.25, 1.25),
				ZIndex = -1,
				ThemeData = {
					ImageColor3 = "Shadow",
				},
			}),
			New("UmbraShadow", {
				Size = UDim2.new(1, 58, 1, 58),
				ZIndex = -1,
				ThemeData = {
					ImageColor3 = "Shadow",
				},
			}),
		}),

		-- Footer/Status Bar
		New("Frame", {
			Name = "Footer",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, 28),
			ZIndex = 1,
			ThemeData = {
				BackgroundColor3 = "GroupboxBackground",
			},
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, 10),
			}),
			New("Frame", {
				Name = "CornerRepair",
				Size = UDim2.fromScale(1, 0.5),
				ZIndex = 1,
				ThemeData = {
					BackgroundColor3 = "GroupboxBackground",
				},
			}),
			New("Frame", {
				Name = "UIStroke",
				BackgroundTransparency = 0.1,
				Size = UDim2.new(1, 0, 0, 1),
				ZIndex = 1,
				ThemeData = {
					BackgroundColor3 = "FooterStroke",
				},
			}),

			New("TextLabel", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.fromScale(1, 1),
				ZIndex = 1,
				FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.Medium),
				Text = Config.Footer,
				TextTransparency = 0.5,
				TextXAlignment = Enum.TextXAlignment.Center,
				ThemeData = {
					TextColor3 = "PrimaryText",
				},
			}),
			-- Will Add Status Indicators for Offline/Online etc. When Starlight Servers come and those become required
		}),

		-- Topbar
		New("Frame", {
			Name = "Topbar",
			Active = true,
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(14, 11),
			Size = UDim2.new(1, -28, 0, 28),
			ZIndex = 1,
		}, {
			New("Folder", {
				Name = "LeftSide",
			}, {
				New("UIListLayout", {
					Padding = UDim.new(0, 6),
					FillDirection = Enum.FillDirection.Horizontal,
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}),

				New("TextLabel", {
					Name = "Title",
					AutomaticSize = Enum.AutomaticSize.X,
					LayoutOrder = -1,
					Size = UDim2.fromOffset(0, 21),
					ZIndex = 1,
					Text = Config.Title,
					TextSize = 14,
					TextTransparency = 0.12,
					TextYAlignment = Enum.TextYAlignment.Top,
					ThemeData = {
						TextColor3 = "Header",
					},
				}, {
					New("UIPadding", {
						PaddingLeft = UDim.new(0, 4),
						PaddingRight = UDim.new(0, 4),
						PaddingTop = UDim.new(0, 3),
					}),
				}),

				-- tags created in Window:CreateTag
			}),
			New("Folder", {
				Name = "RightSide",
			}, {
				New("UIListLayout", {
					Padding = UDim.new(0, 6),
					FillDirection = Enum.FillDirection.Horizontal,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					HorizontalAlignment = Enum.HorizontalAlignment.Right,
				}),

				New("TextLabel", {
					Name = "Subtitle",
					AutomaticSize = Enum.AutomaticSize.X,
					Size = UDim2.fromOffset(0, 21),
					ZIndex = 1,
					Text = Config.Subtitle,
					TextSize = 12,
					TextTransparency = 0.12,
					TextYAlignment = Enum.TextYAlignment.Top,
					TextXAlignment = Enum.TextXAlignment.Right,
					ThemeData = {
						TextColor3 = "SecondaryText",
					},
				}, {
					New("UIPadding", {
						PaddingLeft = UDim.new(0, 4),
						PaddingRight = UDim.new(0, 4),
						PaddingTop = UDim.new(0, 3),
					}),
				}),
			}),
		}),

		-- Tabbar
		New("Frame", {
			Name = "TabBar",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(18, 48),
			Size = UDim2.new(1, -28, 0, 28),
			ZIndex = 1,
		}, {
			New("Folder", {
				Name = "Tabs",
			}, {
				New("UIListLayout", {
					Padding = UDim.new(0, 6),
					FillDirection = Enum.FillDirection.Horizontal,
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}),
			}),
			New("Frame", {
				Name = "ActiveIndicator",
				BackgroundTransparency = 0.8,
				Position = UDim2.fromOffset(0, 1),
				Size = UDim2.fromOffset(0, 26),
				Visible = false,
				ZIndex = 1,
				ThemeData = {
					BackgroundColor3 = "Accent",
				},
			}, {
				New("UICorner", {
					CornerRadius = UDim.new(0.25, 0),
				}),
				New("UIPadding", {
					PaddingBottom = UDim.new(0, 3),
					PaddingTop = UDim.new(0, 3),
					PaddingLeft = UDim.new(0, 6),
					PaddingRight = UDim.new(0, 6),
				}),
				New("UIStroke", {
					Thickness = 2,
					Transparency = 0.78,
					ThemeData = {
						Color = "Accent",
					},
				}),
			}),
		}),

		-- Content
		New("Frame", {
			Name = "Content",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(17, 85),
			Size = UDim2.new(1, -34, 1, -120),
			ZIndex = 1,
			ClipsDescendants = true,
		}, {
			New("UIPageLayout", {
				Circular = false,
				EasingStyle = Enum.EasingStyle.Exponential,
				TweenTime = 0.2,
			}),
		}),

		-- Modals
		New("TextButton", {
			Name = "ModalHolder",
			BackgroundTransparency = 0.25,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 10,
			Visible = false,
			ClipsDescendants = true,
			ThemeData = {
				BackgroundColor3 = "GroupboxBackground",
			},
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, 10),
			}),
		}),
	})
	Window.Instance = WindowInstance

	function Window:CreateTag(Text: string, Color: Color3)
		return New("Frame", {
			Name = "Tag",
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = Color,
			BackgroundTransparency = 0.8,
			Parent = WindowInstance.Topbar.LeftSide,
			Size = UDim2.fromOffset(0, 20),
			ZIndex = WindowInstance.ZIndex + 1,
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(1, 0),
			}),
			New("UIPadding", {
				PaddingBottom = UDim.new(0, 3),
				PaddingTop = UDim.new(0, 3),
				PaddingLeft = UDim.new(0, 6),
				PaddingRight = UDim.new(0, 6),
			}),
			New("UIStroke", {
				Color = Color,
				Transparency = 0.5,
			}),
			New("TextLabel", {
				AnchorPoint = Vector2.new(0, 0.5),
				AutomaticSize = Enum.AutomaticSize.X,
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.fromScale(0, 1),
				ZIndex = WindowInstance.ZIndex + 1,
				Text = Text,
				TextColor3 = Color,
				TextTransparency = 0.1,
				TextXAlignment = Enum.TextXAlignment.Center,
			}, {
				New("UIPadding", {
					PaddingLeft = UDim.new(0, 4),
					PaddingRight = UDim.new(0, 6),
				}),
			}),
		})
	end
	for _, Tag in pairs(Config.Tags or {}) do
		Window:CreateTag(Tag.Title, Tag.Color)
	end

	utilities:MakeDraggable(WindowInstance.Topbar, WindowInstance)

	local debounce = false
	function Window:Toggle()
		if debounce then
			return
		end
		if not Window.Minimized then
			Window.Minimized = true
			debounce = true
			utilities:Hide(WindowInstance)
			task.wait(0.5)
			debounce = false
		else
			Window.Minimized = false
			debounce = true
			utilities:Unhide(WindowInstance)
			task.wait(0.5)
			debounce = false
		end
	end

	Window.TabModule = Tab.Init(Window, Library)
	function Window:CreateTab(Title: string | { [any]: string })
		if typeof(Title) ~= "string" then
			Title = unpack(Title)
		end

		local tab = Tab:New(Title)
		table.insert(Window.Tabs, tab)
		return tab
	end

	function Window:CreateModal(ModalConfig: {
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
	})
		if not ModalConfig.Title or typeof(ModalConfig.Title) ~= "string" then
			return task.spawn(error, "Starlight Interface Suite | Specify a title for the modal!")
		end
		if ModalConfig.Content == nil then
			ModalConfig.Content = ""
		end
		if #ModalConfig.Actions < 1 and not ModalConfig.AllowBackgroundExit then
			ModalConfig.Actions = {
				{
					Name = "Cancel",
					Callback = function() end,
				},
			}
		end

		return Modal(ModalConfig, WindowInstance.ModalHolder, Library)
	end

	Creator:AddSignal(WindowInstance:GetPropertyChangedSignal("ZIndex"), function()
		-- updating ZIndex cus fuck you roblox Shadows don't work on Sibling ZIndex. fuck u fuck u fuck u roblox
		WindowInstance.DropShadowHolder.antumbraShadow.ZIndex = WindowInstance.ZIndex - 1
		WindowInstance.DropShadowHolder.penumbraShadow.ZIndex = WindowInstance.ZIndex - 1
		WindowInstance.DropShadowHolder.umbraShadow.ZIndex = WindowInstance.ZIndex - 1
		WindowInstance.Footer.ZIndex = WindowInstance.ZIndex + 1
		WindowInstance.Footer.CornerRepair.ZIndex = WindowInstance.ZIndex + 1
		WindowInstance.Footer.UIStroke.ZIndex = WindowInstance.ZIndex + 1
		WindowInstance.Footer.TextLabel.ZIndex = WindowInstance.ZIndex + 1
		WindowInstance.Topbar.ZIndex = WindowInstance.ZIndex + 1
		WindowInstance.Topbar.LeftSide.TextLabel.ZIndex = WindowInstance.ZIndex + 1
		WindowInstance.Topbar.RightSide.TextLabel.ZIndex = WindowInstance.ZIndex + 1
		for _, Tag in pairs(WindowInstance.Topbar.LeftSide:GetChildren()) do
			if not Tag:IsA("Frame") then
				continue
			end
			Tag.ZIndex = WindowInstance.ZIndex + 1
			Tag.TextLabel.ZIndex = WindowInstance.ZIndex + 1
		end
		WindowInstance.TabBar.ZIndex = WindowInstance.ZIndex + 1
		WindowInstance.TabBar.ActiveIndicator.ZIndex = WindowInstance.ZIndex + 1
		WindowInstance.Content.ZIndex = WindowInstance.ZIndex + 1
		WindowInstance.ModalHolder.ZIndex = WindowInstance.ZIndex + 10
	end)

	Window.strokeRotation = services.TweenService:Create(
		WindowInstance.UIStroke.UIGradient,
		TweenInfo.new(9, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut, -1, false, 0),
		{ Rotation = 180 }
	)
	if Library.ActiveWindow == nil then
		Library.ActiveWindow = Window
	end

	return Window
end
