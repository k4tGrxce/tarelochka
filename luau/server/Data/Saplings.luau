export type SaplingConfig = {
	PlantName: string,
	GrowTime: number,
	Blockers: { string }?,
}

local Saplings: { [string]: SaplingConfig } = {
	["[SmallTree] Sapling"] = {
		PlantName = "SmallTree",
		GrowTime = 5,
		Blockers = { "AntiTree" },
	},

	["[BigTree] Sapling"] = {
		PlantName = "BigTree",
		GrowTime = 15,
		Blockers = { "AntiTree" },
	},

	["[OrangeTree] Sapling"] = {
		PlantName = "OrangeTree",
		GrowTime = 10,
		Blockers = { "AntiTree" },
	},

	["[SnowyTree] Sapling"] = {
		PlantName = "SnowyTree",
		GrowTime = 7,
		Blockers = { "AntiTree" },
	},

	--/ /-----------------------------------------------/ /--

	["[HalloweenSmallTree] Sapling"] = {
		PlantName = "HalloweenSmallTree",
		GrowTime = 5,
		Blockers = { "AntiTree" },
	},

	["[HalloweenBigTree] Sapling"] = {
		PlantName = "HalloweenBigTree",
		GrowTime = 15,
		Blockers = { "AntiTree" },
	},

	["[HalloweenOrangeTree] Sapling"] = {
		PlantName = "HalloweenOrangeTree",
		GrowTime = 10,
		Blockers = { "AntiTree" },
	},
}

return table.freeze(Saplings)
