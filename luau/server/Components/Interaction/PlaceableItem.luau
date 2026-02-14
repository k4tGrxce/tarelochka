local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local BaseComponent = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseComponent)
local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)
local ComponentUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ComponentUtils)
local Creator = require(ReplicatedStorage.Shared.Modules.Creator)
local PlacementService = require(ServerScriptService.Server.Services.Gameplay.PlacementService)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)

local P = setmetatable({}, BaseComponent)
P.__index = P

type Component<A, T> = ComponentUtils.Component<A, T>

export type P = typeof(P) & Component<{}, Model> & {
	prompt: ProximityPrompt,
}

function P.new(inst: Instance): P
	local self = setmetatable({}, P) :: P
	BaseComponent.constructor(self, inst)
	self.prompt = Creator.createPrompt(self.instance.PrimaryPart, {
		ActionText = "Use?",
		ObjectText = "Building",
		HoldDuration = 0,
		Style = Enum.ProximityPromptStyle.Custom,
	})
	return self
end

function P.onStart(self: P)
	self:connect(self.prompt.Triggered:Connect(function(player)
		local ok = PlacementService:startPlacement(player, self.instance.Name)
		if ok then
			self.instance:Destroy()
		end
	end))
end

return Component(Tags.Placeable, P, {
	ancestorWhiteList = { workspace.Game },
	ancestorBlackList = { workspace.Game.Runtime.Preview },
})
