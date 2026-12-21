local binder = require("@packages/binder")
local Creator = require("../Utilities/Creator")
local utilities = require("../Utilities")
local services = require("../Utilities/Services")

return function(
	Config: {
		Name: string,
		ClearOnInputFocus: boolean?,
		ClearOnInputReturn: boolean?,
		AllowSymbols: boolean?,
		AllowAlphabet: boolean?,
		AllowNumbers: boolean?,
		RequireEnter: boolean?,
		MaxCharacters: number?,
		PlaceholderText: string?,
		CurrentValue: string,
		Callback: ((number) -> any?)?,

		ConfigFlag: any?,
		IgnoreConfig: boolean?,
	},
	Container,
	Library
)
	local New = function(Class, Properties, Children)
		Creator:New(Class, Properties, Children, Library)
	end

	if Config.AllowSymbols == nil then
		Config.AllowSymbols = true
	end
	if Config.AllowNumbers == nil then
		Config.AllowNumbers = true
	end
	if Config.AllowAlphabet == nil then
		Config.AllowAlphabet = true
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

	local Input = {
		Type = "Input",

		TextChanged = {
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
	function Input.TextChanged:Fire(...)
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

	Input.TextChanged = binder.Wrap(Input.TextChanged, {}, nil, { "Wait", "Connect", "Once", "Fire" })
	Input = binder.Wrap(Input, {}, nil, { "Type" })
	local currentCallbackConnection = nil
	Input.Config = binder.Wrap(Input.Config, {
		Name = function(value: string)
			Input.Instance.Text = value
		end,
		PlaceholderText = function(value: string?)
			Input.Instance.Input.Header.PlaceholderText = value or ""
		end,
		ClearOnInputFocus = function(value: boolean?)
			Input.Instance.Input.Header.ClearTextOnFocus = value or false
		end,
		CurrentValue = function(value: string)
			local hasError = Input.TextChanged:Fire(value or "")
			if hasError then
				Toggle.Instance.Text = "Callback Error"
				services.TweenService
					:Create(
						Input.Instance,
						TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
						{ BackgroundTransparency = 0.7 }
					)
					:Play()
				task.delay(1.5, function()
					Toggle.Instance.Text = Input.Config.Name
					services.TweenService
						:Create(
							Input.Instance,
							TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
							{ BackgroundTransparency = 1 }
						)
						:Play()
				end)
			end

			if not Input.Instance.Input.Header:IsFocused() then
				Input.Instance.Input.Header.Text = value or ""
			end
		end,
		Callback = function(value: (string) -> any?)
			if currentCallbackConnection then
				currentCallbackConnection:Disconnect()
			end
			currentCallbackConnection = Input.TextChanged:Connect(value)
		end,
	})

	Input.Instance = New("TextLabel", {
		Name = "INPUT_" .. Input.Config.Name,
		Parent = Container.ElementContainer,

		Size = UDim2.fromOffset(100, 54),
		ZIndex = Library.Windows.MainWindow.Instance.ZIndex + 3,
		FontFace = Font.new("rbxasset://fonts/families/Inter.json", Enum.FontWeight.Bold),
		TextYAlignment = Enum.TextYAlignment.Top,
		ThemeData = {
			BackgroundColor3 = "Bad", -- error handling
			TextColor3 = "PrimaryText",
		},
		Text = Input.Config.Name,
	}, {
		New("UIPadding", {
			PaddingLeft = UDim.new(0, -2),
			PaddingRight = UDim.new(0, 4),
			PaddingTop = UDim.new(0, 4),
		}),

		New("Frame", {
			Name = "Input",
			BackgroundTransparency = 0.65,
			Position = UDim2.fromOffset(1, 20),
			Size = UDim2.new(1, -2, 0, 28),
			ZIndex = Library.Windows.MainWindow.Instance.ZIndex + 3,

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

			New("Folder", {
				Name = "HoverFX",
			}, {
				New("Frame", {
					Name = "Brighten",
					BackgroundTransparency = 1, -- 0.95,
					Position = UDim2.fromOffset(-8, -6),
					Size = UDim2.new(1, 16, 1, 14),
					ZIndex = Library.Windows.MainWindow.Instance.ZIndex + 4,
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
					AnchorPoint = Vector2.new(0, 1),
					Position = UDim2.new(0, -8, 1, -6),
					Size = UDim2.fromOffset(0, 2),
					ZIndex = Library.Windows.MainWindow.Instance.ZIndex + 4,
					ThemeData = {
						BackgroundColor3 = "Accent",
					},
				}),
			}),

			New("TextBox", {
				Name = "Header",
				AnchorPoint = Vector2.new(0, 0.5),
				ClearTextOnFocus = Input.Config.ClearOnInputFocus or false,
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.new(1, 0, 0, 20),
				ZIndex = Library.Windows.MainWindow.Instance.ZIndex + 5,
				PlaceholderText = Input.Config.PlaceholderText or "",
				Text = Input.Config.CurrentValue or "",
				ThemeData = {
					PlaceholderColor3 = "SecondaryText",
					TextColor3 = "PrimaryText",
				},
			}),
		}),
	})

	binder.Apply(Config, Input.Config)

	Creator:AddSignal((Input.Instance.Input :: Frame).MouseEnter, function()
		services.TweenService
			:Create(
				Input.Instance.Input.HoverFX.Brighten,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					BackgroundTransparency = 0.95,
				}
			)
			:Play()
		services.TweenService
			:Create(
				Input.Instance.Input.UIStroke,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					Transparency = 0,
				}
			)
			:Play()
	end)
	Creator:AddSignal((Input.Instance.Input :: Frame).MouseLeave, function()
		services.TweenService
			:Create(
				Input.Instance.Input.HoverFX.Brighten,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					BackgroundTransparency = 1,
				}
			)
			:Play()
		services.TweenService
			:Create(
				Input.Instance.Input.UIStroke,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					Transparency = 0.5,
				}
			)
			:Play()
	end)

	Creator:AddSignal((Input.Instance.Input.Header :: TextBox).Focused, function()
		services.TweenService
			:Create(
				Input.Instance.Input.HoverFX.Underline,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					Size = UDim2.new(1, 16, 0, 2),
				}
			)
			:Play()
	end)
	Creator:AddSignal((Input.Instance.Input :: TextBox).FocusLost, function()
		services.TweenService
			:Create(
				Input.Instance.Input.HoverFX.Underline,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					Size = UDim2.fromOffset(0, 2),
				}
			)
			:Play()
	end)

	Creator:AddSignal(Input.Instance.Input.Header:GetPropertyChangedSignal("Text"), function()
		if (tonumber(Input.Config.MaxCharacters) or 0) < 0 then
			if (#Input.Instance.Input.Header.Text - 1) == Input.Config.MaxCharacters then
				Input.Instance.Input.Header.Text = Input.Instance.Input.Header.Text:sub(1, Input.Config.MaxCharacters)
				return
			end
		end

		local filter
		if not Input.Config.AllowAlphabet and not Input.Config.AllowNumbers and not Input.Config.AllowSymbols then
			filter = ""
		else
			filter = Input.Instance.Input.Header.Text:gsub(
				`[^%s{Input.Config.AllowAlphabet and "%a" or ""}{Input.Config.AllowNumbers and "0-9.%-" or ""}{Input.Config.AllowSymbols and "%s" or ""}]`,
				""
			)
		end
		if Input.Instance.Input.Header.Text ~= filter then
			Input.Instance.Input.Header.Text = filter
			return
		end

		if Input.Instance.Input.Header.TextBounds.X >= Input.Instance.Input.Header.AbsoluteSize.X then
			Input.Instance.Input.Header.TextXAlignment = Enum.TextXAlignment.Right
		else
			Input.Instance.Input.Header.TextXAlignment = Enum.TextXAlignment.Left
		end

		if Input:IsFocused() and not Input.Config.RequireEnter then
			Input.Config.CurrentValue = Input.Instance.Input.Header.Text
		end
	end)
	Creator:AddSignal((Input.Instance.Input.Header :: TextBox).FocusLost, function(Enter)
		if Enter and Input.Config.RequireEnter then
			Input.Config.CurrentValue = Input.Instance.Input.Header.Text
		end
		if Input.Config.ClearOnInputReturn then
			Input.Instance.Input.Header.Text = ""
		end
	end)

	local zindexupd = Creator:AddSignal(
		Library.Windows.MainWindow.Instance:GetPropertyChangedSignal("ZIndex"),
		function()
			-- updating ZIndex cus fuck you roblox Shadows don't work on Sibling ZIndex. fuck u fuck u fuck u roblox
			Input.Instance.ZIndex = Library.Windows.MainWindow.Instance.ZIndex + 3
			Input.Instance.Input.ZIndex = Library.Windows.MainWindow.Instance.ZIndex + 3
			Input.Instance.Input.HoverFX.Brighten.ZIndex = Library.Windows.MainWindow.Instance.ZIndex + 4
			Input.Instance.Input.HoverFX.Underline.ZIndex = Library.Windows.MainWindow.Instance.ZIndex + 4
			Input.Instance.Input.Header.ZIndex = Library.Windows.MainWindow.Instance.ZIndex + 5
		end
	)

	function Input:CaptureFocus()
		return Input.Instance.Input.Header:CaptureFocus()
	end
	function Input:IsFocused(): boolean
		return Input.Instance.Input.Header:IsFocused()
	end
	function Input:ReleaseFocus()
		return Input.Instance.Input.Header:ReleaseFocus()
	end

	function Input:Destroy()
		Input.Instance:Destroy()
		zindexupd:Disconnect()
		Input = nil
	end

	return Input
end
