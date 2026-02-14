local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local RodUtils = require(ReplicatedStorage.Shared.Utils.RodUtils)
local Rods = require(ReplicatedStorage.Shared.Data.Tools.Rods)
local Signals = require(ServerScriptService.Server.Data.Signals)

local log = Logger.new(script.Name)

local RU = {}

export type RU = typeof(RU) & {}

local BASE_XP = 50 -- базовое количество XP за улов
local POWER = 1.2 -- насколько сильно влияет редкость (1 – мягко, 1.5 – жёстко)
local MULTIPLIER = 0.7 -- общий множитель для всей экономики
local MIN_CHANCE = 0.0001 -- нижний предел, чтобы формула не взорвалась
local MAX_CHANCE = 1 -- верхний предел

--/ /-----------------------------------------------/ /--

local function calculateXP(chance: number): number
	-- защита от нуля и некорректных значений
	chance = math.clamp(chance, MIN_CHANCE, MAX_CHANCE)
	-- редкость: чем меньше шанс → тем выше значение (1 / chance)
	local rarityFactor = (1 / chance) ^ POWER
	-- итоговый XP
	return math.floor(BASE_XP * rarityFactor * MULTIPLIER)
end

--/ /-----------------------------------------------/ /--

function RU.start(self: RU)
	Signals.Fishing.Completed:Connect(function(player, rod, lootData)
		self:_onFishingComplete(player, rod, lootData)
	end)
end

--/ /-----------------------------------------------/ /--

function RU._onFishingComplete(self: RU, player: Player, rod: Tool, lootData)
	if not player or not rod or not lootData then
		return
	end

	local config = Rods[rod.Name]
	if not config then
		log:warn(`Missing rod config of "{rod.Name}"!`)
		return
	end

	local level = RodUtils.getLevel(rod)
	local currentXP = RodUtils.getXP(rod)
	local maxLevel = config.LevelCount or 1

	if level >= maxLevel then
		-- можно либо игнорировать XP, либо продолжать копить
		return
	end

	local requiredXP = RodUtils.getRequiredXP(level, config.BaseXP, config.Scale)
	local gainedXP = calculateXP(lootData.Chance)

	local newXP = currentXP + gainedXP
	if newXP >= requiredXP then
		RodUtils.setLevel(rod, level + 1)
		RodUtils.setXP(rod, newXP - requiredXP)
	else
		RodUtils.setXP(rod, newXP)
	end
end

return RU :: RU
