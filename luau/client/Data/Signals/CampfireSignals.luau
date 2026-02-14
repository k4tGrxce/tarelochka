local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Shared.Packages.Signal)

return table.freeze({
	LevelChanged = Signal.new() :: Signal.Signal<number>,
	FuelChanged = Signal.new() :: Signal.Signal<number, number>,
})
