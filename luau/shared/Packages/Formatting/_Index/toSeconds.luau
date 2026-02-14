local ReplicatedStorage = game:GetService("ReplicatedStorage")

local u =
	require(ReplicatedStorage.Shared.Packages.Formatting.FormattingUtils)

--[[
	*
	 * Takes a remaining time string and converts it to the amount of time it represents in seconds.
	 * @example toSeconds("10m 20s") // 620
	 
]]
return function(time: string): number
	local timeNumber = tonumber(time)
	if timeNumber ~= nil then
		return timeNumber
	end

	local seconds = 0
	for value, unit in
		string.gmatch((string.gsub(time, " ", "")), "(%d+)(%a)")
	do
		local timeUnit = unit
		local figure = value
		seconds += figure * u.timePatterns[timeUnit]
	end

	return seconds
end
