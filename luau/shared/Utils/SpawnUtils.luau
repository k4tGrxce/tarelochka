local SU = {}

local DOWNCAST_DISTANCE = 2048

export type CanPlaceParams = {
	BlockerTag: string,
	IgnoreWater: boolean?,
}

--/ /-----------------------------------------------/ /--

local function canHitGround(origin: Vector3, ignoreWater: boolean?): RaycastResult?
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { workspace.Terrain }
	params.IgnoreWater = ignoreWater or false
	params.RespectCanCollide = true
	return workspace:Raycast(origin, Vector3.new(0, -DOWNCAST_DISTANCE, 0), params)
end

local function hasBlockerAt(pos: Vector3, tag: string): boolean
	if tag == "" then
		return false
	end

	local parts = workspace:GetPartBoundsInRadius(pos, 2)
	for _, part in ipairs(parts) do
		if part:HasTag(tag) then
			return true
		end
	end

	return false
end

--/ /-----------------------------------------------/ /--

function SU.canPlacePropAt(origin: Vector3 | CFrame, params: CanPlaceParams): boolean
	local pos = typeof(origin) == "CFrame" and origin.Position or origin

	local groundHit = canHitGround(pos, params.IgnoreWater)
	if not groundHit then
		return true
	end
	if not params.IgnoreWater and groundHit.Material == Enum.Material.Water then
		return false
	end

	if hasBlockerAt(groundHit.Position, params.BlockerTag) then
		return false
	end

	return true
end

return table.freeze(SU)
