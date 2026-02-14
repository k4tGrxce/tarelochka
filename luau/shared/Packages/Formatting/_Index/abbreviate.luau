local ReplicatedStorage = game:GetService("ReplicatedStorage")

local u =
	require(ReplicatedStorage.Shared.Packages.Formatting.FormattingUtils)
local commaFormat = require(script.Parent.commaFormat)

--[[
	*
	 * Abbreviates numbers larger than or equal to `threshold`
	 * @example
	 * abbreviate(1000000) // 1M
	 * abbreviate(1000000000000000000) // 1Qt
	 
]]
return function(
	number: number,
	threshold: number?,
	suffixes: string?
): string
	local sfxs = suffixes or u.defaultSuffixes

	if number < (threshold or 1000) then
		return commaFormat(number)
	end

	local index = math.floor(math.log(number, 1000)) - 1
	local divisor = 10 ^ ((index + 1) * 3)
	local baseNumber =
		string.gsub(string.format("%.3f", number / divisor), "%.?0+$", "")

	return baseNumber .. (if index < 0 then "" else sfxs[index + 1])
end
