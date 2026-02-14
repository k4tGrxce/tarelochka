local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local ActiveReceiptsContext = require(StarterPlayer.StarterPlayerScripts.Client.Contexts.ActiveReceiptsContext)
local ActiveResourcesContext = require(StarterPlayer.StarterPlayerScripts.Client.Contexts.ActiveResourcesContext)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)
local UFOCraftUtils = require(ReplicatedStorage.Shared.Utils.UFOCraftUtils)

local URS = {}
URS._resources = {} :: { [string]: Resources }
URS.Changed = Signal.new() :: Signal.Signal<string, Resources>
URS.UnitChanged = Signal.new() :: Signal.Signal<string, number, number>

export type Resources = { [string]: number }

export type ResourceSnapshot = UFOCraftUtils.ResourceSnapshot

export type URS = typeof(URS) & {
	_fetched: boolean,
	networker: Networker.Client,
}

function URS.init(self: URS)
	self._fetched = false
	self.networker = Networker.Client.new(script.Name, self, {
		{
			Handler = self._updateResources,
		},
	})
end

function URS.start(self: URS)
	Observers.observeTag(Tags.UFO, function(ufo)
		local ufoId = ufo:GetAttribute("Id")
		if not ufoId then
			return
		end

		self._resources[ufoId] = self:getResources(ufoId)
		return function()
			self._resources[ufoId] = nil
		end
	end)

	self.Changed:Connect(function(ufoId)
		local receiptsCtx = ActiveReceiptsContext:get()
		if receiptsCtx and receiptsCtx.UfoId == ufoId then
			self:setActiveResourcesOf(ufoId)
		end
	end)
end

--/ /-----------------------------------------------/ /--

function URS.setActiveResourcesOf(self: URS, ufoId: string)
	local resources = self:getResources(ufoId)
	ActiveResourcesContext:set(resources)
end

--/ /-----------------------------------------------/ /--

function URS.getResources(self: URS, ufoId: string): Resources
	local data = self._resources[ufoId]
	if not data and not self._fetched then
		self._fetched = true
		data = self.networker:fetch("_fetchResources", ufoId)
		if data then
			self:_updateResources(ufoId, data)
		end
	end
	return data or {}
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

function URS._updateResources(self: URS, ufoId: string, deltaResources: Resources)
	if next(deltaResources) == nil then
		return
	end

	local data = self:getResources(ufoId)
	for name, value in pairs(deltaResources) do
		data[name] = value
		self.UnitChanged:Fire(ufoId, name, data[name])
	end

	self._resources[ufoId] = data
	self.Changed:Fire(ufoId, self._resources[ufoId])
end

return Service(script.Name, URS) :: URS
