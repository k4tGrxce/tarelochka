local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SackConfigs = require(ReplicatedStorage.Shared.Configs.SackConfigs)

local SackManager = {}
SackManager._sacks = {} :: { [Player]: Sack }

type Sack = {
	Id: string,
	Stored: number,
	Capacity: number,
	Fireable: boolean,
}

export type SackManager = typeof(SackManager) & {}

function SackManager.equip(self: SackManager, player: Player, sackId: string): boolean
	local config = SackConfigs[sackId]
	if not config then
		return false
	end

	local sack: Sack = {
		Id = sackId,
		Stored = 0,
		Capacity = config.Capacity,
		Fireable = config.Fireable,
	}

	local prev: Sack? = self._sacks[player]
	if prev then
		sack.Stored = prev.Stored
	end

	self._sacks[player] = sack
	return true
end

function SackManager.get(self: SackManager, player: Player): Sack
	return self._sacks[player]
end

function SackManager.clear(self: SackManager, player: Player)
	local sack = self:get(player)
	if sack then
		sack.Stored = 0
	end
end

function SackManager.destroy(self: SackManager, player: Player)
	self._sacks[player] = nil
end

return table.freeze(SackManager) :: SackManager
