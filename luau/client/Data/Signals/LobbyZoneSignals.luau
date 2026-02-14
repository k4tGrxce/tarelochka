local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Shared.Packages.Signal)

return table.freeze({
	EnteredLocal = Signal.new() :: Signal.Signal<>,
	ExitedLocal = Signal.new() :: Signal.Signal<>,
})
