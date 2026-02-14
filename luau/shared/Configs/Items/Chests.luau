local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Images = require(ReplicatedStorage.Shared.Data.Images)
local ItemTypes = require(script.Parent.ItemTypes)
local Rarities = require(ReplicatedStorage.Shared.Enums.Rarities)

type ItemConfig = ItemTypes.ItemConfig

local Chests: { [string]: ItemConfig } = {
	BasicChest = {
		Title = "Basic chest",
		Rarity = Rarities.Common,

		Choppable = {
			Health = 100,
			Drop = {
				["OakWood"] = 5,
			},
		},
	},

	GoodChest = {
		Title = "Good chest",
		Rarity = Rarities.Uncommon,

		Choppable = {
			Health = 100,
			Drop = {
				["OakWood"] = 5,
			},
		},
	},

	AlienChest = {
		Title = "Alien chest",
		Rarity = Rarities.Epic,

		Choppable = {
			Health = 100,
			Drop = {
				["OakWood"] = 5,
			},
		},
	},

	GoldenChest = {
		Title = "Golden chest",
		Rarity = Rarities.Epic,

		Choppable = {
			Health = 100,
			Drop = {
				["OakWood"] = 5,
			},
		},
	},

	DiamondChest = {
		Title = "Diamond chest",
		Rarity = Rarities.Epic,

		Choppable = {
			Health = 100,
			Drop = {
				["OakWood"] = 5,
			},
		},
	},

	RubyChest = {
		Title = "Ruby chest",
		Rarity = Rarities.Epic,

		Choppable = {
			Health = 100,
			Drop = {
				["OakWood"] = 5,
			},
		},
	},

	ShadowChest = {
		Title = "Shadow chest",
		Rarity = Rarities.Legendary,
	},

	RainbowChest = {
		Title = "Rainbow chest",
		Rarity = Rarities.Rainbow,
		Image = Images.Chests.Rainbow,
	},

	AngelChest = {
		Title = "Angel chest",
		Rarity = Rarities.Angel,
	},

	SpookyChest = {
		Title = "Spooky chest",
		Rarity = Rarities.Legendary,
	},
}

return table.freeze(Chests)
