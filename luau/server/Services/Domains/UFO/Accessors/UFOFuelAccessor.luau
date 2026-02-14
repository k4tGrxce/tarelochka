local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UFOConfigs = require(ReplicatedStorage.Shared.Configs.UFOConfigs)
local UFOUtils = require(ReplicatedStorage.Shared.Utils.UFOUtils)

local UFA = {}

type UFOState = UFOUtils.UFOState

type UFOConfig = UFOConfigs.UFOConfig

export type UFA = typeof(UFA) & {}

function UFA.has(state: UFOState): boolean
	return state.Fuel > 0
end

function UFA.consume(state: UFOState, config: UFOConfig, dt: number)
	local loss = config.FuelDrainRate * dt
	local fuel = state.Fuel - loss
	state.Fuel = math.max(fuel, 0)
end

function UFA.add(state: UFOState, config: UFOConfig, amount: number)
	state.Fuel = math.clamp(state.Fuel + amount, 0, config.FuelLimit)
end

return UFA :: UFA
