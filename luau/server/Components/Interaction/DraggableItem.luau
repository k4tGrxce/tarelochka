local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseComponent = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseComponent)
local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)
local ComponentUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ComponentUtils)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local Scanner = require(ReplicatedStorage.Shared.Modules.Scanner)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)

local D = setmetatable({}, BaseComponent)
D.__index = D

export type D = typeof(D) & ComponentUtils.Component<{}, Instance> & {}

function D.new(inst: Instance): D
	local self = setmetatable({}, D) :: D
	BaseComponent.constructor(self, inst)

	self:attach(Observers.observeAttribute(inst, "DraggedBy", function()
		self:togglePrompts(false)
		return function()
			self:togglePrompts(true)
		end
	end))

	return self
end

function D.togglePrompts(self: D, enabled: boolean)
	Scanner.togglePrompts(self.instance, enabled)
end

return Component(Tags.Draggable, D, { ancestorWhiteList = { workspace.Game } })
