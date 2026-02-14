local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AchievementUtils = require(ReplicatedStorage.Shared.Utils.AchievementUtils)
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)

return table.freeze({
	Selected = Signal.new() :: Signal.Signal<string?>,

	Added = Signal.new() :: Signal.Signal<AchievementUtils.AchievementData>,
	Progressed = Signal.new() :: Signal.Signal<string, number>,
	Completed = Signal.new() :: Signal.Signal<string>,
	Claimed = Signal.new() :: Signal.Signal<string>,
})
