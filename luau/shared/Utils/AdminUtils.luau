local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Admins = require(ReplicatedStorage.Shared.Data.Admins)

local AU = {}

function AU.isAdmin(player: Player): boolean
	return Admins[player.UserId] ~= nil
end

return table.freeze(AU)
