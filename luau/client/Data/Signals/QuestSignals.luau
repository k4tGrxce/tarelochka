local ReplicatedStorage = game:GetService("ReplicatedStorage")

local QuestUtils = require(ReplicatedStorage.Shared.Utils.QuestUtils)
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)

return table.freeze({
	Added = Signal.new() :: Signal.Signal<string, QuestUtils.QuestData>,
	Removed = Signal.new() :: Signal.Signal<string, string>,
	Progressed = Signal.new() :: Signal.Signal<string, string, number>,
	Completed = Signal.new() :: Signal.Signal<string, string>,
})
