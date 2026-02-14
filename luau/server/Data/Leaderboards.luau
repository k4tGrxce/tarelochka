export type LeaderboardConfig = {
	Limit: number,
	Descending: boolean,
	Prefix: string?,
	Suffix: string?,
}

local Leaderboards: { [string]: LeaderboardConfig } = {
	Donations = {
		Limit = 10,
		Descending = false,
		Prefix = " ",
	},

	DaysLived = {
		Limit = 10,
		Descending = false,
	},

	TotalCatches = {
		Limit = 10,
		Descending = false,
	},

	ExpensiveCatch = {
		Limit = 10,
		Descending = false,
	},
}

return table.freeze(Leaderboards)
