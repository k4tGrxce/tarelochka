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

local Passive: { [string]: EntityConfig } = {
	Bunny = {
		Type = "Passive",

		Stats = {
			Health = 50,
		},

		Perception = {
			DetectionRange = 60,
			LoseTargetRange = 90,
		},

		Movement = {
			PatrolSpeed = 8,
			RunSpeed = 20,
		},

		Loot = Utils.CANDIES_LOOT,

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

return table.freeze(Passive)
