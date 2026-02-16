local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerName = require(ReplicatedStorage.Shared.UI.Billboards.PlayerName)
local Utils = {}

--/ /-----------------------------------------------/ /--

local function collectPrimaryLike(instance: Instance): { [BasePart]: true }
	local primarySet: { [BasePart]: true } = {}

	if instance:IsA("Model") then
		local p = instance.PrimaryPart
		if p and p:IsA("BasePart") then
			primarySet[p] = true
		end
	end

	if instance:IsA("Tool") then
		local handle = instance:FindFirstChild("Handle")
		if handle and handle:IsA("BasePart") then
			primarySet[handle] = true
		end
	end

	return primarySet
end

local function isPrimaryLike(part: BasePart, primarySet: { [BasePart]: true }): boolean
	return primarySet[part] or part.Name == "HumanoidRootPart" or part.Name == "RootPart"
end

--/ /-----------------------------------------------/ /--

function Utils.waitPrimary(model: Model): BasePart
	while not model.PrimaryPart do
		model:GetPropertyChangedSignal("PrimaryPart"):Wait()
	end
	return model.PrimaryPart :: BasePart
end

function Utils.isHumanoidAlive(player: Player): boolean
	local char = player.Character
	if not char then
		return false
	end

	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum then
		return false
	end

	return hum.Health > 0
end

function Utils.extractBaseParts(instance: Instance, includePrimary: boolean?, includeRoot: boolean?): { BasePart }
	includePrimary = if includePrimary == nil then true else includePrimary
	includeRoot = if includeRoot == nil then false else includeRoot

	local primarySet = collectPrimaryLike(instance)

	local allParts: { BasePart } = {}
	for _, descendant in ipairs(instance:GetDescendants()) do
		if descendant:IsA("BasePart") then
			table.insert(allParts, descendant)
		end
	end

	local result: { BasePart } = {}
	if includePrimary then
		result = allParts
	else
		for _, part in ipairs(allParts) do
			if not isPrimaryLike(part, primarySet) then
				table.insert(result, part)
			end
		end
	end

	if includeRoot and instance:IsA("BasePart") then
		table.insert(result, instance)
	end

	return result
end

function Utils.setCollisionGroup(instance: Instance, groupName: string, includePrimary: boolean?, includeRoot: boolean?)
	local parts = Utils.extractBaseParts(instance, includePrimary, includeRoot)
	for _, part in ipairs(parts) do
		part.CollisionGroup = groupName
	end
end

function Utils.setCanCollide(instance: Instance, value: boolean, includePrimary: boolean?, includeRoot: boolean?)
	local parts = Utils.extractBaseParts(instance, includePrimary, includeRoot)
	for _, part in ipairs(parts) do
		part.CanCollide = value
	end
end

function Utils.setAnchored(instance: Instance, value: boolean, includePrimary: boolean?, includeRoot: boolean?)
	local parts = Utils.extractBaseParts(instance, includePrimary or true, includeRoot or true)
	for _, part in ipairs(parts) do
		part.Anchored = value
	end
end

function Utils.setNetworkOwner(instance: Instance, owner: Player?)
	if instance:IsA("Model") then
		local root = instance.PrimaryPart or instance:FindFirstChildOfClass("BasePart")
		if root then
			root:SetNetworkOwner(owner)
			return
		end
	elseif instance:IsA("BasePart") then
		instance:SetNetworkOwner(owner)
	end
end

function Utils.setFullNetworkOwner(instance: Instance, owner: Player?)
	for _, inst in ipairs(instance:GetDescendants()) do
		if inst:IsA("BasePart") then
			if inst.Anchored then
				warn(`[{script.Name}] Anchored part of "{instance.Name}": {inst:GetFullName()}`)
			else
				inst:SetNetworkOwner(owner)
			end
		end
	end
end

return table.freeze(Utils)
