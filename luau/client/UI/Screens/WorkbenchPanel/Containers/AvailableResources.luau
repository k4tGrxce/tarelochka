local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local BaseResourceConfigs = require(ReplicatedStorage.Shared.Configs.BaseResourceConfigs)
local ResourceCounter = require(StarterPlayer.StarterPlayerScripts.Client.UI.Elements.ResourceCounter)

local AR = {}
AR.__index = AR

type ResourceCounter = ResourceCounter.RS

export type AR = typeof(AR) & {
	_counters: { [string]: ResourceCounter },

	frame: Frame,
}

function AR.new(frame: Frame): AR
	local self = setmetatable({}, AR)
	self._counters = {}
	self.frame = frame
	return self :: AR
end

--/ /-----------------------------------------------/ /--

function AR.configure(self: AR)
	self:_configureResourceCounters()
end

function AR._configureResourceCounters(self: AR)
	for name in pairs(BaseResourceConfigs) do
		local c = ResourceCounter.new(name)
		c:configure()
		c:setParent(self.frame)
		self._counters[name] = c
	end
end

--/ /-----------------------------------------------/ /--

function AR.updateResources(self: AR, resources: { [string]: number }?)
	for name, counter in pairs(self._counters) do
		counter:setCount(resources and resources[name] or 0)
	end
end

return table.freeze(AR) :: AR
