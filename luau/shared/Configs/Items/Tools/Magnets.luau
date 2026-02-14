local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Images = require(ReplicatedStorage.Shared.Data.Images)
local ItemTypes = require(script.Parent.Parent.ItemTypes)
local Rarities = require(ReplicatedStorage.Shared.Enums.Rarities)

type ItemConfig = ItemTypes.ItemConfig

local Magnets: { [string]: ItemConfig } = {
	BasicMagnet = {
		Title = "Basic magnet",
		Rarity = Rarities.Common,
		Image = Images.Magnets.Basic,

		Scrappable = {
			Scrap = 10,
		},
	},

	DiamondMagnet = {
		Title = "Diamond magnet",
		Rarity = Rarities.Uncommon,
		Image = Images.Magnets.Diamond,

		Scrappable = {
			Scrap = 10,
		},
	},

	CosmicMagnet = {
		Title = "Cosmic magnet",
		Rarity = Rarities.Epic,
		Image = Images.Magnets.Cosmic,

		Scrappable = {
			Scrap = 10,
			AlienComponent = 10,
		},
	},

	RainbowMagnet = {
		Title = "Rainbow magnet",
		Rarity = Rarities.Rainbow,
		Image = Images.Magnets.Rainbow,

		Scrappable = {
			Scrap = 35,
			RainbowComponent = 15,
		},
	},

	AngelMagnet = {
		Title = "Angel magnet",
		Rarity = Rarities.Angel,
		Image = Images.Magnets.Angel,

		Scrappable = {
			Scrap = 50,
			AlienComponent = 20,
			RainbowComponent = 25,
		},
	},
}

return table.freeze(Magnets)
