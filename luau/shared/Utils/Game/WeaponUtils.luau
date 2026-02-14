local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tags = require(ReplicatedStorage.Shared.Data.Tags)

local U = {}

function U.collectSockets(weapon: Model): { Attachment }
	local sockets: { Attachment } = {}
	for _, inst in ipairs(weapon:GetDescendants()) do
		if inst:IsA("Attachment") and inst:HasTag(Tags.MuzzleSocket) then
			table.insert(sockets, inst)
		end
	end
	return sockets
end

return table.freeze(U)
