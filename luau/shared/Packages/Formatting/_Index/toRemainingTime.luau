local ReplicatedStorage = game:GetService("ReplicatedStorage")

local u =
	require(ReplicatedStorage.Shared.Packages.Formatting.FormattingUtils)

--[[
	*
	 * Takes a time in seconds and converts it to a remaining time string
	 * @example toRemainingTime(310) // 5m 10s
	 
]]
return function(
	seconds: number,
	secondsFormat: string?,
	minutesFormat: string?,
	hoursFormat: string?,
	daysFormat: string?
): string
	local days = math.floor(seconds / u.day)
	seconds %= u.day
	local hours = math.floor(seconds / u.hour)
	seconds %= u.hour
	local minutes = math.floor(seconds / u.min)
	seconds %= u.min

	local remainingTime = ""
	if days > 0 then
		remainingTime ..= string.format(`{daysFormat or "%dd"} `, days)
	end
	if hours > 0 then
		remainingTime ..= string.format(`{hoursFormat or "%dh"} `, hours)
	end
	if minutes > 0 then
		remainingTime ..= string.format(`{minutesFormat or "%dm"} `, minutes)
	end
	if seconds > 0 then
		remainingTime ..= string.format(`{secondsFormat or "%ds"} `, seconds)
	end

	return u.trim(remainingTime)
end
