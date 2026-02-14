local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Images = require(ReplicatedStorage.Shared.Data.Images)

export type CurrencyConfig = {
	Image: string,
	AccentColor: Color3,
}

local CurrencyConfigs: { [string]: CurrencyConfig } = {
	Coins = {
		Image = Images.Currencies.Coin_v2,
		AccentColor = Color3.fromRGB(255, 205, 0),
	},

	Diamonds = {
		Image = Images.Currencies.Diamond_v2,
		AccentColor = Color3.fromRGB(103, 181, 224),
	},
}

return table.freeze(CurrencyConfigs)
