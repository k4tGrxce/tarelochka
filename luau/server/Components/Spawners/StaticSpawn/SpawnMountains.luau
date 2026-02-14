local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local BaseComponent = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseComponent)
local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)
local ComponentUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ComponentUtils)
local MountainSpawnService = require(ServerScriptService.Server.Services.Domains.MountainSpawning.MountainSpawnService)

local SM = setmetatable({}, BaseComponent)
SM.__index = SM

type Component<A, T> = ComponentUtils.Component<A, T>

export type SM = typeof(SM) & Component<{}, BasePart> & {}

function SM.new(inst: Instance): SM
	local self = setmetatable({}, SM) :: SM
	BaseComponent.constructor(self, inst)
	return self
end

function SM.onStart(self: SM)
	task.defer(function()
		MountainSpawnService:spawnMountains(self.instance, {
			MountainName = self.attributes.MountainName,
			Density = self.attributes.Density,
			HeightVariance = self.attributes.HeightVariance,
			RotationVariance = self.attributes.RotationVariance,
			ScaleVariance = self.attributes.ScaleVariance,
			Offset = self.attributes.Offset,
		})
	end)
end

return Component(script.Name, SM, { ancestorWhiteList = { workspace.Game } })
