local ReplicatedStorage = game:GetService("ReplicatedStorage")

local u =
	require(ReplicatedStorage.Shared.Packages.Formatting.FormattingUtils)

--[[
	*
	 * Takes a time in seconds and converts it to a long remaining time string (HH:MM:SS)
	 * @example toLongRemainingTime(3690) // 01:01:30
	 
]]
return function(seconds: number): string
	local hours = math.floor(seconds / u.hour)
	local minutes = math.floor((seconds % u.hour) / u.min)
	local remainingSeconds = seconds % u.min
	return string.format("%02d:%02d:%02d", hours, minutes, remainingSeconds)
end
