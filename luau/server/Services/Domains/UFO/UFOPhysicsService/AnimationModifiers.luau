local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tags = require(ReplicatedStorage.Shared.Data.Tags)
local UFOConfigs = require(ReplicatedStorage.Shared.Configs.UFOConfigs)
local UFOUtils = require(ReplicatedStorage.Shared.Utils.UFOUtils)

type UFOState = UFOUtils.UFOState

type UFOConfig = UFOConfigs.UFOConfig

type InputState = UFOUtils.InputState

export type UFOData = {
	Model: Model,
	Input: InputState,
}

export type ModifierConfig = {
	Priority: number?, -- порядок применения
	AppliesTo: (state: UFOState, data: UFOData) -> boolean,
	Apply: (state: UFOState, data: UFOData, config: UFOConfig) -> number,
}

local AnimationModifiers: { [string]: ModifierConfig } = {
	TurbineActivity = {
		AppliesTo = function(state)
			return state.Gears["Turbine"] ~= nil
		end,

		Apply = function(_, data)
			local turbines = CollectionService:GetTagged(Tags.Turbine)
			for _, turbine in ipairs(turbines) do
				if not turbine:IsDescendantOf(data.Model) then
					continue
				end

				local active = data.Input.Boost
				local alreadyActive = turbine:GetAttribute("Active")
				if alreadyActive ~= active then
					turbine:SetAttribute("Active", active)
				end
			end
		end,
	},

	FuelAmount = {
		AppliesTo = function(state)
			return state.Fuel ~= nil
		end,

		Apply = function(state, data)
			data.Model:SetAttribute("Fuel", state.Fuel)
		end,
	},

	StaminaAmount = {
		AppliesTo = function(state)
			return state.Stamina ~= nil
		end,

		Apply = function(state, data)
			data.Model:SetAttribute("Stamina", state.Stamina)
		end,
	},
}

return table.freeze(AnimationModifiers)
