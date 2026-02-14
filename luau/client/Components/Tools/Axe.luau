local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local BaseToolComponent = require(StarterPlayer.StarterPlayerScripts.Client.Classes.BaseToolComponent)
local ChopService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Gameplay.ChopService)
local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)

local A = setmetatable({}, BaseToolComponent)
A.__index = A

export type A = typeof(A) & BaseToolComponent.BaseToolComponent<{}> & {}

function A.new(inst: Instance): A
	local self = setmetatable({}, A) :: A
	BaseToolComponent.constructor(self, inst)
	return self
end

function A.onActivated(self: A)
	local success = ChopService:hit(self.instance)
	if success then
		self.animationer:play("Hit")
	end
end

return Component(script.Name, A, { ancestorBlackList = { ReplicatedStorage } })
