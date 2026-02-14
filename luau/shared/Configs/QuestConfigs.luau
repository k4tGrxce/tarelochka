local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Difficulties = require(ReplicatedStorage.Shared.Enums.Difficulties)
local Images = require(ReplicatedStorage.Shared.Data.Images)
local RewardUtils = require(ReplicatedStorage.Shared.Utils.RewardUtils)

type RewardData = RewardUtils.RewardData

type Difficulty = Difficulties.Difficulty

export type QuestConfig = {
	Icons: { string }?,
	Title: string,
	Description: string,
	Texture: string?,
	Difficulty: Difficulty,
	Target: string,
	Required: number,
	Rewards: { RewardData },
}

local QuestConfigs: { [string]: QuestConfig } = {
	["CUT_TREE_I"] = {
		Icons = { Images.Shadows.Axe },
		Title = "Cut Trees I",
		Description = "Cut down {required} trees!",
		Difficulty = Difficulties.Easy,
		Target = "CutTree",
		Required = 5,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 150 },
		},
	},

	["CUT_TREE_II"] = {
		Icons = { Images.Shadows.Axe },
		Title = "Cut Trees II",
		Description = "Cut down {required} trees!",
		Difficulty = Difficulties.Normal,
		Target = "CutTree",
		Required = 50,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 600 },
		},
	},

	["CUT_TREE_III"] = {
		Icons = { Images.Shadows.Axe },
		Title = "Cut Trees III",
		Description = "Cut down {required} trees!",
		Difficulty = Difficulties.Hard,
		Target = "CutTree",
		Required = 250,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 2_500 },
		},
	},

	["CUT_TREE_IV"] = {
		Icons = { Images.Shadows.Axe },
		Title = "Cut Trees IV",
		Description = "Cut down {required} trees!",
		Difficulty = Difficulties.Expert,
		Target = "CutTree",
		Required = 600,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 6_000 },
		},
	},

	["CUT_TREE_V"] = {
		Icons = { Images.Shadows.Axe },
		Title = "Cut Trees V",
		Description = "Cut down {required} trees!",
		Difficulty = Difficulties.Master,
		Target = "CutTree",
		Required = 1_000,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 12_000 },
		},
	},

	--/ /-----------------------------------------------/ /--

	["OPEN_CHEST_I"] = {
		Icons = { Images.Shadows.Chest },
		Title = "Open Chests I",
		Description = "Open {required} treasure chests!",
		Difficulty = Difficulties.Easy,
		Target = "OpenChest",
		Required = 1,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 200 },
		},
	},

	["OPEN_CHEST_II"] = {
		Icons = { Images.Shadows.Chest },
		Title = "Open Chests II",
		Description = "Open {required} treasure chests!",
		Difficulty = Difficulties.Normal,
		Target = "OpenChest",
		Required = 10,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 700 },
		},
	},

	["OPEN_CHEST_III"] = {
		Icons = { Images.Shadows.Chest },
		Title = "Open Chests III",
		Description = "Open {required} treasure chests!",
		Difficulty = Difficulties.Hard,
		Target = "OpenChest",
		Required = 50,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 3_000 },
		},
	},

	["OPEN_CHEST_IV"] = {
		Icons = { Images.Shadows.Chest },
		Title = "Open Chests IV",
		Description = "Open {required} treasure chests!",
		Difficulty = Difficulties.Expert,
		Target = "OpenChest",
		Required = 125,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 7_500 },
		},
	},

	["OPEN_CHEST_V"] = {
		Icons = { Images.Shadows.Chest },
		Title = "Open Chests V",
		Description = "Open {required} treasure chests!",
		Difficulty = Difficulties.Master,
		Target = "OpenChest",
		Required = 250,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 15_000 },
		},
	},

	--/ /-----------------------------------------------/ /--

	["GET_RAINBOW_I"] = {
		Title = "Get Rainbow Item I",
		Description = "Obtain {required} rainbow items!",
		Difficulty = Difficulties.Easy,
		Target = "GetRainbowItem",
		Required = 1,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 500 },
		},
	},

	["GET_RAINBOW_II"] = {
		Title = "Get Rainbow Item II",
		Description = "Obtain {required} rainbow items!",
		Difficulty = Difficulties.Normal,
		Target = "GetRainbowItem",
		Required = 2,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 1_500 },
		},
	},

	["GET_RAINBOW_III"] = {
		Title = "Get Rainbow Item III",
		Description = "Obtain {required} rainbow items!",
		Difficulty = Difficulties.Hard,
		Target = "GetRainbowItem",
		Required = 3,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 4_000 },
		},
	},

	["GET_RAINBOW_IV"] = {
		Title = "Get Rainbow Item IV",
		Description = "Obtain {required} rainbow items!",
		Difficulty = Difficulties.Expert,
		Target = "GetRainbowItem",
		Required = 4,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 9_000 },
		},
	},

	["GET_RAINBOW_V"] = {
		Title = "Get Rainbow Item V",
		Description = "Obtain {required} rainbow items!",
		Difficulty = Difficulties.Master,
		Target = "GetRainbowItem",
		Required = 5,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 15_000 },
		},
	},

	--/ /-----------------------------------------------/ /--

	["EAT_MUSHROOM_I"] = {
		Icons = { Images.Shadows.Candy },
		Title = "Eat Mushrooms I",
		Description = "Eat {required} mushrooms on field!",
		Difficulty = Difficulties.Easy,
		Target = "EatMushroom",
		Required = 1,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 120 },
		},
	},

	["EAT_MUSHROOM_II"] = {
		Icons = { Images.Shadows.Candy },
		Title = "Eat Mushrooms II",
		Description = "Eat {required} mushrooms on field!",
		Difficulty = Difficulties.Normal,
		Target = "EatMushroom",
		Required = 2,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 500 },
		},
	},

	["EAT_MUSHROOM_III"] = {
		Icons = { Images.Shadows.Candy },
		Title = "Eat Mushrooms III",
		Description = "Eat {required} mushrooms on field!",
		Difficulty = Difficulties.Hard,
		Target = "EatMushroom",
		Required = 3,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 2_000 },
		},
	},

	["EAT_MUSHROOM_IV"] = {
		Icons = { Images.Shadows.Candy },
		Title = "Eat Mushrooms IV",
		Description = "Eat {required} mushrooms on field!",
		Difficulty = Difficulties.Expert,
		Target = "EatMushroom",
		Required = 4,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 6_500 },
		},
	},

	["EAT_MUSHROOM_V"] = {
		Icons = { Images.Shadows.Candy },
		Title = "Eat Mushrooms V",
		Description = "Eat {required} mushrooms on field!",
		Difficulty = Difficulties.Master,
		Target = "EatMushroom",
		Required = 5,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 13_000 },
		},
	},

	--/ /-----------------------------------------------/ /--

	["CONFUSE_PLAYERS_I"] = {
		Title = "Confuse Players I",
		Description = "Confuse {required} players!",
		Difficulty = Difficulties.Easy,
		Target = "ConfusePlayer",
		Required = 1,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 200 },
		},
	},

	["CONFUSE_PLAYERS_II"] = {
		Icons = { Images.Shadows.Axe, Images.Shadows.Confusion },
		Title = "Confuse Players II",
		Description = "Confuse {required} players!",
		Difficulty = Difficulties.Normal,
		Target = "ConfusePlayer",
		Required = 10,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 800 },
		},
	},

	["CONFUSE_PLAYERS_III"] = {
		Icons = { Images.Shadows.Axe, Images.Shadows.Confusion },
		Title = "Confuse Players III",
		Description = "Confuse {required} players!",
		Difficulty = Difficulties.Hard,
		Target = "ConfusePlayer",
		Required = 30,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 3_000 },
		},
	},

	["CONFUSE_PLAYERS_IV"] = {
		Icons = { Images.Shadows.Axe, Images.Shadows.Confusion },
		Title = "Confuse Players IV",
		Description = "Confuse {required} players!",
		Difficulty = Difficulties.Expert,
		Target = "ConfusePlayer",
		Required = 60,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 7_000 },
		},
	},

	["CONFUSE_PLAYERS_V"] = {
		Icons = { Images.Shadows.Axe, Images.Shadows.Confusion },
		Title = "Confuse Players V",
		Description = "Confuse {required} players!",
		Difficulty = Difficulties.Master,
		Target = "ConfusePlayer",
		Required = 100,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 15_000 },
		},
	},

	--/ /-----------------------------------------------/ /--

	["EVENT_EAT_MUSHROOM_I"] = {
		Title = "Eat Mushroom I",
		Description = "Eat {required} basic mushrooms on field!",
		Difficulty = Difficulties.Event,
		Target = "EatMushroom",
		Required = 50,

		Rewards = {
			{
				Type = "Currency",
				Name = "Coins",
				Amount = 200,
			},
		},
	},

	["EVENT_EAT_CANDYCANE_I"] = {
		Title = "Eat Candycane I",
		Description = "Eat {required} christmas candycane on field!",
		Difficulty = Difficulties.Event,
		Target = "EatCandycane",
		Required = 50,

		Rewards = {
			{
				Type = "Currency",
				Name = "Coins",
				Amount = 500,
			},
		},
	},
}

return table.freeze(QuestConfigs)
