export type PileConfig = {
	Kind: "Height" | "Segments" | "Roll",
	PileName: string?,
	ModelName: string?,
	PartName: string?,
	Per: number?,
	FolderName: string?,
	RangeMin: number?,
	RangeMax: number?,
}

local PileConfigs = {
	Wood = {
		Kind = "Height",
		PileName = "WoodPile",
		Per = 0.15,
		RangeMin = 1,
		RangeMax = 100,
	},

	Scrap = {
		Kind = "Height",
		PileName = "ScrapPile",
		Per = 0.15,
		RangeMin = 1,
		RangeMax = 100,
	},

	Fabric = {
		Kind = "Roll",
		ModelName = "FabricRoll",
		PartName = "Roll",
		Per = 0.1,
		RangeMin = 1,
		RangeMax = 45,
	},

	AlienComponent = {
		Kind = "Segments",
		FolderName = "AlienComponentPile",
		RangeMin = 1,
		RangeMax = 30,
	},

	RainbowComponent = {
		Kind = "Segments",
		FolderName = "RainbowComponentPile",
		RangeMin = 1,
		RangeMax = 30,
	},
}

return table.freeze(PileConfigs)
