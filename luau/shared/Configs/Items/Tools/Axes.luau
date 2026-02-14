local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Images = require(ReplicatedStorage.Shared.Data.Images)
local ItemTypes = require(script.Parent.Parent.ItemTypes)
local Rarities = require(ReplicatedStorage.Shared.Enums.Rarities)

type ItemConfig = ItemTypes.ItemConfig

local Axes: { [string]: ItemConfig } = {
	RustAxe = {
		Title = "Rust axe",
		Rarity = Rarities.Common,
		Image = Images.Axes.Rust,

		Scrappable = {
			Wood = 5,
			Scrap = 1,
		},
	},

	StandartAxe = {
		Title = "Standart axe",
		Rarity = Rarities.Uncommon,
		Image = Images.Axes.Standart,

		Scrappable = {
			Wood = 5,
			Scrap = 5,
		},
	},

	ProfessionalAxe = {
		Title = "Professional axe",
		Rarity = Rarities.Epic,
		Image = Images.Axes.Professional,

		Scrappable = {
			Wood = 5,
			Scrap = 5,
		},
	},

	AdminAxe = {
		Title = "Admin axe",
		Rarity = Rarities.Legendary,
		Image = Images.Axes.Admin,

		Scrappable = {
			Wood = 999,
			Scrap = 999,
			Fabric = 999,
			AlienComponent = 999,
			RainbowComponent = 999,
		},
	},

	RainbowAxe = {
		Title = "Rainbow axe",
		Rarity = Rarities.Rainbow,
		Image = Images.Axes.Rainbow,

		Scrappable = {
			Wood = 20,
			Scrap = 50,
			RainbowComponent = 15,
		},
	},

	AngelAxe = {
		Title = "Angel axe",
		Rarity = Rarities.Angel,
		Image = Images.Axes.Angel,

		Scrappable = {
			Wood = 35,
			Scrap = 120,
			RainbowComponent = 150,
		},
	},

	SpookyAxe = {
		Title = "Spooky axe",
		Rarity = Rarities.Legendary,
		Image = Images.Axes.Admin,

		Scrappable = {
			Wood = 10,
			Scrap = 15,
		},
	},
}

return table.freeze(Axes)
