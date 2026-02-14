local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Items = require(ReplicatedStorage.Shared.Configs.Items)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)
local UFOCraftUtils = require(ReplicatedStorage.Shared.Utils.UFOCraftUtils)

local URS = {}
URS._resources = {} :: { [string]: Resources }

type ItemConfig = Items.ItemConfig

export type Resources = UFOCraftUtils.Resources

export type ResourceSnapshot = UFOCraftUtils.ResourceSnapshot

export type URS = typeof(URS) & {
	networker: Networker.Server,
}

local INITIAL_STUDIO_RESOURCES = {
	Wood = 100,
	Scrap = 100,
	Fabric = 100,
	AlienComponent = 100,
	RainbowComponent = 100,
}

--/ /-----------------------------------------------/ /--

local function calculateUnit(model: Model, config: ItemConfig): number
	local unit: number
	if config.Unit == "Kg" then
		unit = model:GetScale() * 10
	else
		unit = 1
	end
	return unit
end

--/ /-----------------------------------------------/ /--

function URS.init(self: URS)
	self.networker = Networker.Server.new(script.Name, self, {
		{
			Handler = self._fetchResources,
			Debounce = 0.1,
		},
	})
end

function URS.start(self: URS)
	Observers.observeTag(Tags.UFO, function(ufo)
		local ufoId = ufo:GetAttribute("Id")
		if not ufoId then
			return
		end

		self._resources[ufoId] = {}

		if RunService:IsStudio() then
			self:addResources(ufoId, INITIAL_STUDIO_RESOURCES)
		end

		return function()
			self._resources[ufoId] = nil
		end
	end)
end

--/ /-----------------------------------------------/ /--

function URS.toResources(self: URS, ufoId: string, model: Model)
	local config = Items[model.Name]
	if not config then
		return
	end

	local resources: { [string]: number } = {}
	local baseResources = config.Scrappable

	if baseResources then
		resources = baseResources
	else
		local unit = calculateUnit(model, config)
		resources[model.Name] = unit
	end

	if model.Parent then
		model:Destroy()
	end

	self:addResources(ufoId, resources)
end

function URS.getResources(self: URS, ufoId: string): Resources
	local data = self._resources[ufoId]
	if not data then
		data = {}
		self._resources[ufoId] = {}
	end
	return data
end

function URS.addResources(self: URS, ufoId: string, deltaResources: Resources)
	local data = self:getResources(ufoId)
	local toSend: { [string]: number } = {}

	for name, delta in pairs(deltaResources) do
		data[name] = math.max((data[name] or 0) + delta, 0)
		toSend[name] = data[name]
	end

	if next(toSend) ~= nil then
		self.networker:fireAll("_updateResources", ufoId, toSend)
	end
end

function URS.consumeResources(self: URS, ufoId: string, deltaResources: Resources)
	local resources = table.clone(deltaResources)
	for name, value in pairs(resources) do
		if value > 0 then
			resources[name] = -value
		end
	end
	self:addResources(ufoId, resources)
end

function URS.enoughResources(self: URS, ufoId: string, resources: Resources): boolean
	local snap = self:getSnapshot(ufoId)
	return UFOCraftUtils.enoughResources(snap, resources)
end

function URS.getSnapshot(self: URS, ufoId: string): ResourceSnapshot
	local data = self:getResources(ufoId)
	return UFOCraftUtils.createSnapshot(data)
end

--/ /-----------------------------------------------/ /--

function URS._fetchResources(self: URS, _: Player, ufoId: string): Resources
	return self:getResources(ufoId)
end

return Service(script.Name, URS) :: URS
