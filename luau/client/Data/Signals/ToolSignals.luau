local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Shared.Packages.Signal)

return table.freeze({
	Added = Signal.new() :: Signal.Signal<Tool>,
	Removed = Signal.new() :: Signal.Signal<Tool>,
	Equipped = Signal.new() :: Signal.Signal<Tool>,
	Unequipped = Signal.new() :: Signal.Signal<Tool>,
})
