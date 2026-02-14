local Randomizer = {}

--[[
    chance: 0.0 - 1.0
]]
function Randomizer.roll(chance: number): boolean
	return math.random() <= chance
end

--[[
    items: { [string]: number }  -- ключ = имя предмета, значение = шанс
    luckMultiplier: number?      -- множитель удачи (по умолчанию 1)
    Возвращает: string | nil     -- имя выбранного предмета
]]
function Randomizer.fetchRandom(items: { [string]: number }, luckMultiplier: number?): string?
	if not next(items) then
		return nil
	end

	local luck = math.max(luckMultiplier or 1, 0.0001)

	local totalChance = 0
	local weightedChances = {}

	for key, chance in pairs(items) do
		local adjusted = chance ^ (1 / luck)
		weightedChances[key] = adjusted
		totalChance += adjusted
	end

	local roll = math.random() * totalChance
	local cumulative = 0

	for key, adjusted in pairs(weightedChances) do
		cumulative += adjusted
		if roll <= cumulative then
			return key
		end
	end

	return next(weightedChances)
end

return table.freeze(Randomizer)
