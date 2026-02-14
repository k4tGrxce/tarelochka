local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Shared.Packages.Signal)

return table.freeze({
	Reset = Signal.new() :: Signal.Signal<Player, string>,
	Progress = Signal.new() :: Signal.Signal<Player, string, number>,
	ProgressMany = Signal.new() :: Signal.Signal<{ Player }, string, number>,
	Progressed = Signal.new() :: Signal.Signal<Player, string, number>,
	Completed = Signal.new() :: Signal.Signal<Player, string>,
	Claimed = Signal.new() :: Signal.Signal<Player, string>,
})
