export type AxeConfig = {
	Damage: number,
	ConfuseDuration: number?,
	HitRange: number?,
	HitRadius: number,
	HitMode: "Splash" | "Shoot" | "Mix",
	Cooldown: number,
	Tier: number,
}

local Axes: { [string]: AxeConfig } = {
	RustAxe = {
		Damage = 5,
		ConfuseDuration = 1,
		HitRange = 10,
		HitRadius = 15,
		HitMode = "Shoot",
		Cooldown = 0.4,
		Tier = 1,
	},

	StandartAxe = {
		Damage = 10,
		ConfuseDuration = 1,
		HitRange = 10,
		HitRadius = 15,
		HitMode = "Shoot",
		Cooldown = 0.35,
		Tier = 2,
	},

	ProfessionalAxe = {
		Damage = 25,
		ConfuseDuration = 1,
		HitRange = 10,
		HitRadius = 15,
		HitMode = "Shoot",
		Cooldown = 0.2,
		Tier = 3,
	},

	AdminAxe = {
		Damage = 100,
		ConfuseDuration = 2,
		HitRange = 10,
		HitRadius = 15,
		HitMode = "Shoot",
		Cooldown = 0.2,
		Tier = 7,
	},

	RainbowAxe = {
		Damage = 500,
		ConfuseDuration = 3,
		HitRadius = 45,
		HitMode = "Splash",
		Cooldown = 0.2,
		Tier = 8,
	},

	AngelAxe = {
		Damage = 1_000,
		ConfuseDuration = 5,
		HitRange = 100,
		HitRadius = 55,
		HitMode = "Mix",
		Cooldown = 0.2,
		Tier = 9,
	},

	SpookyAxe = {
		Damage = 50,
		ConfuseDuration = 2,
		HitRange = 10,
		HitRadius = 15,
		HitMode = "Shoot",
		Cooldown = 0.3,
		Tier = 4,
	},
}

return table.freeze(Axes)
