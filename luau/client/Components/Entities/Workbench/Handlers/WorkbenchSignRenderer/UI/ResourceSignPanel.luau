local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local BaseSurface = require(ReplicatedStorage.Shared.UI.Surfaces.BaseSurface)
local ResourceCounter = require(StarterPlayer.StarterPlayerScripts.Client.UI.Elements.ResourceCounter)

local RSP = setmetatable({}, BaseSurface)
RSP.__index = RSP

type ResourceCounter = ResourceCounter.RS

type ResourceCounters = { [string]: ResourceCounter }

export type RSP = typeof(RSP) & BaseSurface.BaseSurface & {
	panel: Frame,
	resourceCounters: ResourceCounters,
}

function RSP.new(): RSP
	local self = setmetatable({}, RSP) :: RSP
	BaseSurface.constructor(self, script.Name)

	self.panel = self.gui:FindFirstChildOfClass("Frame") :: Frame
	self.resourceCounters = {}

	return self
end

--/ /-----------------------------------------------/ /--

function RSP.updateResource(self: RSP, name: string, value: number)
	local counter = self:getOrCreateCounter(name)
	counter:setCount(value)
end

function RSP.getOrCreateCounter(self: RSP, resource: string): ResourceCounter
	local allCounters = self.resourceCounters
	local counter = allCounters[resource]
	if counter then
		return counter
	end

	counter = ResourceCounter.new()
	counter:configure(resource)
	counter:setParent(self.panel)

	allCounters[resource] = counter
	return counter
end

return RSP :: RSP
