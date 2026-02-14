local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Shared.Packages.Signal)

return table.freeze({
	Progress = Signal.new() :: Signal.Signal<Player, string, number>,
	ProgressMany = Signal.new() :: Signal.Signal<{ Player }, string, number>,
	Progressed = Signal.new() :: Signal.Signal<Player, string, string, number>,
	Completed = Signal.new() :: Signal.Signal<Player, string, string>,
})
