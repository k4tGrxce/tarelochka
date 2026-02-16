local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)

local ES = {}
ES._entityById = {} :: { [string]: Model }

ES.BossAdded = Signal.new() :: Signal.Signal<Model>
ES.BossRemoved = Signal.new() :: Signal.Signal<Model>
ES.BossHealthChanged = Signal.new() :: Signal.Signal<Model, number>

export type ES = typeof(ES) & {
	networker: Networker.Networker,
}

--/ /-----------------------------------------------/ /--

local function getId(model: Model): string?
	local id = model:GetAttribute("Id")
	if id == nil then
		return nil
	end
	return tostring(id)
end

--/ /-----------------------------------------------/ /--

function ES.init(self: ES)
	self._entityById = {}
	self.networker = Networker.new(script.Name, self, {})
end

function ES.start(self: ES)
	Observers.observeTag(Tags.Entity, function(entity)
		if not entity:IsDescendantOf(workspace) then
			return
		end

		self:_indexEntity(entity)
		return function()
			self:_unindexEntity(entity)
		end
	end)

	Observers.observeTag(Tags.Boss, function(boss)
		if not boss:IsDescendantOf(workspace) then
			return
		end

		local hum = boss:WaitForChild("Humanoid")
		local hpCleanup = Observers.observeProperty(hum, "Health", function()
			self.BossHealthChanged:Fire(boss, hum.Health)
		end)

		self.BossAdded:Fire(boss)
		return function()
			self.BossRemoved:Fire(boss)
			hpCleanup()
		end
	end)
end

--/ /-----------------------------------------------/ /--

function ES.getEntity(self: ES, id: string): Model?
	return self._entityById[id]
end

--/ /-----------------------------------------------/ /--

function ES._indexEntity(self: ES, entity: Model)
	local id = getId(entity)
	if id then
		self._entityById[id] = entity
	end
end

function ES._unindexEntity(self: ES, entity: Model)
	local id = getId(entity)
	if id and self._entityById[id] == entity then
		self._entityById[id] = nil
	end
end

return Service(script.Name, ES) :: ES
