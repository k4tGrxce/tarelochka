local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Shared.Packages.Signal)

return table.freeze({
	PlayerEntered = Signal.new(),
	PlayerExited = Signal.new(),
	RemainingTimeChanged = Signal.new() :: Signal.Signal<number>,
	SalebleItemsUpdated = Signal.new() :: Signal.Signal<{ string }>,
})
