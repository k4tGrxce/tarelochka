local CU = {}
CU.LevelFuelMap = table.freeze({
	[1] = 50,
	[2] = 200,
	[3] = 400,
	[4] = 500,
	[5] = 700,
})
CU.LevelRadiusMap = table.freeze({
	[1] = 20,
	[2] = 30,
	[3] = 50,
	[4] = 60,
	[5] = 70,
})

function CU.isMaxLevel(level: number): boolean
	return level >= #CU.LevelFuelMap
end

function CU.getRequiredFuel(level: number): number
	return CU.LevelFuelMap[level] or CU.LevelFuelMap[-1] or 0
end

function CU.getRadius(level: number): number
	return CU.LevelRadiusMap[level] or CU.LevelRadiusMap[-1] or 100
end

return table.freeze(CU)
