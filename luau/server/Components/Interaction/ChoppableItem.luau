local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local BaseComponent = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseComponent)
local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)
local ComponentUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ComponentUtils)
local Items = require(ReplicatedStorage.Shared.Configs.Items)
local LootService = require(ServerScriptService.Server.Services.Core.LootService)
local Math = require(ReplicatedStorage.Shared.Modules.Math)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local Randomizer = require(ReplicatedStorage.Shared.Modules.Randomizer)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)
local Trees = require(ServerScriptService.Server.Data.Trees)

local C = setmetatable({}, BaseComponent)
C.__index = C

export type C = typeof(C) & ComponentUtils.Component<{
	Health: number,
}, Instance> & {}

--/ /-----------------------------------------------/ /--

local function validate(inst: Instance): boolean
	local name = inst.Name
	if Trees[name] then
		return true
	end
	local config = Items[name]
	return config and config.C
end

--/ /-----------------------------------------------/ /--

function C.new(inst: Instance): C
	local self = setmetatable({}, C) :: C
	BaseComponent.constructor(self, inst)
	return self
end

function C.onStart(self: C)
	self:attach(Observers.observeAttribute(self.instance, "Health", function()
		self:_onHealthChanged()
		return function() end
	end))

	if not validate(self.instance) then
		self.instance:RemoveTag(Tags.Choppable)
		return
	end

	local health, onDestroy = self:_resolveHealthAndDrop()
	self.attributes.Health = health

	self:connect(self.instance.Destroying:Once(function()
		if (self.attributes.Health or 0) <= 0 then
			task.defer(onDestroy)
		end
	end))
end

function C._resolveHealthAndDrop(self: C): (number, () -> ())
	if self.instance:HasTag(Tags.Tree) then
		local cfg = Trees[self.instance.Name]

		return cfg.Health,
			function()
				local spawned = self:_spawnLoot(cfg.Wood, cfg.WoodCount)
				if Randomizer.roll(cfg.WoodScaleChance) then
					for _, model in ipairs(spawned) do
						model:ScaleTo(cfg.WoodScaleFactor)
					end
				end

				if Randomizer.roll(cfg.SaplingChance) then
					self:_spawnLoot(`[{self.instance.Name}] Sapling`, cfg.SaplingCount)
				end
			end
	end

	local cfg = Items[self.instance.Name].Choppable
	return cfg.Health, function()
		for name, count in pairs(cfg.Drop) do
			self:_spawnLoot(name, count)
		end
	end
end

--/ /-----------------------------------------------/ /--

function C._spawnLoot(self: C, name: string, count: number): { Model }
	local cf = Math.getAroundCFrame(self.instance)
	local spawned: { Model } = {}
	for _ = 1, count do
		local model = LootService:spawn(name, cf)
		if model then
			table.insert(spawned, model)
		end
	end
	return spawned
end

function C._onHealthChanged(self: C)
	if (self.attributes.Health or 1) <= 0 then
		self.instance:Destroy()
	end
end

return Component(Tags.Choppable, C, { ancestorWhiteList = { workspace.Game } })
