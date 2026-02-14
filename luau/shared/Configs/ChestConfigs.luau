export type ChestConfig = {
	AnimationId: string,
	ItemChances: { [string]: number },
}

local ChestConfigs: { [string]: ChestConfig } = {
	BasicChest = {
		AnimationId = "V2",

		ItemChances = {
			--["PoliceHelmet"] = 0.6,
			["SmallCoal"] = 0.4,
			["OakWood"] = 0.4,
			["Mushroom"] = 0.4,

			["GoodSack"] = 0.4,

			["StandartAxe"] = 0.3,

			["WoodenRod"] = 0.3,
			["StrongRod"] = 0.2,

			["GoodChest"] = 0.3,
		},
	},

	GoodChest = {
		AnimationId = "V2",

		ItemChances = {
			["BigCoal"] = 0.3,
			["SunveilWood"] = 0.4,
			["Mushroom"] = 0.4,

			["GoodSack"] = 0.4,

			["ProfessionalAxe"] = 0.2,

			["BasicMagnet"] = 0.3,
			["DiamondMagnet"] = 0.2,

			["StrongRod"] = 0.3,
			["AdminRod"] = 0.05,

			["BasicChest"] = 0.4,
			["AlienChest"] = 0.2,
			["GoldenChest"] = 0.1,
			["SpookyChest"] = 0.1,
		},
	},

	AlienChest = {
		AnimationId = "V3",

		ItemChances = {
			["Mushroom"] = 0.4,

			["GoodSack"] = 0.4,
			["IridiumSack"] = 0.2,
			["SingularSack"] = 0.1,

			["DiamondMagnet"] = 0.5,
			["CosmicMagnet"] = 0.4,

			["AlienChest"] = 0.3,
			["GoldenChest"] = 0.2,
			["SpookyChest"] = 0.1,
		},
	},

	GoldenChest = {
		AnimationId = "V4",

		ItemChances = {
			["Mushroom"] = 0.4,

			["AdminAxe"] = 0.005,

			["GiantSack"] = 0.25,

			["DiamondMagnet"] = 0.3,
			["CosmicMagnet"] = 0.2,
			["RainbowMagnet"] = 0.1,

			["AdminRod"] = 0.3,
			["RainbowRod"] = 0.1,

			["GoodChest"] = 0.4,
			["GoldenChest"] = 0.2,
			["SpookyChest"] = 0.1,
		},
	},

	DiamondChest = {
		AnimationId = "V4",

		ItemChances = {
			["Mushroom"] = 0.4,

			["IridiumSack"] = 0.15,

			["DiamondMagnet"] = 0.5,
			["RainbowMagnet"] = 0.2,

			["StrongRod"] = 0.4,
			["AdminRod"] = 0.25,
			["RainbowRod"] = 0.1,

			["SpookyChest"] = 0.1,
			["DiamondChest"] = 0.1,
		},
	},

	RubyChest = {
		AnimationId = "V4",

		ItemChances = {
			["Mushroom"] = 0.4,

			["InfernalSack"] = 0.3,
			["ShadowSack"] = 0.05,

			["DiamondMagnet"] = 0.3,
			["RainbowMagnet"] = 0.1,

			["SpookyChest"] = 0.1,
			["RubyChest"] = 0.05,
			["ShadowChest"] = 0.01,
		},
	},

	ShadowChest = {
		AnimationId = "V4",

		ItemChances = {
			["Mushroom"] = 0.4,

			["InfernalSack"] = 0.2,
			["ShadowSack"] = 0.1,

			["AdminAxe"] = 0.1,

			["DiamondMagnet"] = 0.3,
			["RainbowMagnet"] = 0.2,

			["AdminRod"] = 0.2,
			["RainbowRod"] = 0.2,

			["SpookyChest"] = 0.1,
			["RubyChest"] = 0.05,
			["ShadowChest"] = 0.01,
			["AngelChest"] = 0.001,
		},
	},

	RainbowChest = {
		AnimationId = "V4",

		ItemChances = {
			["SpookyChest"] = 0.1,
			["AngelChest"] = 0.1,

			["Mushroom"] = 0.1,

			["AdminAxe"] = 0.3,
			["AngelMagnet"] = 0.05,

			["RainbowMagnet"] = 0.4,
			["RainbowAxe"] = 0.4,
			["RainbowRod"] = 0.4,
			["RainbowSack"] = 0.4,
		},
	},

	AngelChest = {
		AnimationId = "V4",

		ItemChances = {
			["RainbowChest"] = 0.1,
			["AngelMushroom"] = 0.1,

			["AngelMagnet"] = 0.4,
			["AngelAxe"] = 0.4,
			["AngelRod"] = 0.4,
			["AngelSack"] = 0.4,
		},
	},

	--/ /-----------------------------------------------/ /--

	SpookyChest = {
		AnimationId = "V4",

		ItemChances = {
			["Mushroom"] = 0.1,

			["SpookyRod"] = 0.4,
			["SpookySack"] = 0.4,
			["SpookyAxe"] = 0.4,
		},
	},
}

return table.freeze(ChestConfigs)
