local Rarities = require(script.Parent.Rarities)

local RarityIndex: { [Rarities.Rarity]: number } = {
	Common = 1,
	Uncommon = 2,
	Epic = 3,
	Legendary = 4,
	Rainbow = 5,
	Angel = 6,
	Archangel = 7,
}

return table.freeze(RarityIndex)
