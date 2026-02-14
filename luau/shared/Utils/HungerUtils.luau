local HU = {}
HU.MAX_HUNGER = 100
HU.START_HUNGER = 80

local HUNGER_ATTR = "Hunger"

function HU.addHunger(player: Player, value: number)
	local character = player.Character
	if not character then
		return
	end

	local hunger = HU.getHunger(player)
	HU.setHunger(character, math.clamp(hunger + value, 0, HU.MAX_HUNGER))
end

function HU.setHunger(character: Model, value: number?)
	character:SetAttribute(HUNGER_ATTR, value or HU.START_HUNGER)
end

function HU.getHunger(player: Player): number
	local character = player.Character
	if not character then
		return 0
	end

	return character:GetAttribute(HUNGER_ATTR) or HU.START_HUNGER
end

return table.freeze(HU)
