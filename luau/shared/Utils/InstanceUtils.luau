local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local IU = {}

function IU.getId(instance: Model): string
	local id = instance:GetAttribute("Id") :: string?
	if not id and RunService:IsServer() then
		id = HttpService:GenerateGUID(false)
		instance:SetAttribute("Id", id)
	end
	return id
end

return table.freeze(IU)
