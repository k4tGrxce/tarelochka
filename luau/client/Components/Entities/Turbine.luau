local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseComponent = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseComponent)
local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)
local ComponentUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ComponentUtils)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local Scanner = require(ReplicatedStorage.Shared.Modules.Scanner)

local T = setmetatable({}, BaseComponent)
T.__index = T

type Component<A, T> = ComponentUtils.Component<A, T>

export type T = typeof(T) & Component<{
	Active: boolean,
}, Model> & {}

function T.new(inst: Instance): T
	local self = setmetatable({}, T) :: T
	BaseComponent.constructor(self, inst)
	return self
end

function T.onStart(self: T)
	self:attach(Observers.observeAttribute(self.instance, "Active", function(active)
		self:toggleTurbine(active)
	end))
end

--/ /-----------------------------------------------/ /--

function T.toggleTurbine(self: T, active: boolean)
	Scanner.toggleEmitters(self.instance, active)
	Scanner.toggleSounds(self.instance, active)
	Scanner.toggleLights(self.instance, active)
end

return Component(script.Name, T, { ancestorWhiteList = { workspace.Game } })
