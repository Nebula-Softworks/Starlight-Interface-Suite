export type SubWindowType = number
export type GroupboxColumn = number
export type KeyService = number
export type KeybindType = number
export type GetKeyType = number
export type EspItemType = number
export type HeightMethod = number
export type DropdownPreset = number
export type NotificationAlignment = number

export type SubWindowTypes = {
	Custom: SubWindowType,
	GridPicker: SubWindowType,
	ESPPreview: SubWindowType,
	Credits: SubWindowType,
}

export type GroupboxColumns = {
	Left: GroupboxColumn,
	Right: GroupboxColumn,
}

export type KeyServices = {
	Luarmor: KeyService,
	Pelican: KeyService,
	Junkie: KeyService,
	Platoboost: KeyService,
}

export type KeybindTypes = {
	Always: KeybindType,
	Toggle: KeybindType,
	Hold: KeybindType,
	Never: KeybindType,
	Sync: KeybindType,
}

export type GetKeyTypes = {
	Discord: GetKeyType,
	Link: GetKeyType,
}

export type EspItemTypes = {
	Player: EspItemType,
	Fixed: EspItemType,
	Custom: EspItemType,
}

export type HeightMethods = {
	Absolute: HeightMethod,
	AspectRatio: HeightMethod,
}

export type DropdownPresets = {
	None: nil,
	Players: DropdownPreset,
	Teams: DropdownPreset,
}

export type NotificationAlignments = {
	Top: NotificationAlignment,
	Bottom: NotificationAlignment,
}

return {

	SubWindowTypes = {
		Custom = 0,
		Credits = 1,
		GridPicker = 2,
		ESPPreview = 3,
	},

	GroupboxColumns = {
		Left = 1,
		Right = 2,
	},

	KeyServices = {
		Luarmor = 0,
		Pelican = 1,
		Junkie = 2,
		Platoboost = 3,
	},

	KeybindTypes = {
		Always = "Always",
		Toggle = "Toggle",
		Hold = "Hold",
		Never = "Never",
	},

	GetKeyTypes = {
		Discord = 0,
		Link = 1,
	},

	EspItemTypes = {
		Player = 0,
		Fixed = 1,
		Custom = 2,
	},

	HeightMethods = {
		Absolute = 0,
		AspectRatio = 1,
	},

	DropdownPresets = {
		None = nil,
		Players = 0,
		Teams = 1,
	},

	NotificationAlignments = {
		Top = 0,
		Bottom = 1,
	},
}
