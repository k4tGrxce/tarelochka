local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

if RunService:IsServer() then
	return {} :: Raycaster
end

local R = {}
R.__index = R

export type Raycaster = typeof(R) & {
	_baseParams: RaycastParams,
	_scratchParams: RaycastParams,
}

export type ExtendedRaycastResult = {
	Origin: Vector3,
	Instance: BasePart?,
	Position: Vector3,
	Normal: Vector3,
	Direction: Vector3,
}

local EPS = 0.001
local MAX_DISTANCE = 10_000

local DEFAULT_RAYCAST_PARAMS = RaycastParams.new()
DEFAULT_RAYCAST_PARAMS.IgnoreWater = true
DEFAULT_RAYCAST_PARAMS.RespectCanCollide = true
DEFAULT_RAYCAST_PARAMS.BruteForceAllSlow = true
DEFAULT_RAYCAST_PARAMS.FilterType = Enum.RaycastFilterType.Exclude

--/ /-----------------------------------------------/ /--

local function getIgnoreList(): { Instance }
	local lp = Players.LocalPlayer
	if lp and lp.Character then
		return { lp.Character }
	end
	return {}
end

--/ /-----------------------------------------------/ /--

function R.new(baseParams: RaycastParams?): Raycaster
	local self = setmetatable({}, R)
	self:updateParams(baseParams)
	return self
end

--/ /-----------------------------------------------/ /--

function R.updateParams(self: Raycaster, params: RaycastParams?)
	self._baseParams = params or DEFAULT_RAYCAST_PARAMS
	self._scratchParams = RaycastParams.new()
	self._scratchParams.IgnoreWater = self._baseParams.IgnoreWater
	self._scratchParams.CollisionGroup = self._baseParams.CollisionGroup
	self._scratchParams.RespectCanCollide = self._baseParams.RespectCanCollide
	self._scratchParams.BruteForceAllSlow = self._baseParams.BruteForceAllSlow
	self._scratchParams.FilterType = Enum.RaycastFilterType.Exclude
end

--/ /-----------------------------------------------/ /--

function R.getMouseRay(_: Raycaster): Ray?
	local cam = workspace.CurrentCamera
	if not cam then
		return nil
	end

	local pos = UserInputService:GetMouseLocation()
	return cam:ViewportPointToRay(pos.X, pos.Y)
end

function R.performRaycast(self: Raycaster, distance: number?): ExtendedRaycastResult?
	local ray = self:getMouseRay()
	if not ray then
		return nil
	end

	local hit = self:_cast(ray, distance or MAX_DISTANCE)
	return self:_extend(ray, distance or MAX_DISTANCE, hit)
end

--/ /-----------------------------------------------/ /--

function R._cast(self: Raycaster, ray: Ray, distance: number): RaycastResult?
	local params = self._scratchParams
	params.FilterDescendantsInstances = getIgnoreList()

	local origin = ray.Origin
	local dirUnit = ray.Direction.Unit
	local remaining = distance
	local pos = origin

	while remaining > 0 do
		local result = workspace:Raycast(pos, dirUnit * remaining, params)
		if not result then
			return nil
		end

		local inst = result.Instance
		if not inst or not inst:IsA("BasePart") then
			return nil
		end

		-- пропускаем части без коллизии
		if not inst.CanCollide then
			table.insert(params.FilterDescendantsInstances, inst)

			local traveled = (result.Position - pos).Magnitude
			remaining -= traveled
			pos = result.Position + dirUnit * EPS
		else
			return result
		end
	end

	return nil
end

function R._extend(_: Raycaster, ray: Ray, distance: number, hit: RaycastResult?)
	local u = ray.Direction.Unit

	if hit then
		return {
			Origin = ray.Origin,
			Instance = hit.Instance,
			Position = hit.Position,
			Normal = hit.Normal,
			Direction = u,
		}
	else
		return {
			Origin = ray.Origin,
			Instance = nil,
			Position = ray.Origin + u * distance,
			Normal = u,
			Direction = u,
		}
	end
end

return table.freeze(R) :: Raycaster
