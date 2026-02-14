local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local BaseComponent = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseComponent)
local BaseZone = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseZone)
local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)
local ComponentUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ComponentUtils)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)

local LZ = setmetatable({}, BaseComponent)
LZ.__index = LZ

export type LZ = typeof(LZ) & ComponentUtils.Component<{}, Instance> & BaseZone.BaseZone & {}

function LZ.new(inst: Instance): LZ
	local self = setmetatable({}, LZ) :: LZ
	BaseComponent.constructor(self, inst)
	BaseZone.constructor(self, self.instance)
	return self
end

function LZ.onStart(self: LZ)
	self:connect(self.localPlayerEntered:Connect(function()
		Signals.LobbyZone.EnteredLocal:Fire()
	end))
	self:connect(self.localPlayerExited:Connect(function()
		Signals.LobbyZone.ExitedLocal:Fire()
	end))
end

return Component(script.Name, LZ, { ancestorWhiteList = { workspace.Game } })
