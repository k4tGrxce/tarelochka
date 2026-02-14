local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local PlacementConfigs = require(ReplicatedStorage.Shared.Configs.PlacementConfigs)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)
local buldings = workspace.Game.Runtime.Buildings

local U = {}

type PlacementConfig = PlacementConfigs.PlacementConfig

local MIN_Y = -50
local MAX_Y = 500
local MAX_RADIUS = 2048
local MAX_AIR_GAP = 0.5
local ALLOWED_TILT = 0.01
local MAX_DISTANCE_FROM_PLAYER = 80

local SURFACE_PARAMS = RaycastParams.new()
SURFACE_PARAMS.FilterType = Enum.RaycastFilterType.Exclude
SURFACE_PARAMS.FilterDescendantsInstances = { buldings }
SURFACE_PARAMS.IgnoreWater = false

local HAS_GROUND_PARAMS = RaycastParams.new()
HAS_GROUND_PARAMS.FilterType = Enum.RaycastFilterType.Exclude
HAS_GROUND_PARAMS.FilterDescendantsInstances = { buldings }
HAS_GROUND_PARAMS.IgnoreWater = true

--/ /-----------------------------------------------/ /--

local function isFinite(n: number): boolean
	return n == n and n ~= math.huge and n ~= -math.huge
end

local function validateCFrame(cframe: CFrame): (boolean, string?)
	local pos = cframe.Position
	if not (isFinite(pos.X) and isFinite(pos.Y) and isFinite(pos.Z)) then
		return false, "Invalid position"
	end

	if pos.Magnitude > MAX_RADIUS then
		return false, "Out of bounds"
	end
	if pos.Y < MIN_Y or pos.Y > MAX_Y then
		return false, "Invalid height"
	end

	local rx, _, rz = cframe:ToOrientation()
	if math.abs(rx) > ALLOWED_TILT or math.abs(rz) > ALLOWED_TILT then
		return false, "Invalid rotation"
	end

	return true
end

local function hasGroundSupport(cframe: CFrame): (boolean, string?)
	local origin = cframe.Position
	local direction = Vector3.new(0, -20, 0)

	local result = workspace:Raycast(origin, direction, HAS_GROUND_PARAMS)
	if not result then
		return false, "No ground"
	end

	local distance = (origin - result.Position).Magnitude
	if distance > MAX_AIR_GAP then
		local why: string
		if RunService:IsServer() then
			why = `Too high above ground on {distance}`
		else
			why = `Too high above ground`
		end
		return false, why
	end

	return true
end

local function closestToPlayer(player: Player, cframe: CFrame): (boolean, string?)
	local character = player.Character
	local hrp = character and character:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return false, "No character"
	end

	if (hrp.Position - cframe.Position).Magnitude > MAX_DISTANCE_FROM_PLAYER then
		return false, "Too far from player"
	end

	return true
end

--/ /-----------------------------------------------/ /--

local function getSurfaceType(cframe: CFrame): ("Land" | "Water")?
	local origin = cframe.Position + Vector3.new(0, 10, 0)
	local direction = Vector3.new(0, -25, 0)

	local result = workspace:Raycast(origin, direction, SURFACE_PARAMS)
	if not result then
		return nil
	end

	local isLake = (result.Instance and result.Instance:HasTag(Tags.Water))
	local isWater = result.Material == Enum.Material.Water
	if isLake or isWater then
		return "Water"
	end

	return "Land"
end

local function validateSurfaceByConfig(cframe: CFrame, config: PlacementConfig): (boolean, string?)
	local surfaceType = getSurfaceType(cframe)
	if not surfaceType then
		return false, "No surface"
	end

	if surfaceType == "Water" then
		if not config.AllowWater then
			return false, "Water is not allowed"
		end
	else -- "Land"
		if not config.AllowLand then
			return false, "Land is not allowed"
		end
	end

	-- защита от конфигов вида false/false
	if not config.AllowLand and not config.AllowWater then
		return false, "Invalid placement config"
	end

	return true
end

--/ /-----------------------------------------------/ /--

function U.validatePlacement(player: Player, cframe: CFrame, config: PlacementConfig): (boolean, string?)
	local ok: boolean, why: string?

	ok, why = validateCFrame(cframe)
	if not ok then
		return false, why
	end

	ok, why = validateSurfaceByConfig(cframe, config)
	if not ok then
		return false, why
	end

	-- поддержка землей нужна только если ставим на землю (или разрешены оба, но фактически под нами земля)
	local surfaceType = getSurfaceType(cframe)
	if surfaceType == "Land" then
		ok, why = hasGroundSupport(cframe)
		if not ok then
			return false, why
		end
	end

	ok, why = closestToPlayer(player, cframe)
	if not ok then
		return false, why
	end

	return true
end

return table.freeze(U)
