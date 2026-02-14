local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Difficulties = require(ReplicatedStorage.Shared.Enums.Difficulties)
local Images = require(ReplicatedStorage.Shared.Data.Images)
local RewardUtils = require(ReplicatedStorage.Shared.Utils.RewardUtils)

type RewardData = RewardUtils.RewardData

type Difficulty = Difficulties.Difficulty

export type AchievementConfig = {
	Title: string,
	Description: string,
	Texture: string?,
	Difficulty: Difficulty,
	Target: string,
	Required: number,
	Rewards: { RewardData },
	Secret: boolean?,
}

local AchievementConfigs: { [string]: AchievementConfig } = {
	["ACH_CUT_TREE_10"] = {
		Icons = { Images.Shadows.Axe },
		Title = "Lumberjack",
		Description = "Cut down {required} trees.",
		Difficulty = Difficulties.Easy,
		Target = "CutTree",
		Required = 10,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 150 },
		},
	},

	["ACH_CUT_TREE_100"] = {
		Icons = { Images.Shadows.Axe },
		Title = "Forest Breaker",
		Description = "Cut down {required} trees.",
		Difficulty = Difficulties.Easy,
		Target = "CutTree",
		Required = 100,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 150 },
		},
	},

	["ACH_CUT_TREE_1000"] = {
		Icons = { Images.Shadows.Axe },
		Title = "Tree Annihilator",
		Description = "Cut down {required} trees.",
		Difficulty = Difficulties.Easy,
		Target = "CutTree",
		Required = 1000,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 150 },
		},
	},

	--/ /-----------------------------------------------/ /--

	["ACH_OPEN_CHEST_10"] = {
		Icons = { Images.Shadows.Chest },
		Title = "Treasure Hunter",
		Description = "Open {required} treasure chests.",
		Difficulty = Difficulties.Easy,
		Target = "OpenChest",
		Required = 10,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 150 },
		},
	},

	["ACH_OPEN_CHEST_100"] = {
		Icons = { Images.Shadows.Chest },
		Title = "Gold Seeker",
		Description = "Open {required} treasure chests.",
		Difficulty = Difficulties.Easy,
		Target = "OpenChest",
		Required = 100,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 150 },
		},
	},

	["ACH_OPEN_CHEST_500"] = {
		Icons = { Images.Shadows.Chest },
		Title = "Master of Riches",
		Description = "Open {required} treasure chests.",
		Difficulty = Difficulties.Easy,
		Target = "OpenChest",
		Required = 500,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 150 },
		},
	},

	--/ /-----------------------------------------------/ /--

	["ACH_GET_RAINBOW_1"] = {
		Title = "Taste the Rainbow",
		Description = "Obtain {required} rainbow item.",
		Difficulty = Difficulties.Easy,
		Target = "GetRainbowItem",
		Required = 1,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 150 },
		},
	},

	["ACH_GET_RAINBOW_5"] = {
		Title = "Rainbow Collector",
		Description = "Obtain {required} rainbow items.",
		Difficulty = Difficulties.Easy,
		Target = "GetRainbowItem",
		Required = 5,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 150 },
		},
	},

	["ACH_GET_RAINBOW_10"] = {
		Title = "Rainbow Hoarder",
		Description = "Obtain {required} rainbow items.",
		Difficulty = Difficulties.Easy,
		Target = "GetRainbowItem",
		Required = 10,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 150 },
		},
	},

	--/ /-----------------------------------------------/ /--

	["ACH_EAT_MUSHROOM_10"] = {
		Icons = { Images.Shadows.Candy },
		Title = "Shroom Lover",
		Description = "Eat {required} mushrooms.",
		Difficulty = Difficulties.Easy,
		Target = "EatMushroom",
		Required = 10,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 150 },
		},
	},

	["ACH_EAT_MUSHROOM_50"] = {
		Icons = { Images.Shadows.Candy },
		Title = "Mushroom Addict",
		Description = "Eat {required} mushrooms.",
		Difficulty = Difficulties.Hard,
		Target = "EatMushroom",
		Required = 50,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 150 },
		},
	},

	["ACH_EAT_MUSHROOM_200"] = {
		Icons = { Images.Shadows.Candy },
		Title = "Fungal Nightmare",
		Description = "Eat {required} mushrooms.",
		Difficulty = Difficulties.Master,
		Target = "EatMushroom",
		Required = 200,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 150 },
		},
	},

	--/ /-----------------------------------------------/ /--

	["ACH_CONFUSE_10"] = {
		Icons = { Images.Shadows.Confusion },
		Title = "Mind Games",
		Description = "Confuse {required} players.",
		Difficulty = Difficulties.Hard,
		Target = "ConfusePlayer",
		Required = 10,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 150 },
		},
	},

	["ACH_CONFUSE_50"] = {
		Icons = { Images.Shadows.Confusion },
		Title = "Chaos Agent",
		Description = "Confuse {required} players.",
		Difficulty = Difficulties.Master,
		Target = "ConfusePlayer",
		Required = 50,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 150 },
		},
	},

	["ACH_CONFUSE_200"] = {
		Icons = { Images.Shadows.Confusion },
		Title = "Master Manipulator",
		Description = "Confuse {required} players.",
		Difficulty = Difficulties.Nightmare,
		Target = "ConfusePlayer",
		Required = 200,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 150 },
		},
	},

	--/ /-----------------------------------------------/ /--

	["ACH_NO_DEATH_30MIN"] = {
		Title = "Untouchable",
		Description = "Survive for {required} minutes without dying.",
		Difficulty = Difficulties.Impossible,
		Target = "NoDeathMinutes",
		Required = 30,
		Secret = true,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 150 },
		},
	},

	["ACH_FULL_COMPLETION"] = {
		Title = "Completionist",
		Description = "Unlock all achievements.",
		Difficulty = Difficulties.Impossible,
		Target = "AchievementsCompleted",
		Required = 1,
		Secret = true,

		Rewards = {
			{ Type = "Currency", Name = "Coins", Amount = 150 },
		},
	},
}

return table.freeze(AchievementConfigs)
