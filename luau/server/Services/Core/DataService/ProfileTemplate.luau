local newQuestContainer = function()
	return {
		UpdatedAt = 0,
		Active = {} :: { any },
	}
end

return {
	Currency = {
		Coins = 0,
		Diamonds = 0,
	},

	Achievements = {},

	Quests = {
		Daily = newQuestContainer(),
		Weekly = newQuestContainer(),
		Monthly = newQuestContainer(),
		Events = newQuestContainer(),
	},

	Stats = {
		LogInTimes = 0,
		Donations = 0,
		DaysLived = 0,
		TotalCatches = 0,
		TotalChestsOpened = 0,
		ExpensiveCatch = 0,
	},
}
