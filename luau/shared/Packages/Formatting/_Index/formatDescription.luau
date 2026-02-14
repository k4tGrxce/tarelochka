local function formatDescription(template: string, data: { [string]: string | number }): string
	return (
		template:gsub("{(.-)}", function(key)
			local value = data[key]
			return value ~= nil and tostring(value) or "{" .. key .. "}"
		end)
	)
end

return formatDescription
