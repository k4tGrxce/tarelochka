export type AchievementData = {
	Id: string,
	Progress: number,
	Completed: boolean,
	Claimed: boolean,
}

local AU = {}

return table.freeze(AU)
