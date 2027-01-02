local Starlight = loadstring(game:HttpGet("http://localhost:8642/dist/main.luau"))()
Starlight:Initialise()
Starlight:ToggleWatermark()
Starlight:CreateSubWindow({
	Template = Starlight.Enums.SubWindowTypes.Credits,
	TemplateOptions = {
		Subtitle = "Hello world",
		Cards = {
			{
				Name = "test",
				Description = "testttttttt",
				Tag = { Title = "Pro", Color = Color3.fromRGB(86, 171, 128) },
			},
			{
				Name = "test 222",
				Description = "testttttttt2222222",
				Tag = { Title = "Pro", Color = Color3.fromRGB(171, 128, 86) },
			},
		},
	},
})
Starlight:CreateSubWindow({
	Template = Starlight.Enums.SubWindowTypes.ESPPreview,
	TemplateOptions = {
		Type = Starlight.Enums.EspItemTypes.Player,
	},
})

local Window = Starlight:CreateWindow({
	Title = "Starlight Demo",
	Footer = "https://starlight.best",
	Tags = {
		{ Title = "Pro", Color = Color3.fromRGB(86, 171, 128) },
		{ Title = "Gen2", Color = Color3.fromRGB(171, 86, 92) },
	},
	Subtitle = "bismillah",
})

local Main = Window:CreateTab("Combat")
Window:CreateTab("Visuals"):CreateGroupbox({
	Title = "ESP",
	Column = Starlight.Enums.GroupboxColumns.Left,
})
Window:CreateTab("World")
Window:CreateTab("Character")
Window:CreateTab("Exploits"):SetHeaderBox(
	"Patched!",
	"67777 we are not responsible for bans for htis as this got patched or smth idk idk idk",
	Color3.fromRGB(171, 86, 92)
)
Window:CreateTab("Webhook")
Window:CreateTab("Config")
Main:SetHeaderBox(
	"Test",
	"cool description cool description cool description cool description cool description cool description cool description cool description cool description cool description cool description cool description cool description cool description cool description cool description cool description cool description "
)
local Groupbox = Main:CreateGroupbox({
	Title = "Groupbox",
	Column = Starlight.Enums.GroupboxColumns.Left,
})
local grp = Main:CreateGroupbox({
	Title = "Groupbox2",
	Column = Starlight.Enums.GroupboxColumns.Right,
})

local Toggle = Groupbox:CreateToggle({
	Name = "Example Toggle",
	CurrentValue = false,
})
Toggle.OnChecked:Connect(function(v)
	print(v)
end)
Groupbox:CreateToggle({
	Name = "Example Toggle",
	CurrentValue = true,
	Tooltip = "VERY COOL TOGGLE",
})
Groupbox:CreateToggle({
	Name = "Disabled Toggle",
	CurrentValue = false,
	Enabled = false,
})
grp:CreateToggle({
	Name = "Silent Aim",
	CurrentValue = false,
	Enabled = false,
})
local Toggle2 = Groupbox:CreateToggle({
	Name = "Bind Toggle",
	CurrentValue = false,
})
Toggle2.OnChecked:Connect(function(v)
	print("Bind:" .. tostring(v))
end)
Toggle2:CreateInputBind({
	CurrentValue = nil,
	Mode = Starlight.Enums.KeybindTypes.Toggle,
})
local Toggle3 = Groupbox:CreateToggle({
	Name = "Bind Hold Toggle",
	CurrentValue = true,
})
Toggle3.OnChecked:Connect(function(v)
	print("Bind:" .. tostring(v))
end)
Toggle3:CreateInputBind({
	CurrentValue = Enum.KeyCode.J,
	Mode = Starlight.Enums.KeybindTypes.Hold,
})

local Toggle4 = Groupbox:CreateToggle({
	Name = "Color Toggle",
	CurrentValue = false,
})
Toggle4:CreateColorPicker({
	CurrentValue = Color3.new(0, 1, 0),
})
Toggle4:CreateColorPicker({
	CurrentValue = Color3.new(0, 1, 0),
	Transparency = 0.5,
}).ColorChanged
	:Connect(function(v)
		--print(v)
	end)

local unlockToggle = grp:CreateToggle({
	Name = "Unlock elements",
	CurrentValue = false,
})
unlockToggle:CreateColorPicker({
	CurrentValue = Color3.new(1, 0.2, 0.2),
})

local grp2 = grp:CreateDependencyBox(unlockToggle.Config, true)
unlockToggle.OnChecked:Connect(function(v)
	grp2:UpdateVisibility(v)
end)

grp2:CreateLabel({
	Text = "Im a basic label",
})

local slider = Groupbox:CreateSlider({
	Name = "Slider",
	Range = {
		0,
		30,
		100,
	},
	Increment = 1,
	Suffix = "Bananas",
	HideMax = false,
	Snapping = false,
	CurrentValue = 0,
})
slider.ValueChanged:Connect(function(v)
	print(v)
end)
local slider2 = grp2:CreateSlider({
	Name = "Slider 2",
	Range = {
		0,
		700,
		1000,
	},
	Increment = 25,
	Suffix = nil,
	HideMax = true,
	Snapping = true,
	CurrentValue = 990,
})
slider2.ValueChanged:Connect(function(v)
	print(v)
end)

grp2:CreateLabel({
	Text = "Label with text in it so coolLabel with text in it so coolLabel with text in it so coolLabel with text in it so coolLabel with text in it so coolLabel with text in it so coolLabel with text in it so coolLabel with text in it so coolLabel with text in it so cool",
})

grp2:CreateInput({
	Name = "Input",
	PlaceholderText = "say wallahi bro",
	CurrentValue = "nyahh",
	MaxCharacters = 12,
	ClearOnInputReturn = true,
})

Groupbox:CreateDropdown({
	Name = "Dropdown",
	MaxSelectedOptions = 4,
	MinSelectedOptions = 2,
	AllowSearch = true,
	PlaceholderText = "Choose a fruit",
	CurrentValue = {},
	Options = { "Banana", "Apple", "Pear", "Strawberry", "Watermelon", "Mango", "Kiwi", "Grape", "Orange" },
})
Groupbox:CreateImage({
	Image = 78881404248017,
	AspectRatio = 0.78,
})

local viewport = grp2:CreateViewport({
	Object = Instance.new("Part"),
	Clone = true,
	Interactive = true,
	AutoFocus = true,
	Height = 1,
	HeightMethod = Starlight.Enums.HeightMethods.AspectRatio,
})
viewport:Focus()

grp2:CreateButton({
	Name = "Button test",
})

local btn = Groupbox:CreateButton({
	Name = "Button test",
})
btn.Clicked:Connect(function()
	Starlight:Notify({
		Title = "Clicked!",
	})
end)
btn.Clicked:Once(function()
	Starlight:Notify({
		Title = "Can bind once connections too",
	})
end)

local btn2 = Groupbox:CreateButton({
	Name = "Button test",
	DoubleClick = true,
})
btn2.Clicked:Connect(function()
	Starlight:Notify({
		Title = "(Double) Clicked!",
	})
end)

btn2:CreateButton({
	Name = "Sub buttonmnn",
}).Clicked
	:Connect(function()
		Starlight:Notify({
			Title = "subbb",
		})
	end)

local tabbox = Main:CreateTabbox({
	Tabs = {
		"Tab1",
	},
	Column = Starlight.Enums.GroupboxColumns.Right,
})
local box = tabbox:CreateTab("Tab2")
box:CreateToggle({
	Name = "Example Toggle",
	CurrentValue = false,
})
tabbox.Tabs.Tab1:CreateToggle({
	Name = "Example Toggle2",
	CurrentValue = false,
})
tabbox.Tabs.Tab1:CreateToggle({
	Name = "Example Toggle3",
	CurrentValue = false,
})
