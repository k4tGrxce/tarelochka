local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local EntityConfigs = require(ReplicatedStorage.Shared.Configs.EntityConfigs)
local Interval = require(ReplicatedStorage.Shared.Modules.Interval)
local LootService = require(ServerScriptService.Server.Services.Core.LootService)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signals = require(ServerScriptService.Server.Data.Signals)

local ES = {}
ES._entities = {} :: { [Entity]: true }

type Entity = {
	isAlive: (self: Entity) -> boolean,
	tickAI: (self: Entity, step: number) -> (),
	[any]: any,
}

export type ES = typeof(ES) & {
	networker: Networker.Networker,
}

local UPDATE_AI_INTERVAL = 0.1

function ES.init(self: ES)
	self.networker = Networker.new(script.Name, self, {})
end

function ES.start(self: ES)
	Signals.Entity.Attack:Connect(function(entity, character)
		local config = EntityConfigs[entity.Name]
		if not config or not config.Combat then
			return
		end

		if not Players:GetPlayerFromCharacter(character) then
			return
		end

		local hum = character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum:TakeDamage(config.Combat.Damage)
		end
	end)

	Signals.Entity.Died:Connect(function(entity)
		local config = EntityConfigs[entity.Name]
		if not config or not config.Loot then
			return
		end

		local cframe = entity:GetPivot()
		for name, data in pairs(config.Loot) do
			local chance = data.Chance
			local count = data.Count or 1

			if (not chance) or (math.random() <= chance) then
				for _ = 1, count do
					LootService:spawn(name, cframe)
				end
			end
		end
	end)

	Interval.onHeartbeat(UPDATE_AI_INTERVAL, function()
		for entity in pairs(self._entities) do
			if entity:isAlive() then
				entity:tickAI(UPDATE_AI_INTERVAL)
			end
		end
	end)
end

--/ /-----------------------------------------------/ /--

function ES.addEntity(self: ES, entity: Entity)
	self._entities[entity] = true
end

function ES.removeEntity(self: ES, entity: Entity)
	self._entities[entity] = nil
end

return Service(script.Name, ES) :: ES
