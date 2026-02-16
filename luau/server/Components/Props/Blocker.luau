local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseComponent = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseComponent)
local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)
local ComponentUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ComponentUtils)

local Blocker = setmetatable({}, BaseComponent)
Blocker.__index = Blocker

export type Blocker = typeof(Blocker) & {} & ComponentUtils.Component<{
	BlockerType: string,
}, BasePart>

function Blocker.new(inst: Instance)
	local self = setmetatable({}, Blocker) :: Blocker
	BaseComponent.constructor(self, inst)
	self.instance.Transparency = 1
	return self
end

return Component(script.Name, Blocker, { ancestorWhiteList = { workspace.Game } })
