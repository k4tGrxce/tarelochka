local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Images = require(ReplicatedStorage.Shared.Data.Images)
local ItemTypes = require(script.Parent.Parent.ItemTypes)
local Rarities = require(ReplicatedStorage.Shared.Enums.Rarities)

type ItemConfig = ItemTypes.ItemConfig

local Rods: { [string]: ItemConfig } = {
	WoodenRod = {
		Title = "Wooden rod",
		Rarity = Rarities.Common,
		Image = "rbxassetid://108657870704880",

		Scrappable = {
			Wood = 5,
			Scrap = 5,
			Fabric = 2,
		},
	},

	StrongRod = {
		Title = "Strong rod",
		Rarity = Rarities.Uncommon,

		Scrappable = {
			Wood = 10,
			Scrap = 5,
			Fabric = 5,
		},
	},

	AdminRod = {
		Title = "Admin rod",
		Rarity = Rarities.Legendary,
		Image = Images.Rods.Admin,

		Scrappable = {
			Wood = 999,
			Scrap = 999,
			Fabric = 999,
			AlienComponent = 999,
			RainbowComponent = 999,
		},
	},

	RainbowRod = {
		Title = "Rainbow rod",
		Rarity = Rarities.Rainbow,
		Image = Images.Rods.Rainbow,

		Scrappable = {
			Wood = 25,
			Scrap = 5,
			Fabric = 25,
			RainbowComponent = 25,
		},
	},

	AngelRod = {
		Title = "Angel rod",
		Rarity = Rarities.Angel,
		Image = Images.Rods.Angel,

		Scrappable = {
			Wood = 25,
			Scrap = 10,
			Fabric = 25,
			RainbowComponent = 100,
		},
	},

	SpookyRod = {
		Title = "Spooky rod",
		Rarity = Rarities.Legendary,
		Image = Images.Rods.Spooky,

		Scrappable = {
			Wood = 15,
			Scrap = 10,
			Fabric = 5,
		},
	},
}

return table.freeze(Rods)
