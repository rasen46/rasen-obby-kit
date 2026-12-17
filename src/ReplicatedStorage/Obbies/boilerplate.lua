-- ROK Boilerplate 

local obbyData = {
	src = {
		-- Client side objects that require a part and has options tied to the part
		Class = {
			Spinner = {},
			Obriter = {},
			OnTouch = {},
			Damager = {},
			Mover = {},
			Spawner = {},
			Morpher = {},
			Button = {},
			Pusher = {},
			Deactivator = {},
			Booster = {},
			Teleporter = {},
			MusicChanger = {},
		},
		
		-- Client side objects that are tied to multiple parts, and has options tied to the those associated
		Group = {
			BeatBlock = {},
			Welded = {},
			Zipline = {},
			XPusher = {},
		},
		
		-- Client side objects that only require a part to function properly
		Type = {
			Desync = {},
			Oneway = {},
			PlayerWeld = {}, -- DEPRECATED, NOT RECOMMENDED TO USE
		},
	},

	_meta = {
		Name = "My obby",             -- the name of the obby, this should be unique or else the initalizer will read the obby as a duplicate if another obbies are initalized with the same name
		Author = "ThatHaloDeveloper", -- the author of the obby, doesnt rlly do anything

		-- dont touch anything past this unless you know what ur doing --
		
		BuildVersion = "1.0.0 alpha (private)", -- defines the version
		WarnIncompatitbility = true,            -- defines if a warning should be displayed in console if versions mismatch

		FFlags = {},
	},
}

return obbyData
