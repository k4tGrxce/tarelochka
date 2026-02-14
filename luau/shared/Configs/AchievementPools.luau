export type AchievementPool = { string }

local AchievementPools: { [string]: AchievementPool } = {
	Progress = {
		"ACH_CUT_TREE_10",
		"ACH_CUT_TREE_100",
		"ACH_CUT_TREE_1000",

		"ACH_OPEN_CHEST_10",
		"ACH_OPEN_CHEST_100",
		"ACH_OPEN_CHEST_500",
	},

	--/ /-----------------------------------------------/ /--

	Action = {
		"ACH_EAT_MUSHROOM_10",
		"ACH_EAT_MUSHROOM_50",
		"ACH_EAT_MUSHROOM_200",

		"ACH_CONFUSE_10",
		"ACH_CONFUSE_50",
		"ACH_CONFUSE_200",
	},

	--/ /-----------------------------------------------/ /--

	Collection = {
		"ACH_GET_RAINBOW_1",
		"ACH_GET_RAINBOW_5",
		"ACH_GET_RAINBOW_10",
	},

	--/ /-----------------------------------------------/ /--

	Hardcore = {
		"ACH_NO_DEATH_30MIN",
		"ACH_FULL_COMPLETION",
	},

	--/ /-----------------------------------------------/ /--

	Secret = {
		"ACH_NO_DEATH_30MIN",
		"ACH_FULL_COMPLETION",
	},
}

return table.freeze(AchievementPools)
