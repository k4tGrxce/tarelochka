local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Shared.Packages.Signal)

return table.freeze({
	Entered = Signal.new() :: Signal.Signal<Model>,
	Exited = Signal.new() :: Signal.Signal<Model>,
})
