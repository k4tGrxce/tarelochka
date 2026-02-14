local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Randomizer = require(ReplicatedStorage.Shared.Modules.Randomizer)

local U = {}
U.AVAILABLE_LOOT = {
	BasicChest = 0.33,
	GoodChest = 0.24,
	AlienChest = 0.12,
	GoldenChest = 0.10,
	DiamondChest = 0.07,
	RubyChest = 0.06,
	ShadowChest = 0.03,
	RainbowChest = 0.015,
	AngelChest = 0.009,
	SpookyChest = 0.005,
}
U.AVAILABLE_CURRENCY = {
	Coins = 0.20,
	Diamond = 0.04,
}

function U.getRandomLootName(): string?
	return Randomizer.fetchRandom(U.AVAILABLE_LOOT)
end

function U.getRandomCurrencyName(): string?
	return Randomizer.fetchRandom(U.AVAILABLE_CURRENCY)
end

return table.freeze(U)
