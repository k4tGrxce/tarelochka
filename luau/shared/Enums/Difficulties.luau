export type Difficulty = "Easy" | "Normal" | "Hard" | "Expert" | "Master" | "Nightmare" | "Impossible"

local Difficulties = {
	Easy = "Easy",
	Normal = "Normal",
	Hard = "Hard",
	Expert = "Expert",
	Master = "Master",
	Nightmare = "Nightmare",
	Impossible = "Impossible",
	Event = "Event",
}

return table.freeze(Difficulties)
