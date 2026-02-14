local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local BaseComponent = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseComponent)
local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)
local ComponentUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ComponentUtils)
local Effecter = require(ReplicatedStorage.Shared.Modules.Effecter)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)
local WeaponUtils = require(ReplicatedStorage.Shared.Utils.Game.WeaponUtils)

local T = setmetatable({}, BaseComponent)
T.__index = T

type Component<A, T> = ComponentUtils.Component<A, T>

export type T = typeof(T) & Component<{
	TargetId: string?,
}, Model> & {
	_alive: boolean,
	_target: Model?,
	_nextTargetScan: number,
	_nextShotAt: number,
	sockets: { Attachment },
}

local DEFAULT_DAMAGE = 15
local DEFAULT_RANGE = 120
local DEFAULT_FIRE_RATE = 6 -- shots per second
local DEFAULT_TARGET_UPDATE_RATE = 10 -- scans per second

--/ /-----------------------------------------------/ /--

local function now(): number
	return os.clock()
end

local function getRoot(model: Model): BasePart?
	return model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
end

local function getModelId(model: Instance): string?
	if not model:IsA("Model") then
		return nil
	end
	local id = model:GetAttribute("Id")
	if id == nil then
		return nil
	end
	return tostring(id)
end

local function isAliveEnemy(enemy: Model): boolean
	local hum = enemy:FindFirstChildWhichIsA("Humanoid", true)
	if hum then
		return hum.Health > 0
	end
	return getRoot(enemy) ~= nil
end

local function distSq(a: Vector3, b: Vector3): number
	local d = a - b
	return d.X * d.X + d.Y * d.Y + d.Z * d.Z
end

local function isIgnoreInstance(inst: Instance, ignore: { Instance }): boolean
	local ok = false
	for _, ig in ignore do
		if inst == ig or inst:IsDescendantOf(ig) then
			ok = true
			break
		end
	end
	return ok
end

local function findBestEnemy(origin: Vector3, range: number, ignore: { Instance }): Model?
	local rangeSq = range * range

	local best: Model? = nil
	local bestDist = math.huge

	for _, inst in CollectionService:GetTagged(Tags.Enemy) do
		if not inst:IsA("Model") or not isAliveEnemy(inst) then
			continue
		end

		local root = getRoot(inst)
		if not root then
			continue
		end

		local dist = distSq(origin, root.Position)
		if dist <= rangeSq and dist < bestDist then
			-- исключаем саму турель/мусор, если вдруг затегано
			if not isIgnoreInstance(inst, ignore) then
				best = inst
				bestDist = dist
			end
		end
	end

	return best
end

--/ /-----------------------------------------------/ /--

function T.new(inst: Instance): T
	local self = setmetatable({}, T) :: T
	BaseComponent.constructor(self, inst)
	self._alive = true
	self._target = nil
	self._nextTargetScan = 0
	self._nextShotAt = 0

	self._range = DEFAULT_RANGE
	self._fireRate = DEFAULT_FIRE_RATE
	self._targetUpdateRate = DEFAULT_TARGET_UPDATE_RATE
	self.sockets = WeaponUtils.collectSockets(self.instance)
	return self
end

function T.onStart(self: T)
	self:connect(RunService.Heartbeat:Connect(function()
		if not self._alive then
			return
		end

		local tNow = now()
		self:_updateTarget(tNow)

		if self._target and self:_canShoot(tNow) then
			self:_shoot(tNow)
		end
	end))
end

--/ /-----------------------------------------------/ /--

function T.destroy(self: T)
	self._alive = false
	self.attributes.TargetId = nil

	BaseComponent.destroy(self)
end

--/ /-----------------------------------------------/ /--

function T._canShoot(self: T, tNow: number): boolean
	return tNow >= self._nextShotAt
end

function T._shoot(self: T, tNow: number)
	local target = self._target
	if not target then
		return
	end

	local tRoot = getRoot(target)
	if not tRoot then
		return
	end

	local hum = target:FindFirstChildOfClass("Humanoid")
	if hum then
		hum:TakeDamage(DEFAULT_DAMAGE)
	end

	for _, socket in ipairs(self.sockets) do
		Effecter.emitAllIn(socket)
	end

	self._nextShotAt = tNow + (1 / self._fireRate)
end

--/ /-----------------------------------------------/ /--

function T._updateTarget(self: T, tNow: number)
	if tNow < self._nextTargetScan then
		return
	end
	self._nextTargetScan = tNow + (1 / self._targetUpdateRate)

	local origin = self:_getTurretOrigin()
	if not origin then
		self:_setTarget(nil)
		return
	end

	-- если текущая цель валидна — можно оставить, иначе искать новую
	if self._target and self._target.Parent and isAliveEnemy(self._target) then
		local root = getRoot(self._target)
		if root and distSq(origin, root.Position) <= self._range * self._range then
			return
		end
	end

	local best = findBestEnemy(origin, self._range, { self.instance })
	self:_setTarget(best)
end

function T._getTurretOrigin(self: T): Vector3?
	local root = getRoot(self.instance)
	if not root then
		return nil
	end
	return root.Position
end

function T._setTarget(self: T, target: Model?)
	self._target = target
	self.attributes.TargetId = target and getModelId(target) or nil
end

return Component(script.Name, T, { ancestorWhiteList = { workspace.Game } })
