local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Table = require(ReplicatedStorage.Shared.Modules.Table)
local ToolUtils = require(ReplicatedStorage.Shared.Utils.ToolUtils)

local ReserveManager = {}
ReserveManager._reservedTools = {} :: { [Player]: { Tool } }

export type ReserveManager = typeof(ReserveManager)

function ReserveManager.reserveAll(self: ReserveManager, player: Player): { Tool }
	local tools = ToolUtils.extractAllTools(player)

	if not self._reservedTools[player] then
		self._reservedTools[player] = {}
	end
	Table.insert(self._reservedTools[player], tools)

	return tools
end

function ReserveManager.popAll(self: ReserveManager, player: Player): { Tool }
	local tools = self._reservedTools[player]
	self._reservedTools[player] = {}

	if tools then
		return tools
	end

	return {}
end

function ReserveManager.clear(self: ReserveManager, player: Player)
	self._reservedTools[player] = nil
end

return table.freeze(ReserveManager)
