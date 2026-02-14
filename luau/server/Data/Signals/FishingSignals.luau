local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Shared.Packages.Signal)

return table.freeze({
	Completed = Signal.new() :: Signal.Signal<Player, Tool, {
		Name: string,
		Chance: number,
	}>,
})
