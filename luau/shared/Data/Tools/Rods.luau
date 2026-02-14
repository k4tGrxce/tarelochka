export type RodLevelConfig = {
	RequiredXP: number,
}

export type RodConfig = {
	CastDistance: number,
	CastPower: number, -- [40, 400]
	Luck: number,
	Tier: number,

	LevelCount: number,
	BaseXP: number,
	Scale: number,
}

local Rods: { [string]: RodConfig } = {
	WoodenRod = {
		CastDistance = 25,
		CastPower = 35,
		Luck = 1,
		Tier = 1,

		LevelCount = 10,
		BaseXP = 100,
		Scale = 1.3,
	},

	StrongRod = {
		CastDistance = 30,
		CastPower = 40,
		Luck = 1.2,
		Tier = 2,

		LevelCount = 30,
		BaseXP = 100,
		Scale = 1.3,
	},

	SpookyRod = {
		CastDistance = 35,
		CastPower = 45,
		Luck = 1.5,
		Tier = 3,

		LevelCount = 50,
		BaseXP = 100,
		Scale = 1.3,
	},

	AdminRod = {
		CastDistance = 45,
		CastPower = 55,
		Luck = 1.7,
		Tier = 4,

		LevelCount = 70,
		BaseXP = 100,
		Scale = 1.3,
	},

	RainbowRod = {
		CastDistance = 90,
		CastPower = 60,
		Luck = 2,
		Tier = 8,

		LevelCount = 100,
		BaseXP = 100,
		Scale = 1.3,
	},

	AngelRod = {
		CastDistance = 120,
		CastPower = 75,
		Luck = 2.5,
		Tier = 9,

		LevelCount = 100,
		BaseXP = 100,
		Scale = 1.3,
	},
}

return table.freeze(Rods)
