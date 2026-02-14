--[[
	*
	 * Places commas between every three decimal points in `n`
	 * @param n The number to format
	 * @param minimum If `n` is less than this number, return `n` as a string
	 * @param separator The separator to use (default: ",")
	 * @param decimal The decimal separator to use (default: ".")
	 * @example commaFormat(1000000) // 1,000,000
	 
]]
return function(
	number: number,
	precision: number?, -- количество знаков после запятой
	minimum: number?,
	separator: string?,
	decimal: string?
): string
	local sep = separator or ","
	local dec = decimal or "."
	local prec = precision or nil

	-- сначала обрезаем / округляем дробную часть
	local formattedNumber
	if prec ~= nil then
		formattedNumber = string.format("%." .. prec .. "f", number)
	else
		formattedNumber = tostring(number)
	end

	-- ограничение на минимум
	if minimum and number < minimum then
		return formattedNumber
	end

	-- разбиваем на целую и дробную часть
	local integerPart, decimalPart = string.match(formattedNumber, "([^%.]+)%.?(.*)")

	if not integerPart then
		return formattedNumber
	end

	-- переворачиваем строку и вставляем разделители
	local reversed = string.reverse(integerPart)
	local withCommas = string.gsub(reversed, "(%d%d%d)", "%1" .. sep)
	local formatted = string.reverse(withCommas)

	-- убираем лишний разделитель в начале (",1,000")
	if string.sub(formatted, 1, 1) == sep then
		formatted = string.sub(formatted, 2)
	end

	-- добавляем дробную часть, если есть и если precision разрешает
	if decimalPart ~= "" and prec ~= 0 then
		formatted ..= dec .. decimalPart
	end

	return formatted
end
