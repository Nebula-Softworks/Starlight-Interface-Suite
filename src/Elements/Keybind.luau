-- lowk not optimised as i dont think creating a input event for every bind made is a good idea. but im LAZY so if you wanna help feel free to do so as long as it isnt ai slop
-- js pull request

local binder = require("@packages/binder")
local Components = require("../Components")
local Creator = require("../Utilities/Creator")
local utilities = require("../Utilities")
local events = require("../Utilities/Events")
local Enums = require("../Utilities/Enums")
local services = require("../Utilities/Services")
local KeybindMaps = require("../Utilities/KeybindMaps")

return function(
	Config: {
		CurrentValue: Enum.KeyCode | Enum.UserInputType,
		Mode: Enums.KeybindType,
		-- no callback, set manually via events.

		ConfigFlag: any?,
		IgnoreConfig: boolean?,
	},
	ParentElement,
	Library
)
	if #ParentElement.InputBinds > 0 then
		return
	end

	local New = function(Class, Properties, Children)
		return Creator:New(Class, Properties, Children, Library)
	end

	local Bind = {
		Type = "Bind",

		Active = false,

		BindChanged = events(),
		ModeChanged = events(),
		ActivatedChanged = events(),

		Config = Config,
	}

	Bind = binder.Wrap(Bind, {}, nil, { "Type", "BindChanged", "ActivatedChanged", "ModeChanged" })
	Bind.Config = binder.Wrap(Bind.Config, {
		CurrentValue = function(value: Enum.KeyCode | Enum.UserInputType)
			Bind.Instance.Text.Text = KeybindMaps[value] or ""
			Bind.Instance.Size = UDim2.fromOffset(Bind.Instance.Text.TextBounds.X + 29, 18)

			local hasError = Bind.BindChanged:Fire(value)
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
			Components.KeybindList:Update()
		end,
		Mode = function(value: Enums.KeybindType)
			if not value then
				Bind.Config.Mode = Enums.KeybindTypes.Toggle
				return
			end
			if value == Enums.KeybindTypes.Never then
				Bind.Active = false
				Bind.ActivatedChanged:Fire(false)
				if ParentElement.Type == "Toggle" then
					ParentElement.OnChecked:Fire(false)
				end
			end
			if value == Enums.KeybindTypes.Always then
				Bind.Active = true
				Bind.ActivatedChanged:Fire(true)
				if ParentElement.Type == "Toggle" then
					ParentElement.OnChecked:Fire(ParentElement.Config.CurrentValue)
				end
			end
			if value == Enums.KeybindTypes.Hold then
				Bind.Active = false
				Bind.ActivatedChanged:Fire(false)
			end
			if value == Enums.KeybindTypes.Toggle then
				Bind.Active = false
				Bind.ActivatedChanged:Fire(false)
			end
			Components.KeybindList:Update()
		end,
	})

	Bind.Instance = New("Frame", {
		Name = "Keybind",
		Parent = ParentElement.Instance,

		AnchorPoint = Vector2.new(1, 0.5),
		ZIndex = ParentElement.Instance.ZIndex,
		ThemeData = {
			BackgroundColor3 = "ElementBackground",
		},
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(1, 0),
		}),
		New("UIStroke", {
			Transparency = 0.5,
			ThemeData = {
				Color = "Stroke",
			},
		}),
		New("TextBox", {
			Name = "Text",
			ClearOnTextFocus = true,
			TextEditable = false,
			Size = UDim2.fromScale(1, 1),
			ZIndex = ParentElement.Instance.ZIndex + 1,
			FontFace = Font.new("rbxasset://fonts/families/Inter.json", Enum.FontWeight.Bold),
			PlaceholderText = "None",
			TextSize = 11,
			TextTransparency = 0.2,
			TextXAlignment = Enum.TextXAlignment.Center,
			ThemeData = {
				TextColor3 = "PrimaryText",
				PlaceholderColor3 = "SecondaryText",
			},
		}, {
			New("UIPadding", {
				PaddingBottom = UDim.new(0, 1),
			}),
		}),
	})

	binder.Apply(Config, Bind.Config)
	local isCapturing = false

	Creator:AddSignal(Bind.Instance.MouseEnter, function()
		services.TweenService
			:Create(Bind.Instance.UIStroke, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				Transparency = 0,
			})
			:Play()
	end)
	Creator:AddSignal(Bind.Instance.MouseEnter, function()
		services.TweenService
			:Create(Bind.Instance.UIStroke, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				Transparency = 0.5,
			})
			:Play()
	end)

	Creator:AddSignal(Bind.Instance.Text.Focused, function()
		isCapturing = true
	end)
	Creator:AddSignal(Bind.Instance.Text.FocusLost, function()
		isCapturing = false
	end)

	local mainconnection = Creator:AddSignal(
		services.UserInputService.InputBegan,
		function(input: InputObject, processed)
			if isCapturing then
				-- maybe shift/ctrl modifier support?

				if input.UserInputType == Enum.UserInputType.Keyboard then
					Bind.Config.CurrentValue = input.KeyCode
				else
					Bind.Config.CurrentValue = input.UserInputType
				end

				Bind.Instance.Text:ReleaseFocus()
				return
			end

			if processed then
				return
			end

			if
				input.UserInputType == Enum.UserInputType.MouseButton2
				and utilities:MouseIsOverFrame(Bind.Instance, services.Mouse)
			then
				local menu = New("Frame", {
					Name = "KeybindMenu",
					Parent = Library.Instance.Tooltips.Popups,

					BackgroundTransparency = 1,

					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.fromOffset(
						Bind.Instance.AbsolutePosition.X + 40,
						Bind.Instance.AbsolutePosition.Y + 25
					),
					Size = UDim2.fromOffset(65, 74),
					ZIndex = 500,
					ThemeData = {
						BackgroundColor3 = "ElementBackground",
					},
				}, {
					New("UICorner", {
						CornerRadius = UDim.new(0, 4),
					}),
					New("UIListLayout", {
						Padding = UDim.new(0, 4),
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
					}),
					New("UIPadding", {
						PaddingBottom = UDim.new(0, 8),
						PaddingTop = UDim.new(0, 8),
					}),
					New("UIStroke", {
						Transparency = 1,
						ThemeData = {
							Color = "Stroke",
						},
					}),
					New("TextButton", {
						Name = "Always",
						TextTransparency = 1,
						Size = UDim2.new(1, 0, 0, 12),
						ZIndex = 501,
						Text = "Always",
						ThemeData = {
							TextColor3 = "PrimaryText",
						},
					}),
					New("TextButton", {
						Name = "Toggle",
						TextTransparency = 1,
						Size = UDim2.new(1, 0, 0, 12),
						ZIndex = 501,
						Text = "Toggle",
						ThemeData = {
							TextColor3 = "PrimaryText",
						},
					}),
					New("TextButton", {
						Name = "Hold",
						TextTransparency = 1,
						Size = UDim2.new(1, 0, 0, 12),
						ZIndex = 501,
						Text = "Hold",
						ThemeData = {
							TextColor3 = "PrimaryText",
						},
					}),
					New("TextButton", {
						Name = "Never",
						TextTransparency = 1,
						Size = UDim2.new(1, 0, 0, 12),
						ZIndex = 501,
						Text = "Never",
						ThemeData = {
							TextColor3 = "PrimaryText",
						},
					}),
					New("TextButton", {
						Name = "remove",
						TextTransparency = 1,
						Size = UDim2.new(1, 0, 0, 12),
						ZIndex = 501,
						Text = "Remove",
						ThemeData = {
							TextColor3 = "PrimaryText",
						},
					}),
				})

				services.TweenService
					:Create(menu, TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
						BackgroundTransparency = 0,
					})
					:Play()
				services.TweenService
					:Create(menu.UIStroke, TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
						Transparency = 0.5,
					})
					:Play()

				for _, btn in menu:GetChildren() do
					if not btn:IsA("TextButton") then
						continue
					end

					if btn.Name == "Remove" then
						services.TweenService
							:Create(btn, TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
								TextTransparency = 0,
							})
							:Play()
						Creator:AddSignal(menu:FindFirstChild("Remove").MouseButton1Click, function()
							Bind.Config.CurrentValue = nil
						end)
					else
						services.TweenService
							:Create(btn, TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
								TextTransparency = 0.2,
							})
							:Play()
						Creator:AddSignal(btn.MouseButton1Click, function()
							Bind.Config.Mode = Enums.KeybindTypes[btn.Text]
						end)
					end
				end

				menu[Bind.Config.Mode].TextTransparency = 0

				local connection
				local connection2
				connection = Creator:AddSignal(services.UserInputService.InputBegan, function(prop)
					if prop.UserInputType == Enum.UserInputType.MouseButton1 then
						connection:Disconnect()
						connection2:Disconnect()
						menu:Destroy()
					end
				end)
				connection2 = Creator:AddSignal(Bind.Instance:GetPropertyChangedSignal("AbsolutePosition"), function()
					connection:Disconnect()
					connection2:Disconnect()
					menu:Destroy()
				end)
			end

			if Bind.Config.Mode == Enums.KeybindTypes.Never or Bind.Config.Mode == Enums.KeybindTypes.Always then
				return
			end
			if not Bind.Config.CurrentValue then
				return
			end

			if input.UserInputType == Enum.UserInputType.Keyboard then
				if input.KeyCode ~= Bind.Config.CurrentValue then
					return
				end
			else
				if input.UserInputType ~= Bind.Config.CurrentValue then
					return
				end
			end

			if Bind.Config.Mode == Enums.KeybindTypes.Hold then
				Bind.Active = true
				Bind.ActivatedChanged:Fire(Bind.Active)
				Components.KeybindList:Update()
				if ParentElement.Type == "Toggle" then
					ParentElement.OnChecked:Fire(Bind.Active)
				end

				local connection
				connection = Creator:AddSignal(input.Changed, function(prop)
					if prop == "UserInputState" then
						connection:Disconnect()
						Bind.Active = false

						Bind.ActivatedChanged:Fire(Bind.Active)
						Components.KeybindList:Update()
						if ParentElement.Type == "Toggle" then
							ParentElement.OnChecked:Fire(Bind.Active)
						end
					end
				end)

				return
			end

			if Bind.Config.Mode == Enums.KeybindTypes.Toggle then
				Bind.Active = not Bind.Active
				Bind.ActivatedChanged:Fire(Bind.Active)
				Components.KeybindList:Update()
				if ParentElement.Type == "Toggle" then
					ParentElement.OnChecked:Fire(Bind.Active)
				end
				return
			end
		end
	)

	local zindexupd = Creator:AddSignal(Library.MainWindow.Instance:GetPropertyChangedSignal("ZIndex"), function()
		-- updating ZIndex cus fuck you roblox Shadows don't work on Sibling ZIndex. fuck u fuck u fuck u roblox
		Bind.Instance.ZIndex = ParentElement.Instance.ZIndex
		Bind.Instance.Text.ZIndex = ParentElement.Instance.ZIndex + 1
	end)

	function Bind:Destroy()
		Bind.Instance:Destroy()
		zindexupd:Disconnect()
		Components.KeybindList:RemoveInput(Bind)
		mainconnection:Disconnect()
		ParentElement:_UpdatePositions()
		Bind = nil
	end

	Components.KeybindList:AddInput(Bind)

	ParentElement:_UpdatePositions()
	table.insert(ParentElement.InputBinds, Bind)
	return Bind
end
