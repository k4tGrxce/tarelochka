local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Shared.Packages.Signal)

return table.freeze({
	Started = Signal.new() :: Signal.Signal<Player>,
	Stopped = Signal.new() :: Signal.Signal<Player>,
})
