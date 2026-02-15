local Utils = require(script.Utils)
export type PerceptionConfig = {
	DetectionRange: number,
	LoseTargetRange: number?, -- гистерезис, чтобы не дёргаться
}

export type MovementConfig = {
	PatrolSpeed: number,
	RunSpeed: number,
}

export type LootConfig = {
	[string]: {
		Count: number?,
		Chance: number?,
	},
}

export type CombatConfig = {
	AttackRange: number,
	AttackCooldown: number,
	Damage: number?,
}

export type FleeConfig = {
	FleeDistance: number,
	FleeDuration: number,
}

export type PatrolConfig = {
	Mode: "Route" | "ToPoint",
	Center: Vector3?, -- если Mode == "ToPoint"
	Radius: number?, -- например 50
	GoalInterval: number?, -- как часто обновлять цель (например 2.0)
	ArriveDistance: number?, -- когда считаем "дошли" (например 6)
}

export type PathConfig = {
	RepathInterval: number,
	RepathDistance: number,
}

export type AIConfig = {
	TickRate: number, -- как часто brain tick'ается (менеджером)
	TargetingInterval: number,
}

export type EntityConfig = {
	Type: "Enemy" | "Passive",

	Perception: PerceptionConfig,
	Movement: MovementConfig,

	Loot: LootConfig?,
	Combat: CombatConfig?, -- только для Enemy
	Flee: FleeConfig?, -- только для Passive

	Patrol: PatrolConfig?,
	Path: PathConfig,
	AI: AIConfig,
}

--/ /-----------------------------------------------/ /--

local CANDIES_LOOT: LootConfig = {
	BlueCandy_V1 = { Count = math.random(1, 2), Chance = 0.25 },
	BlueCandy_V2 = { Count = math.random(1, 2), Chance = 0.25 },

	GreenCandy_V1 = { Count = math.random(1, 2), Chance = 0.25 },
	GreenCandy_V2 = { Count = math.random(1, 2), Chance = 0.25 },

	OrangeCandy_V2 = { Count = math.random(1, 2), Chance = 0.25 },

	PinkCandy_V2 = { Count = math.random(1, 2), Chance = 0.25 },

	PurpleCandy_V1 = { Count = math.random(1, 2), Chance = 0.25 },
	PurpleCandy_V2 = { Count = math.random(1, 2), Chance = 0.25 },

	RedCandy_V1 = { Count = math.random(1, 2), Chance = 0.25 },

	YellowCandy_V1 = { Count = math.random(1, 2), Chance = 0.25 },
	YellowCandy_V2 = { Count = math.random(1, 2), Chance = 0.25 },
}

--/ /-----------------------------------------------/ /--

local ZOMBIE_CONFIG: EntityConfig = {
	Type = "Enemy",

	Perception = {
		DetectionRange = 80,
		LoseTargetRange = 110,
	},

	Movement = {
		PatrolSpeed = 10,
		RunSpeed = 16,
	},

	Loot = CANDIES_LOOT,

	Combat = {
		AttackRange = 3,
		AttackCooldown = 1.2,
		Damage = 10,
	},

	Patrol = {
		Mode = "ToPoint",
		Center = Vector3.new(0, 17.5, 0),
		Radius = 50,
		GoalInterval = 2.0,
		ArriveDistance = 8,
	},

	Path = {
		RepathInterval = 1.0,
		RepathDistance = 8,
	},

	AI = {
		TickRate = 0.1,
		TargetingInterval = 0.5,
	},
}

--/ /-----------------------------------------------/ /--

local EntityConfigs: { [string]: EntityConfig } = {
	SimpleZombie = ZOMBIE_CONFIG,

	TallZombie = ZOMBIE_CONFIG,

	FireZombie = ZOMBIE_CONFIG,

	IceZombie = ZOMBIE_CONFIG,

	--/ /-----------------------------------------------/ /--

	Shadowcopy = {
		Type = "Enemy",

		Perception = {
			DetectionRange = 80,
			LoseTargetRange = 110,
		},

		Movement = {
			PatrolSpeed = 10,
			RunSpeed = 16,
		},

		Loot = {
			[Utils.getRandomLootName()] = { Count = math.random(2, 4), Chance = 0.5 },
			[Utils.getRandomCurrencyName()] = { Count = math.random(1, 2), Chance = 0.25 },
		},

		Combat = {
			AttackRange = 3,
			AttackCooldown = 1.2,
			Damage = 10,
		},

		Patrol = {
			Mode = "Route",
		},

		Path = {
			RepathInterval = 1.0,
			RepathDistance = 8,
		},

		AI = {
			TickRate = 0.1,
			TargetingInterval = 0.5,
		},
	},

	--/ /-----------------------------------------------/ /--

	Bunny = {
		Type = "Passive",

		Perception = {
			DetectionRange = 60,
			LoseTargetRange = 90,
		},

		Movement = {
			PatrolSpeed = 8,
			RunSpeed = 20,
		},

		Loot = CANDIES_LOOT,

		Flee = {
			FleeDistance = 40,
			FleeDuration = 3,
		},

		Patrol = {
			Mode = "Route",
		},

		Path = {
			RepathInterval = 0.6,
			RepathDistance = 10,
		},

		AI = {
			TickRate = 0.1,
			TargetingInterval = 0.4,
		},
	},
}

return table.freeze(EntityConfigs)
