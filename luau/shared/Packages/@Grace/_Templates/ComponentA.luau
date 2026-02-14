-- local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)
-- local ComponentUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ComponentUtils)

-- local ComponentA = {}
-- ComponentA.__index = ComponentA

-- export type ComponentA = typeof(ComponentA) & ComponentUtils.Component<{}, BasePart> & {}

-- function ComponentA.new(inst: Instance): ComponentA
-- 	local self = setmetatable({}, ComponentA)
-- 	self.instance = inst
-- 	return self
-- end

-- function ComponentA.onStart(self: ComponentA)
-- 	self.instance.Color = Color3.fromRGB(255, 0, 0)
-- end

-- return Component(script.Name, ComponentA, { ancestorWhiteList = { workspace.Game } })

return {}
