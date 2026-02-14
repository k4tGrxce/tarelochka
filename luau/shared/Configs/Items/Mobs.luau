local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ItemTypes = require(script.Parent.ItemTypes)
local Rarities = require(ReplicatedStorage.Shared.Enums.Rarities)

type ItemConfig = ItemTypes.ItemConfig

local Mobs: { [string]: ItemConfig } = {
	Wolf = {
		Title = "Wolf",
		Rarity = Rarities.Epic,
	},

	Shark = {
		Title = "Shark",
		Rarity = Rarities.Legendary,
		Image = "rbxassetid://119972620761613",
		Unit = "Kg",
	},
}

return table.freeze(Mobs)
