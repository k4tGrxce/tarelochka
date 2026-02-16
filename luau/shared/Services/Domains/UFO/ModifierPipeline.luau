local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UFOConfigs = require(ReplicatedStorage.Shared.Configs.UFOConfigs)
local UFOUtils = require(ReplicatedStorage.Shared.Utils.UFOUtils)

local MP = {}
MP.__index = MP

type UFOConfig = UFOConfigs.UFOConfig

type UFOState = UFOUtils.UFOState

type SortedModifier = {
	Id: string,
	Priority: number,
	Modifier: ModifierConfig,
}

export type ModifierConfig = {
	Priority: number?, -- порядок применения
	AppliesTo: (state: UFOState, data: any) -> boolean,
	Apply: (state: UFOState, data: any, config: UFOConfig) -> number,
}

export type MP = typeof(MP) & {
	modifiers: { SortedModifier },
}

--/ /-----------------------------------------------/ /--

local function sortModifiers(from: { [string]: any }): { SortedModifier }
	local to: { SortedModifier } = {}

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

	return to
end

--/ /-----------------------------------------------/ /--

function MP.new(modifiers: { [any]: any }): MP
	local self = setmetatable({}, MP)
	self.modifiers = sortModifiers(modifiers)
	return self
end

--/ /-----------------------------------------------/ /--

function MP.modify(self: MP, state: UFOState, data: any, config: UFOConfig): any
	local result: any?
	for _, entry in ipairs(self.modifiers) do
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

function MP.apply(self: MP, state: UFOState, data: any, config: UFOConfig)
	for _, entry in ipairs(self.modifiers) do
		local modifier = entry.Modifier
		if modifier.AppliesTo(state, data) then
			modifier.Apply(state, data, config)
		end
	end
end

return table.freeze(MP) :: MP
