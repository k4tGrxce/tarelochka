export type QuestPool = { string }

local QuestPools: { [string]: QuestPool } = {
	Daily = {
		"CUT_TREE_I",
		"CUT_TREE_II",

		"OPEN_CHEST_I",
		"OPEN_CHEST_II",

		"GET_RAINBOW_I",
		"GET_RAINBOW_II",

		"EAT_MUSHROOM_I",
		"EAT_MUSHROOM_II",

		"CONFUSE_PLAYERS_I",
		"CONFUSE_PLAYERS_II",
	},

	Weekly = {
		"CUT_TREE_III",
		"CUT_TREE_IV",

		"OPEN_CHEST_III",
		"OPEN_CHEST_IV",

		"GET_RAINBOW_III",
		"GET_RAINBOW_IV",

		"EAT_MUSHROOM_III",
		"EAT_MUSHROOM_IV",

		"CONFUSE_PLAYERS_III",
		"CONFUSE_PLAYERS_IV",
	},

	Monthly = {
		"CUT_TREE_V",

		"OPEN_CHEST_V",

		"GET_RAINBOW_V",

		"EAT_MUSHROOM_V",

		"CONFUSE_PLAYERS_V",
	},

	Events = {
		"EVENT_EAT_MUSHROOM_I",
		-- "EVENT_FIND_GIFT",
	},
}

return table.freeze(QuestPools)
