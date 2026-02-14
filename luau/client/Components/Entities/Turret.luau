local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")

local BaseComponent = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseComponent)
local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)
local ComponentUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ComponentUtils)
local EntityService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Gameplay.EntityService)

local T = setmetatable({}, BaseComponent)
T.__index = T

type Component<A, T> = ComponentUtils.Component<A, T>

export type T = typeof(T) & Component<{
	TargetId: string?,
}, Model> & {
	_currentTargetId: string?,
	_currentTarget: Model?,
	cannonMotor6D: Motor6D,
}

local TURN_SPEED = 12

--/ /-----------------------------------------------/ /--

local function getRoot(model: Model): BasePart?
	return model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
end

local function clamp01(x: number): number
	if x < 0 then
		return 0
	end
	if x > 1 then
		return 1
	end
	return x
end

local function expAlpha(speed: number, dt: number): number
	return 1 - math.exp(-speed * dt)
end

--/ /-----------------------------------------------/ /--

function T.new(inst: Instance): T
	local self = setmetatable({}, T) :: T
	BaseComponent.constructor(self, inst)
	self._currentTargetId = nil
	self._currentTarget = nil
	self.cannonMotor6D = self:get("CannonMotor6D")
	return self
end

function T.onStart(self: T)
	self:connect(RunService.RenderStepped:Connect(function(dt: number)
		local enemy = self:_resolveTarget()
		if not enemy then
			return
		end

		local enemyRoot = getRoot(enemy)
		if not enemyRoot then
			return
		end

		self:aimTowerAt(enemyRoot.Position, dt)
	end))
end

--/ /-----------------------------------------------/ /--

function T.aimTowerAt(self: T, targetPos: Vector3, dt: number)
	local motor = self.cannonMotor6D
	if not motor then
		return
	end

	local base = motor.Part0
	if not base then
		return
	end

	local worldDir = (targetPos - base.Position)
	if worldDir.Magnitude < 1e-3 then
		return
	end
	worldDir = worldDir.Unit

	local localDir = base.CFrame:VectorToObjectSpace(worldDir)

	local yaw = math.atan2(-localDir.X, -localDir.Z) + math.pi
	local pitch = math.atan2(localDir.Y, math.sqrt(localDir.X * localDir.X + localDir.Z * localDir.Z))
	pitch = math.clamp(pitch, math.rad(-30), math.rad(60))

	local desired = CFrame.Angles(0, yaw, pitch)
	local current = motor.Transform

	local alpha = expAlpha(TURN_SPEED, dt)
	local nextCFrame = current:Lerp(desired, clamp01(alpha))
	motor.Transform = nextCFrame
end

--/ /-----------------------------------------------/ /--

function T._resolveTarget(self: T): Model?
	local targetId = self.attributes.TargetId
	if targetId == nil then
		return nil
	end

	if self._currentTargetId == targetId and self._currentTarget and self._currentTarget.Parent ~= nil then
		return self._currentTarget
	end

	local enemy = EntityService:getEntity(targetId)
	if enemy and enemy.Parent then
		self._currentTarget = enemy
		return enemy
	end

	self._currentTarget = nil
	return nil
end

return Component(script.Name, T, { ancestorWhiteList = { workspace.Game } })
