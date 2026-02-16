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

local ZOMBIE_BOSS_CONFIG: EntityConfig = {
	Type = "Enemy",

	Stats = {
		Health = 25_000,
	},

	Perception = {
		DetectionRange = 400,
		LoseTargetRange = 500,
	},

	Movement = {
		PatrolSpeed = 24,
		RunSpeed = 36,
	},

	Loot = {
		GoldenChest = { Count = math.random(4, 8), Chance = 0.75 },
		RainbowChest = { Count = math.random(4, 8), Chance = 0.75 },

		[Utils.getRandomCurrencyName()] = { Count = math.random(4, 8), Chance = 1 },
	},

	Combat = {
		AttackRange = 30,
		AttackCooldown = 2,
		Damage = 60,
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
		TargetingInterval = 0.25,
	},
}

--/ /-----------------------------------------------/ /--

local Bosses: { [string]: EntityConfig } = {
	BigZombie = ZOMBIE_BOSS_CONFIG,

	BigFireZombie = ZOMBIE_BOSS_CONFIG,

	BigShadowZombie = {
		Type = "Enemy",

		Stats = {
			Health = 50_000,
		},

		Perception = {
			DetectionRange = 400,
			LoseTargetRange = 500,
		},

		Movement = {
			PatrolSpeed = 24,
			RunSpeed = 36,
		},

		Loot = {
			AlienChest = { Count = math.random(8, 12), Chance = 0.75 },
			AngelChest = { Count = math.random(8, 12), Chance = 0.75 },

			[Utils.getRandomCurrencyName()] = { Count = math.random(4, 8), Chance = 1 },
		},

		Combat = {
			AttackRange = 30,
			AttackCooldown = 2,
			Damage = 100,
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
			TargetingInterval = 0.25,
		},
	},
}

return table.freeze(Bosses)
