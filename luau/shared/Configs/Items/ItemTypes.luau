export type EatableConfig = {
	Food: number?,
	Poison: number?,
}

export type Unit = "Unit" | "Kg"

export type ItemConfig = {
	Title: string,
	Rarity: number,
	Image: string?,
	Unit: Unit?,

	Eatable: {
		IfCooked: EatableConfig,
		IfNotCooked: EatableConfig?,
	}?,

	Cookable: {
		CookedColor: Color3,
	}?,

	Sellable: { [string]: number }?,

	Scrappable: { [string]: number }?,

	Flammable: { Value: number }?,

	Choppable: {
		Health: number,
		Drop: { [string]: number },
	}?,
}

return table.freeze({})
