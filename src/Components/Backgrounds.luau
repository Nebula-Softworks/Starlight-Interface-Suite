local services = require("../Utilities/Services")
local Creator = require("../Utilities/Creator")
local _Acrylic = require("../Acrylic")
local imageparser = require("../Utilities/ImageParser")

return function(GUI: ScreenGui, Library)
	local Holder = Creator:New("Folder", {
		Name = "BackgroundFX",
		Parent = GUI,
	}, nil, Library)

	local Darkener = Creator:New("Frame", {
		Name = "Background",
		Visible = true,
		BackgroundTransparency = 0.2,
		Size = UDim2.fromScale(1, 1),
		ZIndex = -10000,
		Parent = Holder,
		ThemeData = {
			BackgroundColor3 = "WindowBackground",
		},
	}, nil, Library)
	local Snowfall = Creator:New("ImageLabel", {
		Name = "Snowfall",
		Visible = true,
		Position = UDim2.fromScale(-1, -1),
		Size = UDim2.fromScale(2, 2),
		ZIndex = -10000 + 1,
		Parent = Holder,
		Image = imageparser.GetAsset("SnowfallBackground"),
		ImageTransparency = 0.7,
		ScaleType = Enum.ScaleType.Crop,
		ThemeData = {
			ImageColor3 = "White",
		},
	}, nil, Library)

	services.TweenService
		:Create(
			Snowfall,
			TweenInfo.new(7, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, false),
			{ Position = UDim2.fromScale(0, 0.05) }
		)
		:Play()

	local BlurBG = Creator:New("Frame", {
		Name = "BlurBackground",
		Visible = true,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = -10000 - 1,
		Parent = Holder,
	}, nil, Library)
	local Blur = Creator:New("UIBlur", {
		Name = "Blur",
		Enabled = true,
		Parent = BlurBG,
		Strength = Enum.UIBlurStrength.Medium,
		Color = Color3.fromRGB(255, 255, 255),
	}, nil, Library)

	return {
		Darkener = Darkener,
		Snowfall = Snowfall,
		Blur = Blur,
	}
end
