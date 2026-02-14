local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local BaseComponent = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseComponent)
local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)
local ComponentUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ComponentUtils)
local PropSpawnService = require(ServerScriptService.Server.Services.Domains.PropSpawning.PropSpawnService)

local SP = setmetatable({}, BaseComponent)
SP.__index = SP

type Component<A, T> = ComponentUtils.Component<A, T>

export type SP = typeof(SP) & Component<{
	PropName: string,
	Density: number,
	RotationVariance: Vector2,
	ScaleVariance: Vector2,
	Offset: Vector3,
	IgnoreWater: boolean?,
}, BasePart> & {}

function SP.new(inst: Instance): SP
	local self = setmetatable({}, SP) :: SP
	BaseComponent.constructor(self, inst)
	return self
end

function SP.onStart(self: SP)
	task.defer(function()
		PropSpawnService:spawnProps(self.instance, {
			PropName = self.attributes.PropName,
			Density = self.attributes.Density,
			RotationVariance = self.attributes.RotationVariance,
			ScaleVariance = self.attributes.ScaleVariance,
			Offset = self.attributes.Offset,
			IgnoreWater = self.attributes.IgnoreWater or false,
		})
	end)
end

return Component(script.Name, SP, { ancestorWhiteList = { workspace.Game } })
