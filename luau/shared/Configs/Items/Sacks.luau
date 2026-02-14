local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Images = require(ReplicatedStorage.Shared.Data.Images)
local ItemTypes = require(script.Parent.ItemTypes)
local Rarities = require(ReplicatedStorage.Shared.Enums.Rarities)

type ItemConfig = ItemTypes.ItemConfig

local Sacks: { [string]: ItemConfig } = {
	OldSack = {
		Title = "Old sack",
		Rarity = Rarities.Common,
		Image = Images.Sacks.Old,

		Scrappable = {
			Fabric = 2,
		},
	},

	GoodSack = {
		Title = "Good sack",
		Rarity = Rarities.Uncommon,
		Image = Images.Sacks.Good,

		Scrappable = {
			Fabric = 3,
		},
	},

	IridiumSack = {
		Title = "Diamond sack",
		Rarity = Rarities.Epic,
		Image = Images.Sacks.Diamond,

		Scrappable = {
			Fabric = 3,
			AlienComponent = 1,
		},
	},

	InfernalSack = {
		Title = "Infernal sack",
		Rarity = Rarities.Epic,
		Image = Images.Sacks.Infernal,

		Scrappable = {
			Wood = 2,
			Fabric = 4,
		},
	},

	GiantSack = {
		Title = "Giant sack",
		Rarity = Rarities.Legendary,
		Image = Images.Sacks.Giant,

		Scrappable = {
			Wood = 5,
			Fabric = 5,
		},
	},

	SingularSack = {
		Title = "Singular sack",
		Rarity = Rarities.Legendary,
		Image = Images.Sacks.Singular,

		Scrappable = {
			Fabric = 10,
			AlienComponent = 2,
		},
	},

	ShadowSack = {
		Title = "Shadow sack",
		Rarity = Rarities.Legendary,
		Image = Images.Sacks.Shadow,

		Scrappable = {
			Fabric = 10,
			AlienComponent = 5,
		},
	},

	RainbowSack = {
		Title = "Rainbow sack",
		Rarity = Rarities.Rainbow,
		Image = Images.Sacks.Rainbow,

		Scrappable = {
			Fabric = 10,
			AlienComponent = 2,
			RainbowComponent = 5,
		},
	},

	AngelSack = {
		Title = "Angel sack",
		Rarity = Rarities.Angel,
		Image = Images.Sacks.Angel,

		Scrappable = {
			Fabric = 30,
			AlienComponent = 25,
			RainbowComponent = 25,
		},
	},

	SpookySack = {
		Title = "Spooky sack",
		Rarity = Rarities.Legendary,
		Image = Images.Sacks.Spooky,

		Scrappable = {
			Wood = 5,
			Fabric = 5,
		},
	},
}

return table.freeze(Sacks)
