local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ItemTypes = require(script.Parent.ItemTypes)
local Rarities = require(ReplicatedStorage.Shared.Enums.Rarities)

type ItemConfig = ItemTypes.ItemConfig

local Resources: { [string]: ItemConfig } = {
	SmallCoal = {
		Title = "Small coal",
		Rarity = Rarities.Common,

		Scrappable = {
			Wood = 5,
		},

		Flammable = {
			Value = 10,
		},
	},

	BigCoal = {
		Title = "Big coal",
		Rarity = Rarities.Uncommon,

		Scrappable = {
			Wood = 10,
		},

		Flammable = {
			Value = 25,
		},
	},

	--/ /-----------------------------------------------/ /--

	OakWood = {
		Title = "Oak wood",
		Rarity = Rarities.Common,

		Scrappable = {
			Wood = 10,
		},

		Flammable = {
			Value = 10,
		},
	},

	SunveilWood = {
		Title = "Sunveil wood",
		Rarity = Rarities.Epic,

		Scrappable = {
			Wood = 10,
		},

		Flammable = {
			Value = 15,
		},
	},

	FrozenWood = {
		Title = "Frozen wood",
		Rarity = Rarities.Epic,

		Scrappable = {
			Wood = 10,
		},

		Flammable = {
			Value = 5,
		},
	},

	SpookyWood = {
		Title = "Spooky wood",
		Rarity = Rarities.Legendary,

		Scrappable = {
			Wood = 5,
		},

		Flammable = {
			Value = 15,
		},
	},

	FireWood = {
		Title = "Fire wood",
		Rarity = Rarities.Legendary,

		Scrappable = {
			Wood = 5,
		},

		Flammable = {
			Value = 15,
		},
	},
}

return table.freeze(Resources)
