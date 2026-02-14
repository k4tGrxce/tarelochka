export type ItemCost = {
	Currency: string,
	Value: number,
}

export type SaleableItem = {
	Chance: number,
	PerPlayer: number,
	Cost: { ItemCost },
}

local MU = {}
MU.MERCHANT_ARRIVING_INTERVAL = 600
MU.MERCHANT_DURATION = 60
MU.SALEABLE_ITEMS_COUNT = 10

return table.freeze(MU)
