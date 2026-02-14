export type RewardData = {
	Type: "Currency" | "Item",
	Name: string,
	Amount: number,
}

local RU = {}

return table.freeze(RU)
