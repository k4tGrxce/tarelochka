local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local ActiveUFOContext = require(StarterPlayer.StarterPlayerScripts.Client.Contexts.ActiveUFOContext)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)

local UIS = {}

export type UIS = typeof(UIS) & {}

function UIS.interact(_: UIS, ufoId: string)
	ActiveUFOContext:set(ufoId)
end

return Service(script.Name, UIS) :: UIS
