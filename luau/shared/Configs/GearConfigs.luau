export type GearConfig = {
	ModelName: string,
	Level: number,
	InstallSlots: { string },
}

local GearConfigs: { [string]: GearConfig } = {
	Turbine_I = {
		ModelName = "Turbine_I",
		Level = 1,
		InstallSlots = {
			"Turbine.CenterLeft",
			"Turbine.CenterRight",
		},
	},

	Turbine_II = {
		ModelName = "Turbine_I",
		Level = 2,
		InstallSlots = {
			"Turbine.CenterLeft",
			"Turbine.CenterRight",
		},
	},

	Turbine_III = {
		ModelName = "Turbine_I",
		Level = 3,
		InstallSlots = {
			"Turbine.CenterLeft",
			"Turbine.CenterRight",
			"Turbine.BackLeft",
			"Turbine.BackRight",
		},
	},

	Turbine_IV = {
		ModelName = "Turbine_I",
		Level = 4,
		InstallSlots = {
			"Turbine.CenterLeft",
			"Turbine.CenterRight",
			"Turbine.BackLeft",
			"Turbine.BackRight",
			"Turbine.RightCenter",
		},
	},

	Turbine_V = {
		ModelName = "Turbine_I",
		Level = 5,
		InstallSlots = {
			"Turbine.CenterLeft",
			"Turbine.CenterRight",
			"Turbine.BackLeft",
			"Turbine.BackRight",
			"Turbine.LeftCenter",
			"Turbine.RightCenter",
		},
	},

	Turbine_VI = {
		ModelName = "Turbine_I",
		Level = 6,
		InstallSlots = {
			"Turbine.CenterLeft",
			"Turbine.CenterRight",
			"Turbine.BackLeft",
			"Turbine.BackRight",
			"Turbine.LeftCenter",
			"Turbine.RightCenter",
			"Turbine.BackLeft2",
			"Turbine.BackRight2",
		},
	},

	--/ /-----------------------------------------------/ /--

	Minigun_I = {
		ModelName = "Minigun_I",
		Level = 1,
		InstallSlots = {
			"Minigun.FrontCenter",
		},
	},

	Minigun_II = {
		ModelName = "Minigun_II",
		Level = 2,
		InstallSlots = {
			"Minigun.FrontLeft",
			"Minigun.FrontRight",
		},
	},

	Minigun_III = {
		ModelName = "Minigun_III",
		Level = 3,
		InstallSlots = {
			"Minigun.FrontCenter",
			"Minigun.FrontLeft",
			"Minigun.FrontRight",
		},
	},
}

return table.freeze(GearConfigs)
