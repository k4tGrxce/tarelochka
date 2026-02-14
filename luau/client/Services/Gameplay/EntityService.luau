local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)

local ES = {}
ES._entityById = {} :: { [string]: Model }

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
		self:_indexEntity(entity)
		return function()
			self:_unindexEntity(entity)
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
