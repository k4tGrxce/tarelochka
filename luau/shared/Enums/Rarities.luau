export type Rarity =
	"Common"
	| "Uncommon"
	| "Epic"
	| "Legendary"
	| "Rainbow"
	| "Angel"
	| "Archangel"

local Rarities = {
	Common = "Common",
	Uncommon = "Uncommon",
	Epic = "Epic",
	Legendary = "Legendary",
	Rainbow = "Rainbow",
	Angel = "Angel",
	Archangel = "Archangel",
}

return table.freeze(Rarities)
