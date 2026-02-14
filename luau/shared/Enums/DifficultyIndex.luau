local Difficulties = require(script.Parent.Difficulties)

local DifficultyIndex: { [Difficulties.Difficulty]: number } = {
	Easy = 1,
	Normal = 2,
	Hard = 3,
	Expert = 4,
	Master = 5,
	Nightmare = 6,
	Impossible = 7,
	Event = 8,
}

return table.freeze(DifficultyIndex)
