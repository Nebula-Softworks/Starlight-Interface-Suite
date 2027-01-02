local ElementModule = {}
ElementModule.__index = ElementModule

local function getElements()
	return require("../Elements")
end

function ElementModule:CreateButton(...)
	local Elements = getElements()
	local Button = Elements.Button(..., self, self.Library)
	table.insert(self.Elements, Button)
	return Button
end

function ElementModule:CreateToggle(...)
	local Elements = getElements()
	local Toggle = Elements.Toggle(..., self, self.Library)
	table.insert(self.Elements, Toggle)
	return Toggle
end

function ElementModule:CreateSlider(...)
	local Elements = getElements()
	local Slider = Elements.Slider(..., self, self.Library)
	table.insert(self.Elements, Slider)
	return Slider
end

function ElementModule:CreateInput(...)
	local Elements = getElements()
	local Input = Elements.Input(..., self, self.Library)
	table.insert(self.Elements, Input)
	return Input
end

function ElementModule:CreateDropdown(...)
	local Elements = getElements()
	local Dropdown = Elements.Dropdown(..., self, self.Library)
	table.insert(self.Elements, Dropdown)
	return Dropdown
end

function ElementModule:CreateLabel(...)
	local Elements = getElements()
	local Label = Elements.Label(..., self, self.Library)
	table.insert(self.Elements, Label)
	return Label
end

function ElementModule:CreateImage(...)
	local Elements = getElements()
	local Image = Elements.Image(..., self, self.Library)
	table.insert(self.Elements, Image)
	return Image
end

function ElementModule:CreateViewport(...)
	local Elements = getElements()
	local Viewport = Elements.Viewport(..., self, self.Library)
	table.insert(self.Elements, Viewport)
	return Viewport
end

function ElementModule:CreatePassthrough(...)
	local Elements = getElements()
	local Passthrough = Elements.Passthrough(..., self, self.Library)
	table.insert(self.Elements, Passthrough)
	return Passthrough
end

function ElementModule:CreateDependencyBox(state)
	local DependencyBoxModule = require("@self/DependencyBox")
	local DependencyBox = DependencyBoxModule(state, self, self.Library, ElementModule)
	table.insert(self.Elements, DependencyBox)
	return DependencyBox
end

return ElementModule
