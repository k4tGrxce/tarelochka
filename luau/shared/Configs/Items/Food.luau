local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ItemTypes = require(script.Parent.ItemTypes)
local Rarities = require(ReplicatedStorage.Shared.Enums.Rarities)

type ItemConfig = ItemTypes.ItemConfig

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
}

return table.freeze(Food)
