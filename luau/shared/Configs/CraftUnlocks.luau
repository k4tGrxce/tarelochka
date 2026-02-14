export type CraftUnlocks = { [number]: { string } }

local CraftUnlocks: CraftUnlocks = {
	[1] = {
		"Fuel_I",
		"Fuel_II",
		"Fuel_III",

		"Turret_I",
		"AutoRod_I",

		"Turbine_I",
		"Turbine_II",
		"Turbine_III",
		"Turbine_IV",
		"Turbine_V",
		"Turbine_VI",

		"Weapon_I",
		"Weapon_II",
		"Weapon_III",
	},
}

return table.freeze(CraftUnlocks)
