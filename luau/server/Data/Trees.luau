export type TreeConfig = {
	Health: number,
	Tier: number,
	Wood: string,
	WoodCount: number,
	SaplingCount: number,
	SaplingChance: number,
	WoodScaleFactor: number?,
	WoodScaleChance: number?,
}

local Trees: { [string]: TreeConfig } = {
	SmallTree = {
		Health = 100,
		Tier = 1,
		Wood = "OakWood",
		WoodCount = 3,
		SaplingCount = 1,
		SaplingChance = 0.5,
		WoodScaleFactor = 1.2,
		WoodScaleChance = 0.3,
	},

	BigTree = {
		Health = 100,
		Tier = 3,
		Wood = "OakWood",
		WoodCount = 8,
		SaplingCount = 1,
		SaplingChance = 0.5,
		WoodScaleFactor = 1.6,
		WoodScaleChance = 0.5,
	},

	SunveilTree = {
		Health = 100,
		Tier = 2,
		Wood = "SunveilWood",
		WoodCount = 4,
		SaplingCount = 1,
		SaplingChance = 0.5,
		WoodScaleFactor = 1.4,
		WoodScaleChance = 0.3,
	},

	PineTree = {
		Health = 100,
		Tier = 3,
		Wood = "FrozenWood",
		WoodCount = 4,
		SaplingCount = 1,
		SaplingChance = 0.5,
		WoodScaleFactor = 1.4,
		WoodScaleChance = 0.3,
	},

	DeadTree = {
		Health = 100,
		Tier = 3,
		Wood = "OakWood",
		WoodCount = 2,
		SaplingCount = 1,
		SaplingChance = 0.2,
		WoodScaleFactor = 1.4,
		WoodScaleChance = 0.3,
	},

	FireTree = {
		Health = 100,
		Tier = 3,
		Wood = "FireWood",
		WoodCount = 3,
		SaplingCount = 1,
		SaplingChance = 0.5,
		WoodScaleFactor = 1.4,
		WoodScaleChance = 0.3,
	},

	--/ /-----------------------------------------------/ /--

	DeadTrunk = {
		Health = 100,
		Tier = 2,
		Wood = "OakWood",
		WoodCount = 4,
		SaplingCount = 1,
		SaplingChance = 0.5,
		WoodScaleFactor = 1.4,
		WoodScaleChance = 0.3,
	},

	BigDeadTrunk = {
		Health = 100,
		Tier = 4,
		Wood = "OakWood",
		WoodCount = 8,
		SaplingCount = 1,
		SaplingChance = 0.5,
		WoodScaleFactor = 1.4,
		WoodScaleChance = 0.3,
	},

	OrangeDeadTrunk = {
		Health = 100,
		Tier = 3,
		Wood = "SunveilWood",
		WoodCount = 4,
		SaplingCount = 1,
		SaplingChance = 0.5,
		WoodScaleFactor = 1.4,
		WoodScaleChance = 0.3,
	},
}

return table.freeze(Trees)
