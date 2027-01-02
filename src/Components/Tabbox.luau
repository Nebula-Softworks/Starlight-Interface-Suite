local binder = require("@packages/binder")
local Creator = require("../Utilities/Creator")
local Enums = require("../Utilities/Enums")
local TabboxPage = require("./ElementContainer/TabboxPage")

return function(
	TabboxConfig: {
		Tabs: {
			[any]: string,
		},
		SelectedTab: number | string,
		Column: Enums.GroupboxColumn,
	},
	_Tab,
	Parent,
	Library
)
	local New = function(Class, Properties, Children)
		return Creator:New(Class, Properties, Children, Library)
	end

	if typeof(TabboxConfig.SelectedTab) == "string" then
		TabboxConfig.SelectedTab = table.find(TabboxConfig.Tabs, TabboxConfig.SelectedTab)
	end

	local Tabbox = {
		Type = "Tabbox",

		Column = TabboxConfig.Column,
		Instance = nil,
		Config = TabboxConfig,
		SelectedTab = nil,
		Tabs = {},
	}
	setmetatable(Tabbox.Tabs, {
		__index = function(Tabs, Title)
			for _, Tab in ipairs(Tabs) do
				if Tab.Config.Title == Title then
					return Tab
				end
			end
			return nil
		end,
	})

	Tabbox.Instance = New("Frame", {
		Name = "Tabbox",
		AutomaticSize = Enum.AutomaticSize.None,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 52),
		ZIndex = Library.MainWindow.Instance.ZIndex + 2,
		Parent = Parent,
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 6),
		}),
		New("Frame", {
			Name = "Header",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(6, 6),
			Size = UDim2.fromOffset(200, 24),
		}, {
			New("UIListLayout", {
				Padding = UDim.new(0, 10),
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}),
			New("UIPadding", {
				PaddingLeft = UDim.new(0, 2),
				PaddingTop = UDim.new(0, 1),
			}),
		}),
		New("Frame", {
			Name = "PART_Backdrop",
			Position = UDim2.fromOffset(1, 1),
			Size = UDim2.new(1, -2, 1, -2),
			ZIndex = Library.MainWindow.Instance.ZIndex + 2,
			ThemeData = {
				BackgroundColor3 = "WindowBackground",
			},
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, 6),
			}),
			New("UIStroke", {
				ThemeData = {
					Color = "ElementBackground",
				},
			}),
			New("Frame", {
				Name = "Inner",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, -2, 1, -2),
				ZIndex = Library.MainWindow.Instance.ZIndex + 3,
				ThemeData = {
					BackgroundColor3 = "GroupboxBackground",
				},
			}, {
				New("UICorner", {
					CornerRadius = UDim.new(0, 6),
				}),
			}),
		}),
		New("Frame", {
			Name = "PART_Content",
			AutomaticSize = Enum.AutomaticSize.None,
			Position = UDim2.fromOffset(0, 36),
			Size = UDim2.new(1, 0, 0, 16),
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, 8),
			}),
			New("UIPadding", {
				PaddingBottom = UDim.new(0, 8),
				PaddingLeft = UDim.new(0, 5),
				PaddingRight = UDim.new(0, 5),
			}),
			New("UIPageLayout", {
				Circular = false,
				EasingStyle = Enum.EasingStyle.Exponential,
				TweenTime = 0.2,
				Padding = UDim.new(0, 20),
			}),
		}),
	})
	Tabbox = binder.Wrap(Tabbox, {}, nil, {
		"Type",
	})

	Creator:AddSignal(Library.MainWindow.Instance:GetPropertyChangedSignal("ZIndex"), function()
		-- updating ZIndex cus fuck you roblox Shadows don't work on Sibling ZIndex. fuck u fuck u fuck u roblox
		Tabbox.Instance.ZIndex = Library.MainWindow.Instance.ZIndex + 2
		Tabbox.Instance.Header.ZIndex = Library.MainWindow.Instance.ZIndex + 2
		for _, Tab in pairs(Tabbox.Instance.Header:GetChildren()) do
			if not Tab:IsA("TextButton") then
				continue
			end

			Tab.ZIndex = Library.MainWindow.Instance.ZIndex + 4
		end
		Tabbox.Instance.PART_Backdrop.ZIndex = Library.MainWindow.Instance.ZIndex + 2
		Tabbox.Instance.PART_Backdrop.Inner.ZIndex = Library.MainWindow.Instance.ZIndex + 2
	end)

	function Tabbox:UpdateSize()
		Tabbox:UpdateContentSize()
		Tabbox.Instance.PART_Backdrop.Inner.Visible = false
		Tabbox.Instance.PART_Backdrop.Inner.Size = UDim2.fromOffset(
			Tabbox.Instance.PART_Backdrop.AbsoluteSize.X - 2,
			Tabbox.Instance.PART_Backdrop.AbsoluteSize.Y - 2
		)
		Tabbox.Instance.PART_Backdrop.Inner.Visible = true
	end
	function Tabbox:UpdateContentSize()
		local selectedTab = Tabbox.SelectedTab
		if not selectedTab then
			return
		end

		local content = Tabbox.Instance.PART_Content
		local page = selectedTab.Instances.Page
		local pagePadding = page.UIPadding
		local pageHeight = page.UIListLayout.AbsoluteContentSize.Y
			+ pagePadding.PaddingTop.Offset
			+ pagePadding.PaddingBottom.Offset
		local contentHeight = pageHeight + content.UIPadding.PaddingBottom.Offset
		content.Size = UDim2.new(
			content.Size.X.Scale,
			content.Size.X.Offset,
			0,
			contentHeight
		)
		Tabbox.Instance.Size = UDim2.new(
			Tabbox.Instance.Size.X.Scale,
			Tabbox.Instance.Size.X.Offset,
			0,
			content.Position.Y.Offset + contentHeight
		)
	end
	Creator:AddSignal(Tabbox.Instance.PART_Content:GetPropertyChangedSignal("AbsoluteSize"), Tabbox.UpdateSize)
	Tabbox:UpdateSize()

	function Tabbox:CreateTab(TabTitle, exists)
		local tab = TabboxPage(TabTitle, Tabbox, Library)
		table.insert(Tabbox.Tabs, tab)
		if Tabbox.SelectedTab == nil then
			tab:Select()
		end
		return tab
	end
	for _, Tab in ipairs(TabboxConfig.Tabs) do
		Tabbox:CreateTab(Tab)
	end

	local selectedTab = Tabbox.Tabs[TabboxConfig.SelectedTab]
	if selectedTab then
		selectedTab:Select()
	end

	return Tabbox
end
