local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AnimationModifiers = require(script.Parent.AnimationModifiers)
local MovementModifiers = require(script.Parent.MovementModifiers)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local UFOConfigs = require(ReplicatedStorage.Shared.Configs.UFOConfigs)
local UFOUtils = require(ReplicatedStorage.Shared.Utils.UFOUtils)

local MP = {}

type UFOConfig = UFOConfigs.UFOConfig

type UFOState = UFOUtils.UFOState

type MovementModifierConfig = MovementModifiers.ModifierConfig

type AnimationModifierConfig = AnimationModifiers.ModifierConfig

type SortedModifier = {
	Id: string,
	Priority: number,
	Modifier: MovementModifierConfig & AnimationModifierConfig,
}

export type MovementData = MovementModifiers.MovementData

export type UFOData = AnimationModifiers.UFOData

export type MP = typeof(MP) & {
	movementModifiers: { SortedModifier },
	animationModifiers: { SortedModifier },
}

function MP.init(self: MP)
	self.movementModifiers = {}
	self.animationModifiers = {}
end

function MP.start(self: MP)
	local function sortModifiers(to: { SortedModifier }, from: { [string]: any })
		for id, modifier in pairs(from) do
			table.insert(to, {
				Id = id,
				Modifier = modifier,
				Priority = modifier.Priority or 0,
			})
		end

		table.sort(to, function(a, b)
			return a.Priority < b.Priority
		end)
	end

	sortModifiers(self.movementModifiers, MovementModifiers)
	sortModifiers(self.animationModifiers, AnimationModifiers)
end

--/ /-----------------------------------------------/ /--

function MP.applyMovementModifiers(self: MP, state: UFOState, data: MovementData, config: UFOConfig): MovementData
	local result: MovementData?
	for _, entry in ipairs(self.movementModifiers) do
		local modifier = entry.Modifier
		if modifier.AppliesTo(state, data) then
			result = modifier.Modify(state, data, config)
			if result then
				data = result
			end
		end
	end
	return data
end

function MP.applyAnimationModifiers(self: MP, state: UFOState, data: UFOData, config: UFOConfig)
	for _, entry in ipairs(self.animationModifiers) do
		local modifier = entry.Modifier
		if modifier.AppliesTo(state, data) then
			modifier.Apply(state, data, config)
		end
	end
end

return Service(script.Name, MP) :: MP
