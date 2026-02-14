local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Shared.Packages.Signal)

return table.freeze({
	Changed = Signal.new() :: Signal.Signal<string, number, number>,
})
