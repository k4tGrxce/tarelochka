local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Images = require(ReplicatedStorage.Shared.Data.Images)

export type GearData = {}

export type CraftAction =
	{
		Kind: "Placement",
		ModelName: string,
	}
	| {
		Kind: "Fuel",
		FuelValue: number,
	}
	| {
		Kind: "InstallGear",
		GearType: string,
		GearId: string,
	}

export type ReceiptConfig = {
	Name: string,
	Description: string,
	Resources: { [string]: number },
	CraftLimit: number?,
	Image: string,

	Actions: { CraftAction },
	Requirements: { string }?,
}

local CraftReceipts: { [string]: ReceiptConfig } = {
	Fuel_I = {
		Name = "Fuel I",
		Description = "It will refuel the UFO by 50 units.",
		Resources = { Wood = 25 },
		Image = Images.Fuel.Canister_I,

		Actions = {
			{ Kind = "Fuel", FuelValue = 50 },
		},
	},

	Fuel_II = {
		Name = "Fuel II",
		Description = "It will refuel the UFO by 150 units.",
		Resources = { Wood = 70 },
		Image = Images.Fuel.Canister_II,

		Actions = {
			{ Kind = "Fuel", FuelValue = 150 },
		},
	},

	Fuel_III = {
		Name = "Fuel III",
		Description = "It will refuel the UFO by 300 units.",
		Resources = { Wood = 130 },
		Image = Images.Fuel.Canister_III,

		Actions = {
			{ Kind = "Fuel", FuelValue = 300 },
		},
	},

	--/ /-----------------------------------------------/ /--

	Turret_I = {
		Name = "Turret I",
		Description = "Just turret.",
		Resources = { Wood = 5, Scrap = 25 },
		Image = Images.Turret.I,

		Actions = {
			{ Kind = "Placement", ModelName = "Turret_I" },
		},
	},

	--/ /-----------------------------------------------/ /--

	AutoRod_I = {
		Name = "Auto Rod I",
		Description = "Automatically catches loot.",
		Resources = { Wood = 15, Scrap = 5, Fabric = 5 },
		Image = Images.AutoRod.I,

		Actions = {
			{ Kind = "Placement", ModelName = "AutoRod_I" },
		},
	},

	--/ /-----------------------------------------------/ /--

	Turbine_I = {
		Name = "Turbine I",
		Description = "It will upgrade the UFO and give 1 LVL turbine!",
		Resources = { Wood = 5 },
		CraftLimit = 1,
		Image = Images.Turbine.I,

		Actions = {
			{ Kind = "InstallGear", GearType = "Turbine", GearId = "Turbine_I" },
		},
	},

	Turbine_II = {
		Name = "Turbine II",
		Description = "It will upgrade the UFO and give 2 LVL turbine!",
		Resources = { Wood = 10 },
		CraftLimit = 1,
		Image = Images.Turbine.I,

		Actions = {
			{ Kind = "InstallGear", GearType = "Turbine", GearId = "Turbine_II" },
		},

		Requirements = { "Turbine_I" },
	},

	Turbine_III = {
		Name = "Turbine III",
		Description = "It will upgrade the UFO and give 3 LVL turbine!",
		Resources = { Wood = 20 },
		CraftLimit = 1,
		Image = Images.Turbine.I,

		Actions = {
			{ Kind = "InstallGear", GearType = "Turbine", GearId = "Turbine_III" },
		},

		Requirements = { "Turbine_II" },
	},

	Turbine_IV = {
		Name = "Turbine IV",
		Description = "It will upgrade the UFO and give 4 LVL turbine!",
		Resources = { Wood = 20 },
		CraftLimit = 1,
		Image = Images.Turbine.I,

		Actions = {
			{ Kind = "InstallGear", GearType = "Turbine", GearId = "Turbine_IV" },
		},

		Requirements = { "Turbine_III" },
	},

	Turbine_V = {
		Name = "Turbine V",
		Description = "It will upgrade the UFO and give 5 LVL turbine!",
		Resources = { Wood = 20 },
		CraftLimit = 1,
		Image = Images.Turbine.I,

		Actions = {
			{ Kind = "InstallGear", GearType = "Turbine", GearId = "Turbine_V" },
		},

		Requirements = { "Turbine_IV" },
	},

	Turbine_VI = {
		Name = "Turbine VI",
		Description = "It will upgrade the UFO and give 6 LVL turbine!",
		Resources = { Wood = 20 },
		CraftLimit = 1,
		Image = Images.Turbine.I,

		Actions = {
			{ Kind = "InstallGear", GearType = "Turbine", GearId = "Turbine_VI" },
		},

		Requirements = { "Turbine_V" },
	},

	--/ /-----------------------------------------------/ /--

	Weapon_I = {
		Name = "Weapon I",
		Description = "It will upgrade the UFO and add 1 LVL weapon!",
		Resources = { Scrap = 5, Wood = 25 },
		CraftLimit = 1,
		Image = Images.Weapon.I,

		Actions = {
			{ Kind = "InstallGear", GearType = "Minigun", GearId = "Minigun_I" },
		},
	},

	Weapon_II = {
		Name = "Weapon II",
		Description = "It will upgrade the UFO and add 1 LVL weapon!",
		Resources = { Scrap = 5, Wood = 25 },
		CraftLimit = 1,
		Image = Images.Weapon.II,

		Actions = {
			{ Kind = "InstallGear", GearType = "Minigun", GearId = "Minigun_II" },
		},

		Requirements = { "Weapon_I" },
	},

	Weapon_III = {
		Name = "Weapon III",
		Description = "It will upgrade the UFO and add 1 LVL weapon!",
		Resources = { Scrap = 5, Wood = 25 },
		CraftLimit = 1,
		Image = Images.Weapon.III,

		Actions = {
			{ Kind = "InstallGear", GearType = "Minigun", GearId = "Minigun_III" },
		},

		Requirements = { "Weapon_II" },
	},
}

return table.freeze(CraftReceipts)
