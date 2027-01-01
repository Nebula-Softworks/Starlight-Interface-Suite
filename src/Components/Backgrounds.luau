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
	local Snowfall = Creator:New("Frame", {
		Name = "Snowfall",
		Visible = true,
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(-1, -1),
		Size = UDim2.fromScale(2, 2),
		ZIndex = -10000 + 1,
		Parent = Holder,
	}, nil, Library)
	Creator:New("ParticleEmitter2D", {
		Enabled = true,
		Parent = Snowfall,
		ZIndex = -10000 + 1,
		Blend = 1,
		Color = ColorSequence.new(Color3.new(1, 1, 1)),
		TextureContent = Content.fromUri(imageparser.GetAsset("SnowfallBackground")),
		Size = NumberSequence.new(107),
		EmissionAngle = 180,
		EmissionSpread = Vector2.new(0, -1),
		Rate = 28,
		Speed = NumberRange.new(300),
		Transparency = NumberSequence.new(0.3),
	}, nil, Library)

	local BlurBG = Creator:New("Frame", {
		Name = "BlurBackground",
		Visible = true,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = -10000 - 1,
		Parent = Holder,
	}, nil, Library)
	Creator:New("UIBlur", {
		Name = "Blur",
		Enabled = true,
		Parent = BlurBG,
		Strength = Enum.UIBlurStrength.Medium,
		Color = Color3.fromRGB(255, 255, 255),
	}, nil, Library)

	return {
		Darkener = Darkener,
		Snowfall = Snowfall,
		Blur = BlurBG,
	}
end
