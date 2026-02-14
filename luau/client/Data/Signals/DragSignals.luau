local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Shared.Packages.Signal)

return table.freeze({
	Started = Signal.new() :: Signal.Signal<Model>,
	Stopped = Signal.new() :: Signal.Signal<>,
})
