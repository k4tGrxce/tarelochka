local Utils = require(script.Parent.Utils)

export type StatsConfig = Utils.StatsConfig

export type PerceptionConfig = Utils.PerceptionConfig

export type MovementConfig = Utils.MovementConfig

export type LootConfig = Utils.LootConfig

export type CombatConfig = Utils.CombatConfig

export type FleeConfig = Utils.FleeConfig

export type PatrolConfig = Utils.PatrolConfig

export type PathConfig = Utils.PathConfig

export type AIConfig = Utils.AIConfig

export type EntityConfig = Utils.EntityConfig

--/ /-----------------------------------------------/ /--

local ZOMBIE_CONFIG: EntityConfig = {
	Type = "Enemy",

	Stats = {
		Health = 750,
	},

	Perception = {
		DetectionRange = 80,
		LoseTargetRange = 110,
	},

	Movement = {
		PatrolSpeed = 24,
		RunSpeed = 32,
	},

	Loot = Utils.CANDIES_LOOT,

	Combat = {
		AttackRange = 5,
		AttackCooldown = 0.8,
		Damage = 25,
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

local Enemies: { [string]: EntityConfig } = {
	SimpleZombie = ZOMBIE_CONFIG,

	TallZombie = ZOMBIE_CONFIG,

	FireZombie = ZOMBIE_CONFIG,

	IceZombie = ZOMBIE_CONFIG,

	Shadowcopy = {
		Type = "Enemy",

		Stats = {
			Health = 1_000,
		},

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
}

return table.freeze(Enemies)
