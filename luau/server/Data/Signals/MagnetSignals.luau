local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Shared.Packages.Signal)

return table.freeze({
	MagnetingStarted = Signal.new() :: Signal.Signal<Player, Model>,
	MagnetingStopped = Signal.new() :: Signal.Signal<Player, Model>,
	Magneted = Signal.new() :: Signal.Signal<Player, Model>,
})
