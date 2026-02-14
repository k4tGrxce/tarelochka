local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Shared.Packages.Signal)

return table.freeze({
	Attack = Signal.new() :: Signal.Signal<Model, Model>,
	Died = Signal.new() :: Signal.Signal<Model>,
})
