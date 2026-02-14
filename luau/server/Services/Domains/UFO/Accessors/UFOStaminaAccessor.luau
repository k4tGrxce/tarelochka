local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UFOConfigs = require(ReplicatedStorage.Shared.Configs.UFOConfigs)
local UFOUtils = require(ReplicatedStorage.Shared.Utils.UFOUtils)

local USA = {}

type UFOState = UFOUtils.UFOState

type UFOConfig = UFOConfigs.UFOConfig

export type USA = typeof(USA) & {}

function USA.has(state: UFOState): boolean
	return state.Stamina > 0
end

function USA.consume(state: UFOState, config: UFOConfig, dt: number)
	local loss = config.Turbine.StaminaDrainRate * dt
	local stamina = state.Stamina - loss
	state.Stamina = math.max(stamina, 0)
end

function USA.regen(state: UFOState, config: UFOConfig, dt: number)
	state.Stamina = math.clamp(state.Stamina + config.Turbine.StaminaRegenRate * dt, 0, config.Turbine.MaxStamina)
end

return USA :: USA
