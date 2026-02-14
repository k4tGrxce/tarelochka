export type ProductConfig = {
	Title: string,
	Type: string,

	Amount: number?,
	Features: { string }?,
}

local ProductConfigs: { [number]: ProductConfig } = {
	[3460650011] = {
		Title = "Donate",
		Type = "Donate",
	},

	--/ /-----------------------------------------------/ /--

	[3460535125] = {
		Title = "Rainbow Axe",
		Type = "Loot",

		Features = {
			"Rainbow",
			"More Power",
			"Splash",
			"Better 99%",
		},
	},

	[3460535304] = {
		Title = "Rainbow Rod",
		Type = "Loot",

		Features = {
			"Rainbow",
			"More Luck",
			"Tss..",
			"Better 99%",
		},
	},

	[3460535454] = {
		Title = "Rainbow Chest",
		Type = "Drop",

		Features = {
			"Rainbow",
			"Random",
			"100% Item",
			"Better 99%",
		},
	},

	--/ /-----------------------------------------------/ /--

	[3460625816] = {
		Title = "Coins I",
		Type = "Currency",
		Amount = 200,
	},

	[3460626437] = {
		Title = "Coins II",
		Type = "Currency",
		Amount = 500,
	},

	[3460626755] = {
		Title = "Coins III",
		Type = "Currency",
		Amount = 2000,
	},

	[3460627073] = {
		Title = "Diamonds I",
		Type = "Currency",
		Amount = 25,
	},

	[3460627275] = {
		Title = "Diamonds II",
		Type = "Currency",
		Amount = 75,
	},

	[3460627605] = {
		Title = "Diamonds III",
		Type = "Currency",
		Amount = 300,
	},
}

return table.freeze(ProductConfigs)
