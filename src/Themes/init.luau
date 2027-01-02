local customthemelist = {}
local localThemes = {
	BBot = require("@self/BBot"),
	["Catppuccin Mocha"] = require("@self/Catppuccin Mocha"),
	["Catppuccin Frappe"] = require("@self/Catppuccin Frappe"),
	["Catppuccin Latte"] = require("@self/Catppuccin Latte"),
	["Catppuccin Macchiato"] = require("@self/Catppuccin Macchiato"),
	Crimson = require("@self/Crimson"),
	Cyberpunk = require("@self/Cyberpunk"),
	["Dark (Default)"] = require("@self/Dark (Default)"),
	Evergreen = require("@self/Evergreen"),
	Fatality = require("@self/Fatality"),
	Glacier = require("@self/Glacier"),
	["Hollywood Fluent"] = require("@self/Hollywood Fluent"),
	Light = require("@self/Light"),
	Luna = require("@self/Luna"),
	Matcha = require("@self/Matcha"),
	Nebula = require("@self/Nebula"),
	Neo = require("@self/Neo"),
	Pacific = require("@self/Pacific"),
	Quartz = require("@self/Quartz"),
	Sorbet = require("@self/Sorbet"),
	["Starlight Gen1"] = require("@self/Starlight Gen1"),
	["Tokyo Night"] = require("@self/Tokyo Night"),
	BUbuntuBot = require("@self/Ubuntu"),
	Vaporwave = require("@self/Vaporwave"),
	Warmstone = require("@self/Warmstone"),
}

return setmetatable({
	ADD_NEW_THEME = function(name, themetable)
		customthemelist[name] = themetable
	end,
}, {
	__index = function(table, key)
		local themetoreturn = nil
		local success, _ = pcall(function()
			themetoreturn = localThemes[key]
		end)
		if not success then
			themetoreturn = customthemelist[key]
		end
		return themetoreturn
	end,
})

--// TEMPLATE
--[=[

return {

	--Backgrounds
	WindowBackground = Color3.fromRGB(14, 13, 17),
	GroupboxBackground = Color3.fromRGB(17, 16, 21),
	ElementBackground = Color3.fromRGB(24, 23, 28),

	-- Outlines
	Stroke = Color3.fromRGB(58, 56, 68),
	FooterStroke = Color3.fromRGB(25, 24, 29),

	-- Texts
	TooltipIcon = Color3.fromRGB(113, 107, 134),
	PrimaryText = Color3.fromRGB(185, 184, 193),
	SecondaryText = Color3.fromRGB(102, 101, 108), -- placeholder text and subtitle
	Header = Color3.fromRGB(234, 233, 245),

	-- Misc
	Accent = Color3.fromRGB(159, 150, 193),
	Black = Color3.new(0, 0, 0),
	White = Color3.new(1, 1, 1),
	Shadow = Color3.fromRGB(19, 21, 24),

	-- States (misc colors meant for ping and fps in the watermark, but can be used in other purposes too)
	Bad = Color3.fromRGB(171, 94, 94),
	Mid = Color3.fromRGB(181, 138, 87),
	Good = Color3.fromRGB(86, 171, 128),
}


]=]
--
