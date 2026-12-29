local binder = require("@packages/binder")
local Creator = require("../Utilities/Creator")
local utilities = require("../Utilities")
local ImageParser = require("../Utilities/ImageParser")
local Enums = require("../Utilities/Enums")
local services = require("../Utilities/Services")

return function(
	Config: {
		Name: string,
		MaxSelectedOptions: number?, -- 0 is unlimited
		MinSelectedOptions: number?,
		AllowSearch: boolean?,
		PlaceholderText: string?,
		CurrentValue: {
			[any]: string,
		}?,
		Options: {
			[any]: string,
		},
		Preset: Enums.DropdownPreset?,
		Callback: (({ [any]: string }) -> nil)?,

		ConfigFlag: any?,
		IgnoreConfig: boolean?,
	},
	Container,
	Library
)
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

	local Dropdown = {
		Type = "Dropdown",

		SelectionChanged = {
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
	function Dropdown.SelectionChanged:Fire(...)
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

	local function ActivateOption(optionInstance)
		pcall(function()
			services.TweenService
				:Create(optionInstance, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
					BackgroundTransparency = 0.5,
				})
				:Play()
			services.TweenService
				:Create(optionInstance.Header, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
					TextTransparency = 0,
				})
				:Play()
			services.TweenService
				:Create(
					optionInstance.UIPadding,
					TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
					{
						PaddingLeft = UDim.new(0, 12),
					}
				)
				:Play()
			services.TweenService
				:Create(
					optionInstance.Indicator,
					TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
					{
						Size = UDim2.fromOffset(4, 17),
					}
				)
				:Play()
			optionInstance:SetAttribute("Active", true)
		end)
	end
	local function DeactivateOption(optionInstance)
		pcall(function()
			services.TweenService
				:Create(optionInstance, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
					BackgroundTransparency = utilities:MouseIsOverFrame(optionInstance, services.Mouse) and 0.8 or 0,
				})
				:Play()
			services.TweenService
				:Create(optionInstance.Header, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
					TextTransparency = utilities:MouseIsOverFrame(optionInstance, services.Mouse) and 0 or 0.5,
				})
				:Play()
			services.TweenService
				:Create(
					optionInstance.UIPadding,
					TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
					{
						PaddingLeft = UDim.new(0, 8),
					}
				)
				:Play()
			services.TweenService
				:Create(
					optionInstance.Indicator,
					TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
					{
						Size = UDim2.fromOffset(4, 0),
					}
				)
				:Play()
			optionInstance:SetAttribute("Active", false)
		end)
	end

	local userInteractUpdate = false
	local activeOptions = {}
	local function ToggleOption(option)
		userInteractUpdate = true
		local text = option.Header.Text
		local isActive = option:GetAttribute("Active") == true

		if isActive then
			if #Dropdown.Config.CurrentValue <= Dropdown.Config.MinSelectedOptions then
				userInteractUpdate = false
				return
			end

			DeactivateOption(option)

			local index = table.find(activeOptions, option)
			if index then
				table.remove(activeOptions, index)
				table.remove(Dropdown.Config.CurrentValue, index)
			end
		else
			local max = Dropdown.Config.MaxSelectedOptions
			if max > 0 and #Dropdown.Config.CurrentValue >= max then
				local oldestFrame = table.remove(activeOptions, 1)
				table.remove(Dropdown.Config.CurrentValue, 1)

				if oldestFrame then
					DeactivateOption(oldestFrame)
				end
			end

			ActivateOption(option)
			table.insert(activeOptions, option)
			table.insert(Dropdown.Config.CurrentValue, text)
		end

		Dropdown.Config.CurrentValue = Dropdown.Config.CurrentValue
	end

	Dropdown.SelectionChanged = binder.Wrap(Dropdown.SelectionChanged, {}, nil, { "Wait", "Connect", "Once", "Fire" })
	Dropdown = binder.Wrap(Dropdown, {}, nil, { "Type", "SelectionChanged" })
	local currentCallbackConnection = nil
	Dropdown.Config = binder.Wrap(Dropdown.Config, {
		CurrentValue = function(value)
			if typeof(value) == "string" then
				Dropdown.Config.CurrentValue = table.find(Dropdown.Config.Options, value) and { value } or {}
				return
			elseif typeof(value) == "number" then
				Dropdown.Config.CurrentValue = Dropdown.Config.Options[value] ~= nil
						and { Dropdown.Config.Options[value] }
					or {}
				return
			elseif typeof(value) ~= "table" then
				Dropdown.Config.CurrentValue = {}
				return
			end

			local needsUpdate = false
			local normalized = table.clone(value)

			if not userInteractUpdate then
				local availableCounts = {}
				for _, opt in Dropdown.Config.Options do
					availableCounts[opt] = (availableCounts[opt] or 0) + 1
				end

				local valid = {}
				for _, val in normalized do
					if (availableCounts[val] or 0) > 0 then
						availableCounts[val] -= 1
						table.insert(valid, val)
					else
						needsUpdate = true
					end
				end
				normalized = valid
			end

			local max = Dropdown.Config.MaxSelectedOptions
			if max > 0 and #normalized > max then
				normalized = table.move(normalized, 1, max, 1, table.create(max))
				needsUpdate = true
			end

			if #normalized < Dropdown.Config.MinSelectedOptions then
				local selectedCounts = {}
				for _, val in normalized do
					selectedCounts[val] = (selectedCounts[val] or 0) + 1
				end

				for _, option in Dropdown.Config.Options do
					if #normalized >= Dropdown.Config.MinSelectedOptions then
						break
					end
					if (selectedCounts[option] or 0) > 0 then
						selectedCounts[option] -= 1
					else
						table.insert(normalized, option)
						needsUpdate = true
					end
				end
			end

			if needsUpdate then
				Dropdown.Config.CurrentValue = normalized
				return
			end

			if not userInteractUpdate then
				local counts = {}
				for _, val in value do
					counts[val] = (counts[val] or 0) + 1
				end

				table.clear(activeOptions)
				table.clear(Dropdown.Config.CurrentValue)

				for _, child in Dropdown.PopupInstance.List:GetChildren() do
					if child:IsA("Frame") then
						local text = child.Header.Text
						if (counts[text] or 0) > 0 then
							counts[text] -= 1
							ActivateOption(child)
							table.insert(activeOptions, child)
							table.insert(Dropdown.Config.CurrentValue, text)
						else
							DeactivateOption(child)
						end
					end
				end
			end

			Dropdown.Instance.Dropdown.Header.Text = table.concat(value, ", ")

			local hasError = Dropdown.SelectionChanged:Fire(value)
			userInteractUpdate = false
			if hasError then
				Dropdown.Instance.Text = "Callback Error"
				services.TweenService
					:Create(
						Dropdown.Instance,
						TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
						{ BackgroundTransparency = 0.7 }
					)
					:Play()
				task.delay(1.5, function()
					Dropdown.Instance.Text = Dropdown.Config.Name
					services.TweenService
						:Create(
							Dropdown.Instance,
							TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
							{ BackgroundTransparency = 1 }
						)
						:Play()
				end)
			end
		end,
		Options = function(value: { [any]: string }?)
			if not value or typeof(value) ~= "table" then
				Dropdown.Config.Options = {}
				return
			end

			if Dropdown.Config.Preset == Enums.DropdownPresets.Players then
				value = {}
				for _, player in pairs(services.Players:GetChildren()) do
					table.insert(value, player.Name)
				end
				Dropdown.Config.Options = value
				return
			end
			if Dropdown.Config.Preset == Enums.DropdownPresets.Teams then
				value = {}
				for _, team in pairs(services.Teams:GetChildren()) do
					table.insert(value, team.Name)
				end
				Dropdown.Config.Options = value
				return
			end

			for _, option in pairs(Dropdown.PopupInstance.List:GetChildren()) do
				if option:IsA("Frame") then
					option:Destroy()
				end
			end
			for _, option in ipairs(value) do
				local optionInstance = New("Frame", {
					Name = "Option",
					Parent = Dropdown.PopupInstance.List,

					BackgroundTransparency = 1,
					Size = UDim2.new(1, -7, 0, 32),
					ZIndex = 501,
					ThemeData = {
						BackgroundColor3 = "ElementBackground",
					},
				}, {
					New("UICorner", {
						CornerRadius = UDim.new(0, 4),
					}),
					New("UIPadding", {
						PaddingLeft = UDim.new(0, 8),
						PaddingRight = UDim.new(0, 2),
					}),

					New("Frame", {
						Name = "Indicator",
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.new(0, -11, 0.5, 0),
						Size = UDim2.fromOffset(4, 0),
						ZIndex = 502,
						ThemeData = {
							BackgroundColor3 = "Accent",
						},
					}, {
						New("UICorner", {
							CornerRadius = UDim.new(0, 4),
						}),
					}),

					New("TextButton", {
						Name = "Interact",
						ZIndex = 503,
						Position = UDim2.fromOffset(-12, 0),
						Size = UDim2.new(1, 12, 1, 0),
					}),

					New("TextLabel", {
						Name = "Header",
						Size = UDim2.fromScale(1, 1),
						ZIndex = 502,
						Text = option,
						TextTransparency = 0.5,
						ThemeData = {
							TextColor3 = "PrimaryText",
						},
					}),
				})

				Creator:AddSignal(optionInstance.MouseEnter, function()
					if optionInstance:GetAttribute("Active") == false then
						services.TweenService
							:Create(
								optionInstance,
								TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
								{
									BackgroundTransparency = 0.8,
								}
							)
							:Play()
						services.TweenService
							:Create(
								optionInstance.Header,
								TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
								{
									TextTransparency = 0,
								}
							)
							:Play()
					end
				end)
				Creator:AddSignal(optionInstance.MouseLeave, function()
					if optionInstance:GetAttribute("Active") == false then
						services.TweenService
							:Create(
								optionInstance,
								TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
								{
									BackgroundTransparency = 1,
								}
							)
							:Play()
						services.TweenService
							:Create(
								optionInstance.Header,
								TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
								{
									TextTransparency = 0.5,
								}
							)
							:Play()
					end
				end)

				optionInstance:SetAttribute("Active", false)

				Creator:AddSignal(optionInstance.Interact.MouseButton1Click, function()
					ToggleOption(optionInstance)
				end)
			end

			local counts = {}
			for _, opt in value do
				counts[opt] = (counts[opt] or 0) + 1
			end

			local valid = {}
			for _, val in Dropdown.Config.CurrentValue do
				if (counts[val] or 0) > 0 then
					counts[val] -= 1
					table.insert(valid, val)
				end
			end
			Dropdown.Config.CurrentValue = valid
		end,
		Name = function(value: string)
			Dropdown.Instance.Text = value
			Dropdown.Instance.Name = "DROPDOWN_" .. value
			Dropdown.PopupInstance.Name = "DROPDOWN_" .. value
		end,
		Callback = function(value: ({ [any]: string }) -> any?)
			if currentCallbackConnection then
				currentCallbackConnection:Disconnect()
			end
			currentCallbackConnection = Dropdown.SelectionChanged:Connect(value)
		end,
		MaxSelectedOptions = function(value: number)
			if not value then
				Dropdown.Config.MaxSelectedOptions = 1
				return
			end
			if value > 0 and #Dropdown.Config.CurrentValue > value then
				Dropdown.Config.CurrentValue =
					table.move(Dropdown.Config.CurrentValue, 1, value, 1, table.create(value))
			end
		end,
		MinSelectedOptions = function(value: number)
			if not value then
				Dropdown.Config.MinSelectedOptions = 1
				return
			end
			if #Dropdown.Config.CurrentValue < value then
				local selectedCounts = {}
				for _, val in Dropdown.Config.CurrentValue do
					selectedCounts[val] = (selectedCounts[val] or 0) + 1
				end

				for _, option in Dropdown.Config.Options do
					if #Dropdown.Config.CurrentValue >= value then
						break
					end

					if (selectedCounts[option] or 0) > 0 then
						selectedCounts[option] -= 1
					else
						table.insert(Dropdown.Config.CurrentValue, option)
					end
				end
			end
		end,
		AllowSearch = function(value: boolean)
			if value == nil then
				Dropdown.Config.AllowSearch = true
				return
			end
			Dropdown.Instance.Dropdown.Searcher.Interactable = value
			Dropdown.Instance.Dropdown.Searcher.Active = value
			Dropdown.Instance.Dropdown.Searcher.TextEditable = value
		end,
		PlaceholderText = function(value: string?)
			Dropdown.Instance.Dropdown.Header.PlaceholderText = value or "--"
		end,
		Preset = function(value: Enums.DropdownPreset?)
			if value == Enums.DropdownPresets.Players then
				Dropdown.Config.Options = {}
				for _, player in pairs(services.Players:GetChildren()) do
					table.insert(Dropdown.Config.Options, player.Name)
				end
			elseif value == Enums.DropdownPresets.Teams then
				Dropdown.Config.Options = {}
				for _, team in pairs(services.Teams.GetChildren()) do
					table.insert(Dropdown.Config.Options, team.Name)
				end
			else
				Dropdown.Config.Options = {}
			end
		end,
	})

	Dropdown.Instance = New("TextLabel", {
		Name = "DROPDOWN_" .. Dropdown.Config.Name,
		Parent = Container.ElementContainer,

		Size = UDim2.fromOffset(100, 54),
		ZIndex = Container.ElementContainer.ZIndex + 1,
		FontFace = Font.new("rbxasset://fonts/families/Inter.json", Enum.FontWeight.Bold),
		TextYAlignment = Enum.TextYAlignment.Top,
		ThemeData = {
			BackgroundColor3 = "Bad", -- error handling
			TextColor3 = "PrimaryText",
		},
		Text = Dropdown.Config.Name,
	}, {
		New("UIPadding", {
			PaddingLeft = UDim.new(0, -2),
			PaddingRight = UDim.new(0, 4),
			PaddingTop = UDim.new(0, 1),
		}),
		New("Frame", {
			Name = "Dropdown",
			BackgroundTransparency = 0.65,
			Position = UDim2.fromOffset(1, 20),
			Size = UDim2.new(1, -2, 0, 26),
			ZIndex = Container.ElementContainer.ZIndex + 1,

			ThemeData = {
				BackgroundColor3 = "GroupboxBackground",
			},
		}, {
			New("UIPadding", {
				PaddingLeft = UDim.new(0, 8),
				PaddingRight = UDim.new(0, 10),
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

			New("ImageLabel", {
				Name = "Icon",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 4, 0.5, 0),
				Size = UDim2.fromOffset(16, 16),
				ZIndex = Container.ElementContainer.ZIndex + 2,
				Image = ImageParser.GetAsset("DropdownArrow"),
				ThemeData = {
					ImageColor3 = "PrimaryText",
				},
			}),

			New("TextBox", {
				Name = "Header",
				Active = false,
				Interactable = false,
				TextEditable = false,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.new(1, -18, 0, 20),
				ZIndex = Container.ElementContainer.ZIndex + 2,
				PlaceholderText = Dropdown.Config.PlaceholderText or "--",
				Text = table.concat(Dropdown.Config.CurrentValue, ", ") or "",
				TextTruncate = Enum.TextTruncate.SplitWord,
				ThemeData = {
					PlaceholderColor3 = "SecondaryText",
					TextColor3 = "PrimaryText",
				},
			}),

			New("TextButton", {
				Name = "Interact",
				ZIndex = Container.ElementContainer.ZIndex + 3,
				Size = UDim2.fromScale(1, 1),
			}),

			New("TextBox", {
				Name = "Searcher",
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.new(1, -18, 0, 20),
				ZIndex = Container.ElementContainer.ZIndex + 4,
				ClearTextOnFocus = true,
				ClipsDescendants = true,
				PlaceholderText = "",
				Text = "",
				ThemeData = {
					TextColor3 = "PrimaryText",
				},
			}),
		}),
	})
	Dropdown.PopupInstance = New("TextButton", {
		Name = "DROPDOWN_" .. Dropdown.Config.Name,
		BackgroundTransparency = 0,
		ZIndex = 500,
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

		New("ScrollingFrame", {
			Name = "List",
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0),
			Size = UDim2.fromScale(1, 1),
			ZIndex = 500,
		}, {
			New("UIListLayout", {
				Padding = UDim.new(0, 4),
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
			}),
			New("UIPadding", {
				PaddingBottom = UDim.new(0, 6),
				PaddingLeft = UDim.new(0, 2),
				PaddingRight = UDim.new(0, 2),
				PaddingTop = UDim.new(0, 6),
			}),
		}),
	})
	binder.Apply(Config, Dropdown.Config)

	Creator:AddSignal((Dropdown.Instance.Dropdown :: Frame).MouseEnter, function()
		services.TweenService
			:Create(
				Dropdown.Instance.Dropdown.UIStroke,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					Transparency = 0,
				}
			)
			:Play()
		services.TweenService
			:Create(
				Dropdown.PopupInstance.UIStroke,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					Transparency = 0,
				}
			)
			:Play()
	end)
	Creator:AddSignal((Dropdown.Instance.Dropdown :: Frame).MouseLeave, function()
		services.TweenService
			:Create(
				Dropdown.Instance.Dropdown.UIStroke,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					Transparency = 0.5,
				}
			)
			:Play()
		services.TweenService
			:Create(
				Dropdown.PopupInstance.UIStroke,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					Transparency = 0.5,
				}
			)
			:Play()
	end)
	Creator:AddSignal((Dropdown.PopupInstance :: Frame).MouseEnter, function()
		services.TweenService
			:Create(
				Dropdown.Instance.Dropdown.UIStroke,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					Transparency = 0,
				}
			)
			:Play()
		services.TweenService
			:Create(
				Dropdown.PopupInstance.UIStroke,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					Transparency = 0,
				}
			)
			:Play()
	end)
	Creator:AddSignal((Dropdown.PopupInstance :: Frame).MouseLeave, function()
		services.TweenService
			:Create(
				Dropdown.Instance.Dropdown.UIStroke,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					Transparency = 0.5,
				}
			)
			:Play()
		services.TweenService
			:Create(
				Dropdown.PopupInstance.UIStroke,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					Transparency = 0.5,
				}
			)
			:Play()
	end)

	local dynamicHeight = 160
	local function updPos()
		if Dropdown.Instance.Dropdown.AbsolutePosition.Y + 35 + dynamicHeight >= services.Camera.ViewportSize.Y then
			Dropdown.PopupInstance.AnchorPoint = Vector2.new(0, 1)
			Dropdown.PopupInstance.Position = UDim2.fromOffset(
				math.ceil(Dropdown.Instance.Dropdown.AbsolutePosition.X),
				math.ceil(Dropdown.Instance.Dropdown.AbsolutePosition.Y) - 5
			)
		else
			Dropdown.PopupInstance.AnchorPoint = Vector2.new(0, 0)
			Dropdown.PopupInstance.Position = UDim2.fromOffset(
				math.ceil(Dropdown.Instance.Dropdown.AbsolutePosition.X),
				math.ceil(Dropdown.Instance.Dropdown.AbsolutePosition.Y) + 35
			)
		end
	end
	local function close()
		services.TweenService
			:Create(Dropdown.PopupInstance, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				Size = UDim2.fromOffset(Dropdown.PopupInstance.Size.X.Offset, 0),
			})
			:Play()
		services.TweenService
			:Create(
				Dropdown.Instance.Dropdown.Icon,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					Rotation = 180,
				}
			)
			:Play()
		task.wait(0.4)
		Dropdown.PopupInstance.Visible = false
	end
	local function open()
		dynamicHeight = Dropdown.PopupInstance.List.AbsoluteCanvasSize.Y >= 160 and 160
			or Dropdown.PopupInstance.List.AbsoluteCanvasSize.Y

		Dropdown.PopupInstance.Visible = true
		services.TweenService
			:Create(Dropdown.PopupInstance, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				Size = UDim2.fromOffset(Dropdown.PopupInstance.Size.X.Offset, dynamicHeight),
			})
			:Play()
		services.TweenService
			:Create(
				Dropdown.Instance.Dropdown.Icon,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					Rotation = 0,
				}
			)
			:Play()
		local connection
		connection = Creator:AddSignal(services.UserInputService.InputBegan, function(i)
			if
				i.UserInputType ~= Enum.UserInputType.MouseButton1
				or utilities:MouseIsOverFrame(Dropdown.PopupInstance, i.Position)
				or utilities:MouseIsOverFrame(Dropdown.Instance.Dropdown, i.Position)
			then
				connection:Disconnect()
				return
			end
			close()
		end)
	end

	Creator:AddSignal(Dropdown.Instance.Dropdown:GetPropertyChangedSignal("AbsolutePosition"), close)
	Creator:AddSignal(Dropdown.Instance.Dropdown:GetPropertyChangedSignal("AbsolutePosition"), updPos)

	close()
	updPos()

	Creator:AddSignal(Dropdown.Instance.Dropdown:GetPropertyChangedSignal("AbsoluteSize"), function()
		Dropdown.PopupInstance.Size =
			UDim2.fromOffset(math.ceil(Dropdown.Instance.Dropdown.AbsoluteSize.X), Dropdown.PopupInstance.Size.Y.Offset)
	end)

	Creator:AddSignal((Dropdown.Instance.Dropdown.Interact :: TextButton).MouseButton1Click, function()
		if Dropdown.PopupInstance.Visible then
			close()
		else
			open()
		end
	end)
	Creator:AddSignal((Dropdown.Instance.Dropdown.Searcher :: TextBox).Focused, function()
		if not Dropdown.PopupInstance.Visible then
			open()
		end
		Dropdown.Instance.Dropdown.Header.Visible = false
	end)
	Creator:AddSignal((Dropdown.Instance.Dropdown.Searcher :: TextBox).FocusLost, function()
		Dropdown.Instance.Dropdown.Searcher.Text = ""
		Dropdown.Instance.Dropdown.Header.Visible = true
	end)

	Creator:AddSignal((Dropdown.Instance.Dropdown.Searcher :: TextBox):GetPropertyChangedSignal("Text"), function()
		if Dropdown.Instance.Dropdown.Searcher.TextBounds.X >= Dropdown.Instance.Dropdown.Searcher.AbsoluteSize.X then
			Dropdown.Instance.Dropdown.Searcher.TextXAlignment = Enum.TextXAlignment.Right
		else
			Dropdown.Instance.Dropdown.Searcher.TextXAlignment = Enum.TextXAlignment.Left
		end

		for _, option in pairs(Dropdown.PopupInstance.List:GetChildren()) do
			if option:IsA("Frame") then
				option.Visible = Dropdown.Instance.Dropdown.Searcher.Text == ""
					or ((option.Header.Text :: string):find(Dropdown.Instance.Dropdown.Searcher.Text, 1, true) and true)
					or false
			end
		end
	end)

	local updconnections = {}
	updconnections.plr = Creator:AddSignal(services.Players.PlayerAdded, function()
		if Dropdown.Config.Preset ~= Enums.DropdownPresets.Players then
			return
		end

		Dropdown.Config.Options = Dropdown.Config.Options
	end)
	updconnections.team = Creator:AddSignal(services.Teams.ChildAdded, function()
		if Dropdown.Config.Preset ~= Enums.DropdownPresets.Teams then
			return
		end

		Dropdown.Config.Options = Dropdown.Config.Options
	end)

	function Dropdown:Add(option)
		Dropdown.Config.Options = { unpack(Dropdown.Config.Options), option }
	end
	function Dropdown:Remove(option)
		table.remove(Dropdown.Config.Options, table.find(Dropdown.Config.Options, option))
		Dropdown.Config.Options = Dropdown.Config.Options
	end

	updconnections.zindexupd = Creator:AddSignal(
		Library.Windows.MainWindow.Instance:GetPropertyChangedSignal("ZIndex"),
		function()
			-- updating ZIndex cus fuck you roblox Shadows don't work on Sibling ZIndex. fuck u fuck u fuck u roblox
			Dropdown.Instance.ZIndex = Container.ElementContainer.ZIndex + 1
			Dropdown.Instance.Dropdown.ZIndex = Container.ElementContainer.ZIndex + 1
			Dropdown.Instance.Dropdown.Icon.ZIndex = Container.ElementContainer.ZIndex + 2
			Dropdown.Instance.Dropdown.Header.ZIndex = Container.ElementContainer.ZIndex + 2
			Dropdown.Instance.Dropdown.Interact.ZIndex = Container.ElementContainer.ZIndex + 3
			Dropdown.Instance.Dropdown.Searcher.ZIndex = Container.ElementContainer.ZIndex + 4
		end
	)

	function Dropdown:Destroy()
		Dropdown.Instance:Destroy()
		Dropdown.PopupInstance:Destroy()
		for _, connection in updconnections do
			connection:Disconnect()
		end
		Dropdown = nil
	end

	return Dropdown
end
