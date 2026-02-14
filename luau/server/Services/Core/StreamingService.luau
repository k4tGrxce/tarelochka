local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)

local SS = {}

export type SS = typeof(SS) & {}

function SS.init(self: SS)
	Observers.observePlayer(function(player)
		self:addFocusByTag(player, Tags.UFO)
	end)
end

--/ /-----------------------------------------------/ /--

function SS.addFocusByTag(_: SS, player: Player, tag: string)
	for _, inst in ipairs(CollectionService:GetTagged(tag)) do
		if inst:IsA("Model") and inst.PrimaryPart then
			player:AddReplicationFocus(inst.PrimaryPart)
		end
	end
end

return Service(script.Name, SS) :: SS
