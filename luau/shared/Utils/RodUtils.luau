local RU = {}
RU.ROD_LEVEL_ATTR = "_Level"
RU.ROD_XP_ATTR = "_XP"

--/ /-----------------------------------------------/ /--

function RU.getXP(rod: Tool): number
	return rod and (rod:GetAttribute(RU.ROD_XP_ATTR) :: number) or 0
end

function RU.setXP(rod: Tool, xp: number)
	rod:SetAttribute(RU.ROD_XP_ATTR, math.max(xp, 0))
end

function RU.addXP(rod: Tool, xp: number)
	local current = RU.getXP(rod)
	RU.setXP(rod, current + xp)
end

--/ /-----------------------------------------------/ /--

function RU.getLevel(rod: Tool): number
	return rod and (rod:GetAttribute(RU.ROD_LEVEL_ATTR) :: number) or 1
end

function RU.setLevel(rod: Tool, level: number)
	rod:SetAttribute(RU.ROD_LEVEL_ATTR, math.max(level, 1))
end

--/ /-----------------------------------------------/ /--

function RU.getRequiredXP(currentLevel: number, baseXP: number, scale: number): number
	-- level = текущий уровень игрока
	-- возвращает XP для следующего уровня
	local xp = baseXP * (scale ^ (currentLevel - 1))
	return math.floor(xp)
end

--/ /-----------------------------------------------/ /--

function RU.getFloatCFrame(rod: Tool): CFrame?
	local float = rod:FindFirstChild("Float", true) :: Model?
	return float and float:GetPivot()
end

return table.freeze(RU)
