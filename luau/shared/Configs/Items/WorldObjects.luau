local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ItemTypes = require(script.Parent.ItemTypes)
local Rarities = require(ReplicatedStorage.Shared.Enums.Rarities)

type ItemConfig = ItemTypes.ItemConfig

local WorldObjects: { [string]: ItemConfig } = {
	Coins = {
		Title = "Coins",
		Rarity = Rarities.Legendary,
	},

	Diamond = {
		Title = "Diamond",
		Rarity = Rarities.Legendary,
	},

	--/ /-----------------------------------------------/ /--

	Snowman = {
		Title = "Snowman",
		Rarity = Rarities.Epic,

		Choppable = {
			Health = 250,
			Drop = {
				["RainbowChest"] = 1,
				["AngelMushroom"] = 1,
			},
		},
	},

	ChristmasHouse = {
		Title = "Christmas House",
		Rarity = Rarities.Legendary,

		Choppable = {
			Health = 1_000,
			Drop = {
				["OakWood"] = 12,
				["DiamondChest"] = 1,
				["GoldenChest"] = 1,
			},
		},
	},

	NoticeBoard = {
		Title = "Notice Board",
		Rarity = Rarities.Common,

		Choppable = {
			Health = 100,
			Drop = {
				["OakWood"] = 4,
				["RainbowChest"] = 1,
			},
		},
	},

	Rowboat = {
		Title = "Rowboat",
		Rarity = Rarities.Common,

		Choppable = {
			Health = 100,
			Drop = {
				["OakWood"] = 2,
			},
		},
	},

	AbandonedLog = {
		Title = "Abandoned log",
		Rarity = Rarities.Common,

		Choppable = {
			Health = 100,
			Drop = {
				["OakWood"] = 3,
			},
		},
	},

	AbandonedSunveilLog = {
		Title = "Abandoned sunveil log",
		Rarity = Rarities.Uncommon,

		Choppable = {
			Health = 150,
			Drop = {
				["SunveilWood"] = 3,
			},
		},
	},

	TreeTrunk = {
		Title = "Tree trunk",
		Rarity = Rarities.Common,

		Choppable = {
			Health = 30,
			Drop = {
				["OakWood"] = 2,
			},
		},
	},
}

return table.freeze(WorldObjects)
