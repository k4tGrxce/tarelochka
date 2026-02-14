export type LakeConfig = {
	Tier: number,
	ItemChances: { [string]: number },
}

local LakeConfigs: { [string]: LakeConfig } = {
	Ocean = {
		Tier = 1,
		ItemChances = {
			Coins = 0.20,
			Diamond = 0.04,

			SmallCoal = 0.82,
			BigCoal = 0.64,

			OakWood = 0.75,
			SunveilWood = 0.42,
			FrozenWood = 0.58,
			SpookyWood = 0.21,

			Meat = 0.90,
			Marsel = 0.88,
			Mushroom = 0.52,
			AngelMushroom = 0.008,
		},
	},

	V1 = {
		Tier = 1,
		ItemChances = {
			SmallCoal = 0.82,
			BigCoal = 0.64,

			OakWood = 0.75,
			SunveilWood = 0.42,

			BasicChest = 0.33,
			GoodChest = 0.24,
			AlienChest = 0.12,
			GoldenChest = 0.10,

			Coins = 0.20,
			Diamond = 0.04,

			Meat = 0.90,
			Marsel = 0.88,
			Mushroom = 0.52,
		},
	},

	V2 = {
		Tier = 2,
		ItemChances = {
			Coins = 0.20,
			Diamond = 0.04,

			SmallCoal = 0.82,
			BigCoal = 0.64,

			DiamondChest = 0.07,
			RubyChest = 0.06,
			ShadowChest = 0.03,
			RainbowChest = 0.015,
			AngelChest = 0.009,
			SpookyChest = 0.005,

			SunveilWood = 0.42,
			SpookyWood = 0.21,

			AngelMushroom = 0.008,
		},
	},

	V3 = {
		Tier = 3,
		ItemChances = {
			Coins = 0.20,
			Diamond = 0.04,

			SmallCoal = 0.82,
			BigCoal = 0.64,

			DiamondChest = 0.07,
			RainbowChest = 0.015,
			AngelChest = 0.009,

			FrozenWood = 0.58,

			AngelMushroom = 0.008,
		},
	},
}

return table.freeze(LakeConfigs)
