local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local ChopService = require(ServerScriptService.Server.Services.Domains.Chopping.ChopService)
local Effecter = require(ReplicatedStorage.Shared.Modules.Effecter)
local WeaponConfigs = require(ReplicatedStorage.Shared.Configs.WeaponConfigs)

type WeaponConfig = WeaponConfigs.WeaponConfig

export type HitData = {
	Player: Player,
	Result: {
		HitModel: Model,
		HitPosition: Vector3,
	},
}

export type HitHandler = {
	Priority: number?,
	AppliesTo: (data: HitData) -> boolean,
	Handle: (data: HitData, config: WeaponConfig) -> (),
}

local HitHandlers: { [string]: HitHandler } = {
	DamageHumanoid = {
		AppliesTo = function(data)
			return data.Result.HitModel ~= nil
		end,

		Handle = function(data, config)
			local model = data.Result.HitModel
			local isPlayer = Players:GetPlayerFromCharacter(model)
			if isPlayer then
				return
			end

			local humanoid = model:FindFirstChildOfClass("Humanoid")
			if humanoid then
				humanoid:TakeDamage(config.Damage)
			end
		end,
	},

	Chopping = {
		AppliesTo = function(data)
			return data.Result.HitModel ~= nil and data.Result.HitPosition ~= nil
		end,

		Handle = function(data, config)
			local choppped = ChopService:chopModel(data.Player, data.Result.HitModel, config.Damage)
			if choppped then
				Effecter.emitAtPosition("Electricity-Impact", data.Result.HitPosition)
			end
		end,
	},
}

return table.freeze(HitHandlers)
