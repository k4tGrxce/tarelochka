local ROMANS = {
	{ 1000, "M" },
	{ 900, "CM" },
	{ 500, "D" },
	{ 400, "CD" },
	{ 100, "C" },
	{ 90, "XC" },
	{ 50, "L" },
	{ 40, "XL" },
	{ 10, "X" },
	{ 9, "IX" },
	{ 5, "V" },
	{ 4, "IV" },
	{ 1, "I" },
}

return function(n: number): string
	n = math.floor(n)
	assert(n >= 1 and n <= 3999, "toRoman: number must be in 1..3999")

	local out = ""
	for _, pair in ipairs(ROMANS) do
		local val, sym = pair[1], pair[2]
		while n >= val do
			out ..= sym
			n -= val
		end
	end
	return out
end
