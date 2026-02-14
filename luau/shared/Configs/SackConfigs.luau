export type SackConfig = {
	Fireable: boolean,
	Capacity: number,
}

local SackConfigs: { [string]: SackConfig } = {
	OldSack = {
		Fireable = false,
		Capacity = 5,
	},

	GoodSack = {
		Fireable = false,
		Capacity = 10,
	},

	InfernalSack = {
		Fireable = true,
		Capacity = 15,
	},

	GiantSack = {
		Fireable = false,
		Capacity = 20,
	},

	ChameleonSack = {
		Fireable = false,
		Capacity = 25,
	},

	IridiumSack = {
		Fireable = false,
		Capacity = 30,
	},

	SingularSack = {
		Fireable = false,
		Capacity = 50,
	},

	ShadowSack = {
		Fireable = false,
		Capacity = 100,
	},

	RainbowSack = {
		Fireable = true,
		Capacity = 1_000,
	},

	AngelSack = {
		Fireable = true,
		Capacity = 100_000,
	},

	--/ /-----------------------------------------------/ /--

	SpookySack = {
		Fireable = true,
		Capacity = 150,
	},
}

return table.freeze(SackConfigs)
