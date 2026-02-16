local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Randomizer = require(ReplicatedStorage.Shared.Modules.Randomizer)

export type StatsConfig = {
	Health: number,
	Protection: number?,
}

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
	Stats: StatsConfig,

	Perception: PerceptionConfig,
	Movement: MovementConfig,

	Loot: LootConfig?,
	Combat: CombatConfig?, -- только для Enemy
	Flee: FleeConfig?, -- только для Passive

	Patrol: PatrolConfig?,
	Path: PathConfig,
	AI: AIConfig,
}

local U = {}
U.AVAILABLE_LOOT = {
	BasicChest = 0.33,
	GoodChest = 0.24,
	AlienChest = 0.12,
	GoldenChest = 0.10,
	DiamondChest = 0.07,
	RubyChest = 0.06,
	ShadowChest = 0.03,
	RainbowChest = 0.015,
	AngelChest = 0.009,
	SpookyChest = 0.005,
}
U.AVAILABLE_CURRENCY = {
	Coins = 0.20,
	Diamond = 0.04,
}

U.CANDIES_LOOT = {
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
} :: LootConfig

function U.getRandomLootName(): string?
	return Randomizer.fetchRandom(U.AVAILABLE_LOOT)
end

function U.getRandomCurrencyName(): string?
	return Randomizer.fetchRandom(U.AVAILABLE_CURRENCY)
end

return table.freeze(U)
