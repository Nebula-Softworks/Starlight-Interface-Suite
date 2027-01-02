-- lowk not optimised as i dont think creating a input event for every bind made is a good idea. but im LAZY so if you wanna help feel free to do so as long as it isnt ai slop
-- js pull request

local binder = require("@packages/binder")
local KeybindList = require("../Components/KeybindList")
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

		ParentElement = ParentElement,

		Active = false,

		BindChanged = events(),
		ModeChanged = events(),
		ActivatedChanged = events(),

		Config = Config,
	}

	Bind = binder.Wrap(Bind, {}, nil, { "Type", "BindChanged", "ActivatedChanged", "ModeChanged" })
	Bind.Config = binder.Wrap(Bind.Config, {
		CurrentValue = function(value: Enum.KeyCode | Enum.UserInputType)
			Bind.Instance.Text.Text = KeybindMaps[value] or (value and value.Name:lower()) or ""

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
			task.delay(0.1, KeybindList.Update, KeybindList)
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
			task.delay(0.1, KeybindList.Update, KeybindList)
		end,
	})

	Bind.Instance = New("Frame", {
		Name = "Keybind",
		Parent = ParentElement.Instance,

		AnchorPoint = Vector2.new(1, 0.5),
		ZIndex = ParentElement.Instance.ZIndex + 3,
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
			TextEditable = false,
			Size = UDim2.fromScale(1, 1),
			ZIndex = ParentElement.Instance.ZIndex + 4,
			FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.Bold),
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
	Creator:AddSignal(Bind.Instance.MouseLeave, function()
		services.TweenService
			:Create(Bind.Instance.UIStroke, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				Transparency = 0.5,
			})
			:Play()
	end)

	Creator:AddSignal(Bind.Instance.Text:GetPropertyChangedSignal("Text"), function()
		services.TweenService
			:Create(Bind.Instance, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				Size = UDim2.fromOffset(Bind.Instance.Text.TextBounds.X + 29, 18),
			})
			:Play()
	end)
	Bind.Instance.Size = UDim2.fromOffset(Bind.Instance.Text.TextBounds.X + 29, 18)

	Creator:AddSignal(Bind.Instance.Text.Focused, function()
		task.wait()
		isCapturing = true
		Bind.Instance.Text.Text = "Picking..."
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

			local opensMenu = input.UserInputType == Enum.UserInputType.MouseButton2
				and utilities:MouseIsOverFrame(Bind.Instance, Vector2.new(input.Position.X, input.Position.Y))
			if processed and not opensMenu then
				return
			end

			if opensMenu then
				local menu = New("Frame", {
					Name = "KeybindMenu",
					Parent = Library.Instance.Tooltips.Popups,

					BackgroundTransparency = 1,

					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.fromOffset(
						Bind.Instance.AbsolutePosition.X + 40,
						Bind.Instance.AbsolutePosition.Y + 25
					),
					Size = UDim2.fromOffset(65, 90),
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
						Name = "Remove",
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

				local connection
				local connection2
				local function closeMenu()
					if connection then
						connection:Disconnect()
					end
					if connection2 then
						connection2:Disconnect()
					end
					menu:Destroy()
				end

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
						Creator:AddSignal(btn.MouseButton1Click, function()
							Bind.Config.CurrentValue = nil
							closeMenu()
						end)
					else
						services.TweenService
							:Create(btn, TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
								TextTransparency = btn.Name == Bind.Config.Mode and 0 or 0.35,
							})
							:Play()
						Creator:AddSignal(btn.MouseButton1Click, function()
							Bind.Config.Mode = Enums.KeybindTypes[btn.Name]
							closeMenu()
						end)
					end
				end

				connection = Creator:AddSignal(services.UserInputService.InputBegan, function(prop)
					if
						prop.UserInputType == Enum.UserInputType.MouseButton1
						and not utilities:MouseIsOverFrame(menu, Vector2.new(prop.Position.X, prop.Position.Y))
					then
						closeMenu()
					end
				end)
				connection2 = Creator:AddSignal(Bind.Instance:GetPropertyChangedSignal("AbsolutePosition"), function()
					closeMenu()
				end)
				return
			end

			if Bind.Config.Mode == Enums.KeybindTypes.Never or Bind.Config.Mode == Enums.KeybindTypes.Always then
				return
			end
			if not ParentElement.Config.CurrentValue then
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
				KeybindList:Update()
				if ParentElement.Type == "Toggle" then
					ParentElement.OnChecked:Fire(Bind.Active)
				end

				local connection
				connection = Creator:AddSignal(input.Changed, function(prop)
					if prop == "UserInputState" then
						connection:Disconnect()
						Bind.Active = false

						Bind.ActivatedChanged:Fire(Bind.Active)
						KeybindList:Update()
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
				KeybindList:Update()
				if ParentElement.Type == "Toggle" then
					ParentElement.OnChecked:Fire(Bind.Active)
				end
				return
			end
		end
	)

	local zindexupd = Creator:AddSignal(ParentElement.Instance:GetPropertyChangedSignal("ZIndex"), function()
		-- updating ZIndex cus fuck you roblox Shadows don't work on Sibling ZIndex. fuck u fuck u fuck u roblox
		Bind.Instance.ZIndex = ParentElement.Instance.ZIndex + 3
		Bind.Instance.Text.ZIndex = ParentElement.Instance.ZIndex + 4
	end)

	function Bind:Destroy()
		Bind.Instance:Destroy()
		zindexupd:Disconnect()
		KeybindList:RemoveInput(Bind)
		mainconnection:Disconnect()
		ParentElement:UpdatePositions()
		Bind = nil
	end

	KeybindList:AddInput(Bind)

	table.insert(ParentElement.InputBinds, Bind)
	ParentElement:UpdatePositions()
	return Bind
end
