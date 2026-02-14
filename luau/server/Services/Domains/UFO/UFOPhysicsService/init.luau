local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ModifierPipeline = require(script.ModifierPipeline)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)
local UFOConfigs = require(ReplicatedStorage.Shared.Configs.UFOConfigs)
local UFOControlService = require(script.Parent.UFOControlService)
local UFOFuelAccessor = require(script.Parent.Accessors.UFOFuelAccessor)
local UFOStaminaAccessor = require(script.Parent.Accessors.UFOStaminaAccessor)
local UFOStateService = require(script.Parent.UFOStateService)
local UFOUtils = require(ReplicatedStorage.Shared.Utils.UFOUtils)

local UPS = {}
UPS._targets = {} :: { [Model]: Vector3 }
UPS._yaws = {} :: { [Model]: number } -- yaw per UFO

type InputState = UFOUtils.InputState

type UFOState = UFOUtils.UFOState

type UFOConfig = UFOConfigs.UFOConfig

type MovementData = ModifierPipeline.MovementData

type ActiveUFOData = UFOControlService.ActiveUFOData

export type UPS = typeof(UPS) & {}

local MAX_TILT_ANGLE = math.rad(10) -- наклон
local TILT_LERP = 8 -- плавность наклона

--/ /-----------------------------------------------/ /--

local function isMoving(input: InputState): boolean
	return input.Forward ~= 0 or input.Turn ~= 0 or input.Ascend or input.Descend
end

local function getForwardFromYaw(yaw: number)
	local look = CFrame.Angles(0, yaw, 0).LookVector
	return Vector3.new(look.X, 0, look.Z).Unit
end

local function clampHeight(config: UFOConfig, currentPos: Vector3, offset: Vector3): Vector3
	if not config.Height then
		return offset
	end

	local minY = config.Height.Min
	local maxY = config.Height.Max

	local targetY = currentPos.Y + offset.Y
	local clampedY = math.clamp(targetY, minY, maxY)
	return Vector3.new(offset.X, clampedY - currentPos.Y, offset.Z)
end

--/ /-----------------------------------------------/ /--

local function blockcastStep(model: Model, targetCF: CFrame, step: Vector3): (Vector3, boolean)
	if step.Magnitude <= 1e-6 then
		return targetCF.Position, false
	end

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { model }
	params.IgnoreWater = true

	local boxCF, boxSize = model:GetBoundingBox()
	-- Мы хотим кастить коробку в target-позиции, но с ориентацией “как у модели”
	-- Берём ориентацию bounding box, но позицию ставим targetCF.Position
	local castCF = CFrame.new(targetCF.Position) * (boxCF - boxCF.Position)

	local result = workspace:Blockcast(castCF, boxSize, step, params)
	if result then
		-- ставим точку цели прямо перед столкновением (чуть отступим от поверхности)
		local safe = castCF.Position + step.Unit * math.max(result.Distance - 0.2, 0)
		return safe, true
	end

	return castCF.Position + step, false
end

--/ /-----------------------------------------------/ /--

function UPS.start(self: UPS)
	Observers.observeTag(Tags.UFO, function(ufo)
		return function()
			self._targets[ufo] = nil
			self._yaws[ufo] = nil
		end
	end)

	RunService.Heartbeat:Connect(function(dt)
		local activeUFOs = UFOControlService:getActiveData()
		for _, data in pairs(activeUFOs) do
			local config = UFOConfigs[data.Model.Name]
			if not config then
				continue
			end

			local state = UFOStateService:getState(data.Id)
			if not UFOFuelAccessor.has(state) then
				continue
			end

			self:_updateUFO(data, config, dt)
			self:_updateVFX(data, config)
			self:_drain(state, data, config, dt)
		end
	end)
end

--/ /-----------------------------------------------/ /--

function UPS._updateUFO(self: UPS, data: ActiveUFOData, config: UFOConfig, dt: number)
	local root = data.Model.PrimaryPart
	if not root then
		return
	end

	local alignPos = root:FindFirstChildOfClass("AlignPosition")
	local alignOri = root:FindFirstChildOfClass("AlignOrientation")
	if not alignPos or not alignOri then
		return
	end

	local yaw = self:_updateYaw(data, config, dt)
	local forward = getForwardFromYaw(yaw)
	local moveDir = forward * data.Input.Forward

	self:_applyMovement(data, config, alignPos, moveDir, dt)
	self:_applyTilt(alignOri, data.Input, yaw, dt)
end

function UPS._updateYaw(self: UPS, data: ActiveUFOData, config: UFOConfig, dt: number)
	local ufo = data.Model
	local input = data.Input

	local yaw = self._yaws[ufo]
	if yaw == nil and ufo.PrimaryPart then
		local _, y, _ = ufo.PrimaryPart.CFrame:ToOrientation()
		yaw = y
	end

	yaw += (input.Turn or 0) * math.rad(config.TurnSpeed) * dt
	self._yaws[ufo] = yaw

	return yaw
end

function UPS._applyMovement(self: UPS, data: ActiveUFOData, config: UFOConfig, alignPos: AlignPosition, moveDir: Vector3, dt: number)
	local state = UFOStateService:getState(data.Id)
	if not state then
		return
	end

	local movementData: MovementData = {
		dt = dt,
		Input = data.Input,
		MoveDirection = moveDir,
		Offset = Vector3.zero,
		VerticalOffset = 0,
		SpeedMultiplier = 1,
	}
	movementData = ModifierPipeline:applyMovementModifiers(state, movementData, config)

	local targetPos = self._targets[data.Model]
	if not targetPos then
		targetPos = alignPos.Position
	end

	local step = clampHeight(config, targetPos, movementData.Offset)
	local nextPos = blockcastStep(data.Model, CFrame.new(targetPos), step)

	self._targets[data.Model] = nextPos
	alignPos.Position = nextPos
end

function UPS._applyTilt(_: UPS, alignOri: AlignOrientation, input: InputState, yaw: number, dt: number)
	local pitch: number
	local roll: number

	local hasMovementInput = (input.Forward ~= 0) or (input.Turn ~= 0)
	if hasMovementInput then
		pitch = -input.Forward * MAX_TILT_ANGLE
		roll = -input.Turn * MAX_TILT_ANGLE
	else
		pitch = 0
		roll = 0
	end

	local targetCF = CFrame.fromOrientation(pitch, yaw, roll)
	alignOri.CFrame = alignOri.CFrame:Lerp(targetCF, math.clamp(TILT_LERP * dt, 0, 1))
end

--/ /-----------------------------------------------/ /--

function UPS._updateVFX(_: UPS, data: ActiveUFOData, config: UFOConfig)
	local state = UFOStateService:getState(data.Id)
	if not state then
		return
	end

	ModifierPipeline:applyAnimationModifiers(state, {
		Model = data.Model,
		Input = data.Input,
	}, config)
end

--/ /-----------------------------------------------/ /--

function UPS._drain(_: UPS, state: UFOState, data: ActiveUFOData, config: UFOConfig, dt: number)
	if isMoving(data.Input) then
		UFOFuelAccessor.consume(state, config, dt)
	end
	if data.Input.Boost then
		UFOStaminaAccessor.consume(state, config, dt)
	else
		UFOStaminaAccessor.regen(state, config, dt)
	end
end

return Service(script.Name, UPS) :: UPS
