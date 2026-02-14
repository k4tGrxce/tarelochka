local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseComponent = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseComponent)
local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)
local ComponentUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ComponentUtils)

local W = setmetatable({}, BaseComponent)
W.__index = W

export type W = typeof(W) & {
	_pointLight: PointLight,
} & ComponentUtils.Component<{}, BasePart>

local LIGHT_BRIGHTNESS = 0.5

local function createPointLight(lake: BasePart): PointLight
	local pl = Instance.new("PointLight")
	pl.Color = lake.Color
	pl.Brightness = LIGHT_BRIGHTNESS
	pl.Range = math.floor(lake.Size.Z / 2)
	pl.Shadows = true
	pl.Parent = lake
	return pl
end

function W.new(inst: Instance)
	local self = setmetatable({}, W) :: W
	BaseComponent.constructor(self, inst)
	self._pointLight = createPointLight(self.instance)
	return self
end

return Component(script.Name, W, { ancestorWhiteList = { workspace.Game } })
