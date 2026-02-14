export type WeaponConfig = {
	FireRate: number,
	Damage: number,
	SplashRange: number,
}

local WeaponConfigs: { [string]: WeaponConfig } = {
	Minigun_I = {
		FireRate = 5,
		Damage = 10,
		SplashRange = 4,
	},

	Minigun_II = {
		FireRate = 7,
		Damage = 25,
		SplashRange = 8,
	},

	Minigun_III = {
		FireRate = 10,
		Damage = 50,
		SplashRange = 12,
	},
}

return table.freeze(WeaponConfigs)
