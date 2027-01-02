-- so we only have to run require("..whateverpath../Elements") to access all of them rather then require("Elements/Button"), require("Elements/Toggle") for all etc
return {
	Toggle = require("@self/Toggle"),
	Button = require("@self/Button"),
	ColorPicker = require("@self/ColorPicker"),
	Dropdown = require("@self/Dropdown"),
	Input = require("@self/Input"),
	Keybind = require("@self/Keybind"),
	Label = require("@self/Label"),
	Image = require("@self/Image"),
	Passthrough = require("@self/Passthrough"),
	Slider = require("@self/Slider"),
	Viewport = require("@self/Viewport"),
}

-- for every element while you can use the Callback property, its recommended to just use :Connect and :Disconnect on your own on the element's event properties
-- this offers alot more customisability and direct-ness compared to a function property.
-- But of course you can use callback, and changing the callback property dynamically will update the function.
