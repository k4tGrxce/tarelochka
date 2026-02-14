local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Shared.Packages.Signal)

return table.freeze({
	Eated = Signal.new() :: Signal.Signal<Player, {
		Name: string,
		Cooked: boolean,
		Food: number,
		Poison: number,
	}>,
})
