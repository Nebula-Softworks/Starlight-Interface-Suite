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

		config = Config,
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

	Dropdown.SelectionChanged = binder.Wrap(Dropdown.SelectionChanged, {}, nil, { "Wait", "Connect", "Once", "Fire" })
	Dropdown = binder.Wrap(Dropdown, {}, nil, { "Type" })
	local currentCallbackConnection = nil
	Dropdown.Config = binder.Wrap(Dropdown.Config, {
		CurrentValue = function(value: {
			[any]: string,
		})
			if value then
				if typeof(value) == "string" then
					value = table.find(Dropdown.Config.Options, value) and { value } or {}
					return
				elseif typeof(value) == "number" then
					value = { Dropdown.Config.Options[value] }
					return
				elseif typeof(value) ~= "table" then
					value = {}
					return
				end
			else
				value = Dropdown.Config.MinSelectedOptions > 0 and {}
				return
			end
			if #value < Dropdown.Config.MinSelectedOptions then
				local selectedCounts = {}
				for _, val in value do
					selectedCounts[val] = (selectedCounts[val] or 0) + 1
				end

				for _, option in Dropdown.Config.Options do
					if #value >= Dropdown.Config.MinSelectedOptions then
						break
					end

					if (selectedCounts[option] or 0) > 0 then
						selectedCounts[option] -= 1
					else
						table.insert(value, option)
					end
				end
			end
			if Dropdown.Config.MaxSelectedOptions > 0 and #value > Dropdown.Config.MaxSelectedOptions then
				value = table.move(
					value,
					1,
					Dropdown.Config.MaxSelectedOptions,
					1,
					table.create(Dropdown.Config.MaxSelectedOptions)
				)
			end

			local hasError = Dropdown.SelectionChanged:Fire(value)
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

			Dropdown.Instance.Dropdown.Header.Text = table.concat(value, ", ") or ""
			-- update visual states of options
		end,
		Options = function(value: { [any]: string }?)
			if not value or typeof(value) ~= "table" then
				value = {}
			end

			if Dropdown.Config.Preset == Enums.DropdownPresets.Players then
				value = {}
				for _, player in pairs(services.Players:GetChildren()) do
					table.insert(value, player.Name)
				end
			end
			if Dropdown.Config.Preset == Enums.DropdownPresets.Teams then
				value = {}
				for _, team in pairs(services.Teams.GetChildren()) do
					table.insert(value, team.Name)
				end
			end

			for _, option in Dropdown.PopupInstance.List:GetChildren() do
				if option:IsA("Frame") then
					option:Destroy()
				end
			end
			for _, option in value do
				-- dont even need themes bruh, js transparency and size
				New("Frame", {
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
				value = 1
				return
			end
			if value > 0 and #Dropdown.Config.CurrentValue > value then
				Dropdown.Config.CurrentValue =
					table.move(Dropdown.Config.CurrentValue, 1, value, 1, table.create(value))
			end
		end,
		MinSelectedOptions = function(value: number)
			if not value then
				value = 1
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
				value = true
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

	-- dropdown open close size positioning logic and rotate icon
	-- dropdown item hover logic
	-- dropdown item select logic, add active state etc back in currentvalue bind
	-- search logic
	---- search functionality
	---- header js visual. hide when the searcher is active
	---- when smth is in searcher, only items that match the searcher are visible, the rest are hidden
	---- text in searcher does not affect items selected
	---- if searcher text overflows set align right
	---- typing in searcher will open dropdown
	-- playeradded playerremoved teamadded teamremoved
	-- add and remove methods for qol (options = { table.unpack(options) } adnd smth liddat for remove)
	-- zindex and destroy
end
