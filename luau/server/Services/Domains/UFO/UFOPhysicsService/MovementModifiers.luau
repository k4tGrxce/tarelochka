local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GearConfigs = require(ReplicatedStorage.Shared.Configs.GearConfigs)
local UFOConfigs = require(ReplicatedStorage.Shared.Configs.UFOConfigs)
local UFOUtils = require(ReplicatedStorage.Shared.Utils.UFOUtils)

type UFOState = UFOUtils.UFOState

type UFOConfig = UFOConfigs.UFOConfig

type InputState = UFOUtils.InputState

export type MovementData = {
	dt: number,
	Input: InputState,
	MoveDirection: Vector3,
	Offset: Vector3,
	VerticalOffset: number,
	SpeedMultiplier: number,
}

export type ModifierConfig = {
	Priority: number?, -- порядок применения
	AppliesTo: (state: UFOState, data: MovementData) -> boolean,
	Modify: (state: UFOState, data: MovementData, config: UFOConfig) -> number,
}

local TURBINE_SPEED_MULTIPLIERS = {
	[1] = 1.00,
	[2] = 1.29,
	[3] = 1.35,
	[4] = 1.55,
	[5] = 1.70,
	[6] = 1.80,
}

local MovementModifiers: { [string]: ModifierConfig } = {
	TurbineBoost = {
		Priority = 0,

		AppliesTo = function(state, data)
			return state.Gears["Turbine"] ~= nil and state.Stamina >= 1 and data.Input.Boost
		end,

		Modify = function(state, data, config)
			local turbineState = state.Gears["Turbine"]
			local turbineConfig = GearConfigs[turbineState.GearId]
			if not turbineConfig then
				return
			end

			local turbineMult = TURBINE_SPEED_MULTIPLIERS[turbineConfig.Level]
			local speedMult = config.Turbine.SpeedMultiplier * turbineMult
			data.SpeedMultiplier *= speedMult

			return data
		end,
	},

	Vertical = {
		Priority = 1,

		AppliesTo = function(_, data)
			return data.Input.Ascend or data.Input.Descend
		end,

		Modify = function(_, data, config)
			if data.Input.Ascend then
				data.VerticalOffset += config.AscendSpeed * data.dt
			end

			if data.Input.Descend then
				data.VerticalOffset -= config.AscendSpeed * data.dt
			end

			return data
		end,
	},

	Horizontal = {
		Priority = 100,

		AppliesTo = function()
			return true
		end,

		Modify = function(_, data, config)
			data.Offset += Vector3.new(0, data.VerticalOffset, 0)
			data.Offset += data.MoveDirection * config.MoveSpeed * data.SpeedMultiplier * data.dt
			return data
		end,
	},
}

return table.freeze(MovementModifiers)
