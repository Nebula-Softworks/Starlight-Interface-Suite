local binder = require("@packages/binder")
local Creator = require("../../Utilities/Creator")
local services = require("../../Utilities/Services")
local ElementContainer = require("./")

return function(Title: string, Tabbox, Library)
	local New = function(Class, Properties, Children)
		return Creator:New(Class, Properties, Children, Library)
	end

	local Tab = setmetatable({
		Instances = {},
		Config = { Title = Title },
		ElementContainer = nil,
		Elements = {},
		Library = Library,
		Type = "TabboxPage",
	}, ElementContainer)
	Tab = binder.Wrap(Tab, {}, nil, { "Type" })

	Tab.Instances.Navigator = New("TextButton", {
		Name = "Tab_" .. Title,
		Parent = Tabbox.Instance.Header,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 22),
		ZIndex = Library.MainWindow.Instance.ZIndex + 4,
		FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.SemiBold),
		TextSize = 12,
		Text = Title,
		TextTransparency = 0.1,
		ThemeData = {
			BackgroundColor3 = "Accent",
			TextColor3 = "PrimaryText",
		},
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 4),
		}),
		New("UIPadding", {
			PaddingLeft = UDim.new(0, 6),
			PaddingRight = UDim.new(0, 6),
		}),
		New("UIStroke", {
			Thickness = 1.5,
			Transparency = 1,
			ThemeData = {
				Color = "Accent",
			},
		}),
	})
	Tab.Instances.Page = New("Frame", {
		Name = "Tab_" .. Title,
		Parent = Tabbox.Instance.PART_Content,
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 0),
		ZIndex = Library.MainWindow.Instance.ZIndex + 3,
	}, {
		New("UIListLayout", {
			Padding = UDim.new(0, 5),
			HorizontalFlex = Enum.UIFlexAlignment.Fill,
		}),
		New("UIPadding", {
			PaddingTop = UDim.new(0, 6),
			PaddingBottom = UDim.new(0, 6),
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 2),
		}),
	})
	Tab.ElementContainer = Tab.Instances.Page
	Creator:AddSignal(Tab.Instances.Page.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
		if Tabbox.SelectedTab == Tab then
			Tabbox:UpdateContentSize()
		end
	end)

	Tab.Config = binder.Wrap(Tab.Config, {
		Title = function(newTitle)
			Tab.Instances.Page.Name = "Tab_" .. newTitle
			Tab.Instances.Navigator.Name = "Tab_" .. newTitle
			Tab.Instances.Navigator.Text = newTitle
		end,
	})

	Creator:AddSignal(Library.MainWindow.Instance:GetPropertyChangedSignal("ZIndex"), function()
		-- updating ZIndex cus fuck you roblox Shadows don't work on Sibling ZIndex. fuck u fuck u fuck u roblox
		Tab.Instances.Page.ZIndex = Library.MainWindow.Instance.ZIndex + 2
	end)

	function Tab:Select()
		Tabbox.Instance.PART_Content.UIPageLayout:JumpTo(Tab.Instances.Page)
		Tabbox.SelectedTab = Tab
		Tabbox:UpdateContentSize()
		Creator:AddThemeObject(Tab.Instances.Navigator, { BackgroundColor3 = "Accent", TextColor3 = "Accent" }, Library)
		services.TweenService
			:Create(
				Tab.Instances.Navigator,
				TweenInfo.new(0.4, Enum.EasingStyle.Exponential),
				{ BackgroundTransparency = 0.8 }
			)
			:Play()
		services.TweenService
			:Create(
				Tab.Instances.Navigator.UIStroke,
				TweenInfo.new(0.4, Enum.EasingStyle.Exponential),
				{ Transparency = 0.78 }
			)
			:Play()
		for _, OtherTab in pairs(Tabbox.Tabs) do
			if OtherTab == Tab then
				continue
			end
			Creator:AddThemeObject(
				OtherTab.Instances.Navigator,
				{ BackgroundColor3 = "Accent", TextColor3 = "PrimaryText" },
				Library
			)
			services.TweenService
				:Create(
					OtherTab.Instances.Navigator,
					TweenInfo.new(0.4, Enum.EasingStyle.Exponential),
					{ BackgroundTransparency = 1 }
				)
				:Play()
			services.TweenService
				:Create(
					OtherTab.Instances.Navigator.UIStroke,
					TweenInfo.new(0.4, Enum.EasingStyle.Exponential),
					{ Transparency = 1 }
				)
				:Play()
		end
		Tabbox:UpdateSize()
	end
	Creator:AddSignal(Tab.Instances.Navigator.MouseButton1Click, Tab.Select)

	return Tab
end
