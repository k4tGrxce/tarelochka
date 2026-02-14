export type MagnetConfig = {
	Power: number, -- 0 - 10
	Radius: number,
	ItemsLimit: number,
}

local Magnets: { [string]: MagnetConfig } = {
	BasicMagnet = {
		Power = 2,
		Radius = 10,
		ItemsLimit = 5,
	},

	DiamondMagnet = {
		Power = 4,
		Radius = 20,
		ItemsLimit = 7,
	},

	CosmicMagnet = {
		Power = 6,
		Radius = 40,
		ItemsLimit = 10,
	},

	RainbowMagnet = {
		Power = 15,
		Radius = 80,
		ItemsLimit = 13,
	},

	AngelMagnet = {
		Power = 20,
		Radius = 150,
		ItemsLimit = 15,
	},
}

return table.freeze(Magnets)
