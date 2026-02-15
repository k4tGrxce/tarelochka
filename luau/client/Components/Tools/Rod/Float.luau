local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local Scope = require(ReplicatedStorage.Shared.Packages.Scope)
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)
local Utils = require(ReplicatedStorage.Shared.Modules.Utils)

local log = Logger.new(script.Name)

local F = {}
F.__index = F

export type F = typeof(F) & {
	_scope: Scope.Scope,
	instance: Model,
	root: BasePart,
	weld: WeldConstraint,
	alignRot: AlignOrientation,
	floatOrigin: Attachment,

	Touched: Signal.Signal<BasePart>,
	Reeled: Signal.Signal<>,
}

local RAY_LENGTH = 8 -- насколько далеко вниз ищем
local WATER_MAX_GAP = 1 -- макс зазор между низом блока и водой, чтобы считать "в воде"
local COOLDOWN = 0.10 -- чтобы не стрелять событием слишком часто (опционально)
local COLLISION_GROUP = "RodFloat"

local FLOAT_RAY_PARAMS = RaycastParams.new()
FLOAT_RAY_PARAMS.BruteForceAllSlow = true
FLOAT_RAY_PARAMS.RespectCanCollide = true
FLOAT_RAY_PARAMS.CollisionGroup = COLLISION_GROUP
FLOAT_RAY_PARAMS.FilterType = Enum.RaycastFilterType.Exclude
FLOAT_RAY_PARAMS.IgnoreWater = true

--/ /-----------------------------------------------/ /--

local function isTaggedWater(inst: Instance): boolean
	local current = inst
	for _ = 1, 4 do
		if current:HasTag(Tags.Water) then
			return true
		end

		current = current.Parent
		if not current then
			break
		end
	end
	return false
end

--/ /-----------------------------------------------/ /--

function F.new(inst: Instance): F
	local self = setmetatable({}, F)
	self._scope = Scope.new()

	self.instance = inst
	self.root = self.instance:WaitForChild("FloatRootPart")
	self.weld = self.root:FindFirstChildOfClass("WeldConstraint") or self.root:FindFirstChildOfClass("Weld")
	self.alignRot = self.root:FindFirstChildOfClass("AlignOrientation")
	self.floatOrigin = self.instance.Parent:FindFirstChild("FloatOrigin", true)
	if not self.floatOrigin then
		log:warn(`F origin not found!`)
	end

	self.Touched = Signal.new()
	self.Reeled = Signal.new()
	return self :: F
end

function F.onStart(self: F)
	Utils.setCanCollide(self.instance, true, true)
	Utils.setCollisionGroup(self.instance, COLLISION_GROUP, true)

	local isOverWater = false
	local lastFire = 0

	self._scope:add(RunService.Heartbeat:Connect(function()
		if not self.instance or not self.instance.Parent then
			return
		end
		if not self.instance:IsDescendantOf(workspace) then
			return
		end

		FLOAT_RAY_PARAMS.FilterDescendantsInstances = { self.instance, self.instance.Parent }

		local origin = self.root.Position
		local direction = Vector3.new(0, -RAY_LENGTH, 0)

		local result = workspace:Raycast(origin, direction, FLOAT_RAY_PARAMS)
		local overWaterNow = false

		if result and result.Instance and isTaggedWater(result.Instance) then
			local bottomY = self.root.Position.Y - (self.root.Size.Y * 0.5)
			local gap = bottomY - result.Position.Y

			if gap >= 0 and gap <= WATER_MAX_GAP then
				overWaterNow = true
			end
		end

		-- enter water
		if overWaterNow and not isOverWater then
			isOverWater = true

			local now = os.clock()
			if now - lastFire >= COOLDOWN then
				lastFire = now
				self.Touched:Fire(result.Instance)
			end
		elseif (not overWaterNow) and isOverWater then
			isOverWater = false
		end
	end))
end

function F.destroy(self: F)
	self._scope:cleanup()
end

--/ /-----------------------------------------------/ /--

function F.getCFrame(self: F): CFrame
	return self.instance:GetPivot()
end

--/ /-----------------------------------------------/ /--

function F.freeze(self: F)
	self.root.AssemblyAngularVelocity = Vector3.zero
	self.root.AssemblyLinearVelocity = Vector3.zero
	self.alignRot.Enabled = true
end

function F.unfreeze(self: F)
	self.alignRot.Enabled = false
end

--/ /-----------------------------------------------/ /--

function F.cast(self: F, direction: Vector3, power: number)
	self.weld.Enabled = false
	self.root.Anchored = false
	self.root.CanCollide = true
	self.root.AssemblyLinearVelocity = direction * power + Vector3.new(0, power * 0.4, 0)
end

--/ /-----------------------------------------------/ /--

function F.reel(self: F, power: number)
	self:_prepareToReel()

	local conn: RBXScriptConnection?
	local t = 0

	conn = RunService.Heartbeat:Connect(function(dt)
		local startPos = self.root.Position
		local endPos = self.floatOrigin.WorldPosition

		local distance = (endPos - startPos).Magnitude
		local duration = distance / power -- power = скорость (чем больше, тем быстрее)

		t += dt / duration
		if t >= 1 then
			self:_completeReel()

			if conn then
				conn:Disconnect()
				conn = nil
			end

			return
		end

		local newPos = startPos:Lerp(endPos, t)
		self.instance:PivotTo(CFrame.new(newPos))
	end)
end

function F.fastReel(self: F)
	self:_prepareToReel()
	self:_completeReel()
end

--/ /-----------------------------------------------/ /--

function F._prepareToReel(self: F)
	self:unfreeze()

	self.weld.Enabled = false
	self.root.Anchored = false
	self.root.CanCollide = false

	self.root.AssemblyLinearVelocity = Vector3.zero
	self.root.AssemblyAngularVelocity = Vector3.zero
end

function F._completeReel(self: F)
	self.instance:PivotTo(self.floatOrigin.WorldCFrame)
	self.weld.Enabled = true
	self.Reeled:Fire()
end

return table.freeze(F) :: F
