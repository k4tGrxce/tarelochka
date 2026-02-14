local ReplicatedStorage = game:GetService("ReplicatedStorage")

local u =
	require(ReplicatedStorage.Shared.Packages.Formatting.FormattingUtils)

--[[
	*
	 * Parses a number formatted by `abbreviate()` back into a number type
	 * @example parseAbbreviatedNumber("1B") // 1000000000
	 
]]
return function(suffixed: string, suffixes: string): string
	local sfxs = suffixes or u.defaultSuffixes

	local regex = u.createCaseInsensitiveRegex(sfxs)
	local match = {
		string.match(
			u.trim((string.gsub(suffixed, ",", ""))),
			`^([0-9,.]+)([({regex})]?)$`
		),
	}
	if match[1] == nil or match[2] == nil then
		error(`[{script.Name}]: Invalid suffixed number format`)
	end

	local numberPart = tonumber(match[1])
	local suffix = tostring(match[2])
	if suffix ~= nil and suffix ~= "" and suffix ~= "nil" then
		local index = (
			table.find(sfxs, u.capitalize(string.lower(suffix))) or 0
		) - 1
		local multiplier = 10 ^ ((index + 1) * 3)
		numberPart *= multiplier
	end

	return numberPart
end
