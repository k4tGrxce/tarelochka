local Utils = require(script.Utils)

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

local function merge(): { [string]: any }
	local entities: { [string]: any } = {}
	for _, module in ipairs(script:GetDescendants()) do
		if module:IsA("ModuleScript") then
			for k, v in pairs(require(module)) do
				entities[k] = v
			end
		end
	end
	return entities
end

return table.freeze(merge())
