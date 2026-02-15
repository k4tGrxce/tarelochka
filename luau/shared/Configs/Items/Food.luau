local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ItemTypes = require(script.Parent.ItemTypes)
local Rarities = require(ReplicatedStorage.Shared.Enums.Rarities)

type ItemConfig = ItemTypes.ItemConfig

--/ /-----------------------------------------------/ /--

local CandyEatable = {
	IfCooked = {
		Food = 5,
	},
}

--/ /-----------------------------------------------/ /--

local Food: { [string]: ItemConfig } = {
	Meat = {
		Title = "Meat",
		Rarity = Rarities.Common,

		Eatable = {
			IfCooked = {
				Food = 20,
			},
			IfNotCooked = {
				Food = 15,
				Poison = 20,
			},
		},

		Cookable = {
			CookedColor = Color3.fromRGB(112, 41, 8),
		},
	},

	Marsel = {
		Title = "Marsel",
		Rarity = Rarities.Common,

		Eatable = {
			IfCooked = {
				Food = 10,
			},
			IfNotCooked = {
				Food = 5,
				Poison = 15,
			},
		},

		Cookable = {
			CookedColor = Color3.fromRGB(112, 41, 8),
		},
	},

	Mushroom = {
		Title = "Mushroom",
		Rarity = Rarities.Common,

		Eatable = {
			IfCooked = {
				Poison = 100,
			},
		},
	},

	AngelMushroom = {
		Title = "Angel Mushroom",
		Rarity = Rarities.Angel,

		Eatable = {
			IfCooked = {
				Poison = 999,
			},
		},
	},

	--/ /-----------------------------------------------/ /--

	BlueCandy_V1 = {
		Title = "Blue Candy",
		Rarity = Rarities.Uncommon,
		Eatable = CandyEatable,
	},

	BlueCandy_V2 = {
		Title = "Blue Candy",
		Rarity = Rarities.Common,
		Eatable = CandyEatable,
	},

	GreenCandy_V1 = {
		Title = "Green Candy",
		Rarity = Rarities.Uncommon,
		Eatable = CandyEatable,
	},

	GreenCandy_V2 = {
		Title = "Green Candy",
		Rarity = Rarities.Common,
		Eatable = CandyEatable,
	},

	OrangeCandy_V2 = {
		Title = "Orange Candy ",
		Rarity = Rarities.Common,
		Eatable = CandyEatable,
	},

	PinkCandy_V2 = {
		Title = "Pink Candy",
		Rarity = Rarities.Common,
		Eatable = CandyEatable,
	},

	PurpleCandy_V1 = {
		Title = "Purple Candy",
		Rarity = Rarities.Uncommon,
		Eatable = CandyEatable,
	},

	PurpleCandy_V2 = {
		Title = "Purple Candy",
		Rarity = Rarities.Common,
		Eatable = CandyEatable,
	},

	RedCandy_V1 = {
		Title = "Red Candy",
		Rarity = Rarities.Uncommon,
		Eatable = CandyEatable,
	},

	YellowCandy_V1 = {
		Title = "Yellow Candy",
		Rarity = Rarities.Uncommon,
		Eatable = CandyEatable,
	},

	YellowCandy_V2 = {
		Title = "Yellow Candy",
		Rarity = Rarities.Common,
		Eatable = CandyEatable,
	},
}

return table.freeze(Food)
