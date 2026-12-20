local binder = require("@packages/binder")
local Creator = require("../Utilities/Creator")
local utilities = require("../Utilities")
local services = require("../Utilities/Services")

return function(
	Config: {
		Name: string,
		Range: {
			[any]: number,
		},
		Increment: number?,
		Suffix: string?,
		HideMax: boolean?,
		Snapping: boolean?,
		CurrentValue: number,
		Callback: ((number) -> any?)?,

		ConfigFlag: any?,
		IgnoreConfig: boolean?,
	},
	Container,
	Library
)
	if not Config.CurrentValue then
		Config.CurrentValue = Config.Range[1]
	end

	local New = function(Class, Properties, Children)
		Creator:New(Class, Properties, Children, Library)
	end

	local waitedForClick = true
	local activeOnceConnections = {} :: {
		[number]: {
			Connected: boolean,
			Disconnect: () -> nil,
			Callback: (any) -> any,
		},
	}
	local activeConnections = {} :: {
		[number]: {
			Connected: boolean,
			Disconnect: () -> nil,
			Callback: (any) -> any,
		},
	}

	local Slider = {
		Type = "Slider",

		ValueChanged = {
			Wait = function(self)
				waitedForClick = false
				repeat
					task.wait()
				until waitedForClick
			end,
			Once = function(self, callback: () -> any)
				local connection = {
					Connected = true,
				}
				connection.Disconnect = function(self)
					if not connection.Connected then
						return
					end
					connection.Connected = false
					table.remove(activeOnceConnections, table.find(activeOnceConnections, connection))
				end
				connection.Callback = function(...)
					local result = callback(...)
					connection:Disconnect()
					return result
				end
				table.insert(activeOnceConnections, connection)
				return connection
			end,
			Connect = function(self, callback: () -> any)
				local connection = {
					Connected = true,
					Callback = callback,
				}
				connection.Disconnect = function(self)
					if not connection.Connected then
						return
					end
					connection.Connected = false
					table.remove(activeOnceConnections, table.find(activeOnceConnections, connection))
				end
				table.insert(activeConnections, connection)
				return connection
			end,
		},

		Config = Config,
	}
	function Slider.ValueChanged:Fire(...)
		waitedForClick = true
		local hasError = false

		for _, connection in pairs(activeConnections) do
			if connection.Connected then
				if not utilities:SafeCallback(connection.Callback, ...) then
					hasError = true
				end
			end
		end
		for _, connection in ipairs(table.clone(activeOnceConnections)) do
			if connection.Connected then
				if not utilities:SafeCallback(connection.Callback, ...) then
					hasError = true
				end
			end
		end
		return hasError
	end

	Slider.ValueChanged = binder.Wrap(Slider.ValueChanged, {}, nil, { "Wait", "Connect", "Once", "Fire" })
	Slider = binder.Wrap(Slider, {}, nil, { "Type" })
	local currentCallbackConnection = nil
	Slider.Config = binder.Wrap(Slider.Config, {
		CurrentValue = function(value: number)
			local hasError = Slider.ValueChanged:Fire(value)
			if hasError then
				Toggle.Instance.Text = "Callback Error"
				services.TweenService
					:Create(
						Slider.Instance,
						TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
						{ BackgroundTransparency = 0.7 }
					)
					:Play()
				task.delay(1.5, function()
					Toggle.Instance.Text = Slider.Config.Name
					services.TweenService
						:Create(
							Slider.Instance,
							TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
							{ BackgroundTransparency = 1 }
						)
						:Play()
				end)
			end
			local percentage = 0
			for i = 1, #Slider.Config.Range - 1 do
				if value <= Slider.Config.Range[i + 1] or i == #Slider.Config.Range - 1 then
					percentage = (
						(i - 1)
						+ (value - Slider.Config.Range[i]) / (Slider.Config.Range[i + 1] - Slider.Config.Range[i])
					) / (#Slider.Config.Range - 1)
					break
				end
			end

			services.TweenService
				:Create(
					Slider.Instance.SliderItem.PART_Progress,
					TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
					{
						Size = UDim2.fromScale(percentage, 1),
					}
				)
				:Play()
			Slider.Instance.Value.Text =
				`{value}<font size ="10"> {Slider.Config.Suffix or ""}{Slider.Config.HideMax and ("/" .. tostring(
					Slider.Config.Range[#Slider.Config.Range]
				)) or ""}</font>`
		end,
		Name = function(value: string)
			Slider.Instance.Text = value
		end,
		Callback = function(value: (number) -> any?)
			if currentCallbackConnection then
				currentCallbackConnection:Disconnect()
			end
			currentCallbackConnection = Slider.ValueChanged:Connect(value)
		end,
		Range = function(value: {
			[any]: number,
		})
			Slider.Config.CurrentValue = math.clamp(tonumber(Slider.Config.CurrentValue), value[1], value[#value])
		end,
		Increment = function(value: number)
			Slider.Config.CurrentValue = math.floor(Slider.Config.CurrentValue / value + 0.5)
				* (value * 10000000)
				/ value
		end,
		Suffix = function(value: string)
			Slider.Instance.Value.Text =
				`{Slider.Config.CurrentValue}<font size ="10"> {value or ""}{Slider.Config.HideMax and ("/" .. tostring(
					Slider.Config.Range[#Slider.Config.Range]
				)) or ""}</font>`
		end,
		HideMax = function(value: boolean)
			Slider.Instance.Value.Text =
				`{Slider.Config.CurrentValue}<font size ="10"> {Slider.Config.Suffix or ""}{value and ("/" .. tostring(
					Slider.Config.Range[#Slider.Config.Range]
				)) or ""}</font>`
		end,
	})

	Slider.Instance = New("TextLabel", {
		Parent = Container.ElementContainer,
		Name = "SLIDER_" .. Slider.Config.Name,

		Size = UDim2.fromOffset(100, 32),
		ZIndex = Library.Windows.MainWindow.Instance.ZIndex + 3,
		FontFace = Font.new("rbxasset://fonts/families/Inter.json", Enum.FontWeight.Bold),
		TextYAlignment = Enum.TextYAlignment.Top,
		ThemeData = {
			BackgroundColor3 = "Bad", -- error handling
			TextColor3 = "PrimaryText",
		},
		Text = Slider.Config.Name,
	}, {
		New("UIPadding", {
			PaddingLeft = UDim.new(0, -2),
			PaddingRight = UDim.new(0, 4),
			PaddingTop = UDim.new(0, 4),
		}),

		New("TextLabel", {
			Name = "Value",
			AnchorPoint = Vector2.new(1, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			Position = UDim2.fromScale(1, 0),
			ZIndex = Library.Windows.MainWindow.Instance.ZIndex + 3,
			RichText = true,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Right,
			TextYAlignment = Enum.TextYAlignment.Top,
			ThemeData = {
				TextColor3 = "PrimaryText",
			},
			Text = tostring(Slider.Config.CurrentValue),
		}),
		New("TextBox", {
			Name = "ValueEditable",
			AnchorPoint = Vector2.new(1, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			Position = UDim2.fromScale(1, 0),
			ZIndex = Library.Windows.MainWindow.Instance.ZIndex + 4,
			RichText = true,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Right,
			TextYAlignment = Enum.TextYAlignment.Top,
			ClearTextOnFocus = true,
			ThemeData = {
				TextColor3 = "PrimaryText",
			},
			Text = tostring(Slider.Config.CurrentValue),
		}),

		New("Frame", {
			Name = "SliderItem",
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 0.65,
			Position = UDim2.new(0.5, 0, 0, 20),
			Size = UDim2.new(1, -2, 0, 4),
			ZIndex = Library.Windows.MainWindow.Instance.ZIndex + 3,
			ThemeData = {
				BackgroundColor3 = "GroupboxBackground",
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

			New("TextButton", {
				Name = "Interact",
				ZIndex = Library.Windows.MainWindow.Instance.ZIndex + 5,
				Size = UDim2.fromScale(1, 1),
			}),

			New("Frame", {
				Name = "PART_Progress",
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.fromScale(0.5, 1),
				ZIndex = Library.Windows.MainWindow.Instance.ZIndex + 4,
				ThemeData = {
					BackgroundColor3 = "Accent",
				},
			}, {
				New("UICorner", {
					CornerRadius = UDim.new(0, 4),
				}),

				New("Frame", {
					Name = "DropShadowHolder",
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
				}, {
					New("Glow", {
						Size = UDim2.new(1, 22, 1, 22),
						ZIndex = Library.Windows.MainWindow.Instance.ZIndex + 3,
						ImageTransparency = 0.9,
						SliceCenter = Rect.new(83, 83, 486, 517),
						ThemeData = {
							ImageColor3 = "Accent",
						},
					}),
				}),

				New("Frame", {
					Name = "Knob",
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(1, 0.5),
					Size = UDim2.fromOffset(8, 8),
					ZIndex = Library.Windows.MainWindow.Instance.ZIndex + 5,
				}, {
					New("UICorner", {
						CornerRadius = UDim.new(1, 0),
					}),
					New("Frame", {
						Name = "DropShadowHolder",
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(1, 1),
					}, {
						New("Glow", {
							Size = UDim2.new(1, 14, 1, 14),
							ZIndex = Library.Windows.MainWindow.Instance.ZIndex + 4,
							ImageTransparency = 0.7,
							SliceCenter = Rect.new(100, 100, 500, 500),
							ThemeData = {
								ImageColor3 = "Black",
							},
						}),
					}),
					New("TextButton", {
						Name = "Interact",
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.new(1, 7, 1, 7),
						ZIndex = Library.Windows.MainWindow.Instance.ZIndex + 6,
					}),
				}),
			}),
		}),
	})

	binder.Apply(Config, Slider.Config)

	Creator:AddSignal(Slider.Instance.MouseEnter, function()
		services.TweenService
			:Create(
				Slider.Instance.SliderItem.PART_Progress.DropShadowHolder.DropShadow,
				TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{ ImageTransparency = 0.5 }
			)
			:Play()
		services.TweenService
			:Create(
				Slider.Instance.SliderItem.PART_Progress.Knob.DropShadowHolder.DropShadow,
				TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{ ImageTransparency = 0 }
			)
			:Play()
	end)
	Creator:AddSignal(Slider.Instance.MouseLeave, function()
		services.TweenService
			:Create(
				Slider.Instance.SliderItem.PART_Progress.Knob.DropShadowHolder.DropShadow,
				TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{ ImageTransparency = 0.9 }
			)
			:Play()
		services.TweenService
			:Create(
				Slider.Instance.SliderItem.PART_Progress.Knob.DropShadowHolder.DropShadow,
				TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{ ImageTransparency = 0.7 }
			)
			:Play()
	end)

	local isDragging = false
	local function inputBegan(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			isDragging = true
		end
	end
	local function inputEnded(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			isDragging = false
		end
	end

	local function Drag(x, y)
		local Current = Slider.Instance.SliderItem.PART_Progress.AbsolutePosition.X
			+ Slider.Instance.SliderItem.PART_Progress.AbsoluteSize.X
		local Start = Current
		local Location = x
		local Loop
		Loop = services.RunService.Stepped:Connect(function()
			if isDragging then
				Location = services.Mouse.X
				Current = Current + 0.025 * (Location - Start)

				if Location < Slider.Instance.SliderItem.AbsolutePosition.X then
					Location = Slider.Instance.SliderItem.AbsolutePosition.X
				elseif
					Location
					> Slider.Instance.SliderItem.AbsolutePosition.X + Slider.Instance.SliderItem.AbsoluteSize.X
				then
					Location = Slider.Instance.SliderItem.AbsolutePosition.X + Slider.Instance.SliderItem.AbsoluteSize.X
				end

				if Current < Slider.Instance.SliderItem.AbsolutePosition.X then
					Current = Slider.Instance.SliderItem.AbsolutePosition.X
				elseif
					Current
					> Slider.Instance.SliderItem.AbsolutePosition.X + Slider.Instance.SliderItem.AbsoluteSize.X
				then
					Current = Slider.Instance.SliderItem.AbsolutePosition.X + Slider.Instance.SliderItem.AbsoluteSize.X
				end

				if Current <= Location and (Location - Start) < 0 or Current >= Location and (Location - Start) > 0 then
					Start = Location
				end

				local percentage = (Location - Slider.Instance.SliderItem.AbsolutePosition.X)
					/ Slider.Instance.SliderItem.AbsoluteSize.X

				-- yo i DONT know if this math works im a straight a math student but i might have gotten this wrong
				local nearestNode = math.floor(percentage * (#Slider.Config.Range - 1) + 0.5)
					/ (#Slider.Config.Range - 1)
				if Slider.Config.Snapping and math.abs(percentage - nearestNode) <= 0.02 then
					percentage = nearestNode
				end

				local scaled = percentage * (#Slider.Config.Range - 1)
				local section = math.max(1, math.ceil(scaled))
				local newPercent = (scaled - (section - 1))

				local NewValue = ((Slider.Config.Range[section + 1] - Slider.Config.Range[section]) * newPercent)
					+ Slider.Config.Range[section]

				NewValue = math.floor(NewValue / Slider.Config.Increment + 0.5)
					* (Slider.Config.Increment * 10000000)
					/ 10000000
				NewValue = math.clamp(NewValue, Slider.Config.Range[1], Slider.Config.Range[#Slider.Config.Range])

				if Slider.Config.CurrentValue ~= NewValue then
					Slider.Config.CurrentValue = NewValue
				end
			else
				Loop:Disconnect()
			end
		end)
	end

	Creator:AddSignal((Slider.Instance.SliderItem.Interact :: TextButton).InputBegan, inputBegan)
	Creator:AddSignal((Slider.Instance.SliderItem.Interact :: TextButton).InputEnded, inputEnded)
	Creator:AddSignal((Slider.Instance.SliderItem.PART_Progress.Knob.Interact :: TextButton).InputBegan, inputBegan)
	Creator:AddSignal((Slider.Instance.SliderItem.PART_Progress.Knob.Interact :: TextButton).InputEnded, inputEnded)

	Creator:AddSignal((Slider.Instance.SliderItem.Interact :: TextButton).MouseButton1Down, Drag)
	Creator:AddSignal((Slider.Instance.SliderItem.PART_Progress.Knob.Interact :: TextButton).MouseButton1Down, Drag)

	Creator:AddSignal(Slider.Instance.ValueEditable:GetPropertyChangedSignal("Text"), function()
		local text = Slider.Instance.ValueEditable.Text

		local filtered = text:gsub("[^%d%.%-]", "")

		local isNegative = filtered:sub(1, 1) == "-"
		filtered = filtered:gsub("%-", "")
		if isNegative then
			filtered = "-" .. filtered
		end
		local decimal = filtered:find("%.")
		if decimal then
			local beforedecimal = filtered:sub(1, decimal)
			local afterdecimal = filtered:sub(decimal + 1):gsub("%.", "")
			filtered = beforedecimal .. afterdecimal
		end

		if text ~= filtered then
			Slider.Instance.ValueEditable.Text = filtered
			return
		end

		if not tonumber(filtered) then
			return
		end

		filtered = math.clamp(tonumber(filtered), Slider.Config.Range[1], Slider.Config.Range[#Slider.Config.Range])

		Slider.Config.CurrentValue = filtered
	end)
	Creator:AddSignal((Slider.Instance.ValueEditable :: TextBox).FocusLost, function()
		Slider.Instance.ValueEditable.Text = ""
		Slider.Instance.Value.Visible = true
	end)
	Creator:AddSignal((Slider.Instance.ValueEditable :: TextBox).Focused, function()
		Slider.Instance.Value.Visible = false
		Slider.Instance.ValueEditable.Text = tostring(Slider.Config.CurrentValue)
	end)

	local zindexupd = Creator:AddSignal(
		Library.Windows.MainWindow.Instance:GetPropertyChangedSignal("ZIndex"),
		function()
			-- updating ZIndex cus fuck you roblox Shadows don't work on Sibling ZIndex. fuck u fuck u fuck u roblox
			Slider.Instance.ZIndex = Library.Windows.MainWindow.Instance.ZIndex + 3
			Slider.Instance.Value.ZIndex = Library.Windows.MainWindow.Instance.ZIndex + 3
			Slider.Instance.ValueEditable.ZIndex = Library.Windows.MainWindow.Instance.ZIndex + 4
			Slider.Instance.SliderItem.ZIndex = Library.Windows.MainWindow.Instance.ZIndex + 3
			Slider.Instance.SliderItem.Interact.ZIndex = Library.Windows.MainWindow.Instance.ZIndex + 5
			Slider.Instance.SliderItem.PART_Progress.ZIndex = Library.Windows.MainWindow.Instance.ZIndex + 4
			Slider.Instance.SliderItem.PART_Progress.DropShadowHolder.DropShadow.ZIndex = Library.Windows.MainWindow.Instance.ZIndex
				+ 3
			Slider.Instance.SliderItem.PART_Progress.Knob.ZIndex = Library.Windows.MainWindow.Instance.ZIndex + 5
			Slider.Instance.SliderItem.PART_Progress.Knob.DropShadowHolder.DropShadow.ZIndex = Library.Windows.MainWindow.Instance.ZIndex
				+ 4
		end
	)

	function Slider:Destroy()
		Slider.Instance:Destroy()
		zindexupd:Disconnect()
		Slider = nil
	end

	return Slider
end
