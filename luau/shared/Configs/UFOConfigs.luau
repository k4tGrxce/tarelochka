export type UFOConfig = {
	FuelLimit: number,
	FuelDrainRate: number,
	MoveSpeed: number,
	TurnSpeed: number, -- degrees/sec
	AscendSpeed: number,

	Turbine: {
		SpeedMultiplier: number,
		StaminaDrainRate: number, -- в секунду
		StaminaRegenRate: number, -- в секунду
		MaxStamina: number,
	},

	Height: {
		Min: number, -- минимальная
		Max: number, -- максимальная
	},
}

local GLOBAL_HEIGHT_LIMIT = {
	Min = -110, -- минимальная высота над миром
	Max = 215, -- максимальная
}

local UFOConfigs: { [string]: UFOConfig } = {
	MainUFO = {
		FuelLimit = 1000,
		FuelDrainRate = 1,
		MoveSpeed = 45,
		TurnSpeed = 90,
		AscendSpeed = 35,

		Turbine = {
			SpeedMultiplier = 3.2,
			StaminaDrainRate = 1,
			StaminaRegenRate = 6,
			MaxStamina = 100,
		},

		Height = GLOBAL_HEIGHT_LIMIT,
	},

	BlackUFO = {
		FuelLimit = 1000,
		FuelDrainRate = 1,
		MoveSpeed = 120,
		TurnSpeed = 120,
		AscendSpeed = 70,

		Turbine = {
			SpeedMultiplier = 4.4,
			StaminaDrainRate = 2,
			StaminaRegenRate = 12,
			MaxStamina = 100,
		},

		Height = GLOBAL_HEIGHT_LIMIT,
	},
}

return table.freeze(UFOConfigs)
