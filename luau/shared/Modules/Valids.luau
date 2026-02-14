local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Valids = {}

function Valids.hasAnyAnchoredPart(model: Model): boolean
	for _, inst in ipairs(model:GetDescendants()) do
		if inst:IsA("BasePart") and inst.Anchored then
			return true
		end
	end
	if model:IsA("BasePart") and model.Anchored then
		return true
	end
	return false
end

function Valids.hasAnyAnchoredWeld(model: Model): boolean
	for _, inst in ipairs(model:GetDescendants()) do
		if inst:IsA("WeldConstraint") then
			local p0 = inst.Part0
			local p1 = inst.Part1
			local p0Anchored = p0 and p0:IsA("BasePart") and p0.Anchored
			local p1Anchored = p1 and p1:IsA("BasePart") and p1.Anchored
			if p0Anchored or p1Anchored then
				return true
			end
		end
	end
	return false
end

function Valids.isAnchored(model: Model): boolean
	return Valids.hasAnyAnchoredPart(model) or Valids.hasAnyAnchoredWeld(model)
end

function Valids.isHumanoidAlive(player: Player?): boolean
	if not player and RunService:IsServer() then
		warn(`[{script.Name}] Missing player argument!`)
		return false
	end

	local p = player or Players.LocalPlayer
	local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		return hum.Health > 0
	end

	return false
end

return table.freeze(Valids)
