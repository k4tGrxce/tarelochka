local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local HungerUtils = require(ReplicatedStorage.Shared.Utils.HungerUtils)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)

local HS = {}

export type HS = typeof(HS) & {}

function HS.start(_: HS)
	Observers.observeLocalCharacter(function(character)
		local cleanup = Observers.observeAttribute(character, "Hunger", function(value)
			Signals.Hunger.Changed:Fire(value, HungerUtils.MAX_HUNGER)
		end)

		return function()
			cleanup()
		end
	end)
end

return Service(script.Name, HS) :: HS
