-- local RunService = game:GetService("RunService")

-- local Enemy = require(script.Parent.Enemy)

-- local SwimEnemy = setmetatable({}, Enemy)
-- SwimEnemy.__index = SwimEnemy

-- local SWIM_SMOOTHNESS = 6 -- чем больше, тем резче

-- export type SwimEnemy = typeof(SwimEnemy) & Enemy.Enemy & {
-- 	waterSurfaceY: number,
-- 	swimSpeed: number,
-- 	swimDepth: number,
-- 	targetDepth: number,

-- 	rootAttachment: Attachment,
-- 	align: AlignOrientation,
-- }

-- function SwimEnemy.constructor(self: SwimEnemy, inst: Model)
-- 	Enemy.constructor(self, inst)

-- 	self.waterSurfaceY = self.config.WaterSurfaceY or 0
-- 	self.swimSpeed = self.config.SwimSpeed or 20
-- 	self.swimDepth = self.config.SwimDepth or -6
-- 	self.targetDepth = self.waterSurfaceY + self.swimDepth

-- 	self.rootAttachment = self.instance:FindFirstChildOfClass("Attachment") or Instance.new("Attachment")
-- 	self.rootAttachment.Parent = self.rootPart

-- 	self.align = Instance.new("AlignOrientation")
-- 	self.align.Mode = Enum.OrientationAlignmentMode.OneAttachment
-- 	self.align.Attachment0 = self.rootAttachment
-- 	self.align.MaxTorque = math.huge
-- 	self.align.Responsiveness = 15
-- 	self.align.Parent = self.rootPart

-- 	self:connect(RunService.Heartbeat:Connect(function(dt)
-- 		self:updateSwim(dt)
-- 	end))

-- 	return self
-- end

-- --/ /-----------------------------------------------/ /--

-- function SwimEnemy.updateSwim(self: SwimEnemy, dt: number)
-- 	if not self.targetPosition or not self.alive then
-- 		self.rootPart.AssemblyLinearVelocity *= Vector3.new(0.9, 1, 0.9)
-- 		return
-- 	end

-- 	local currentPos = self.rootPart.Position
-- 	local desiredPos = Vector3.new(self.targetPosition.X, self.targetDepth, self.targetPosition.Z)

-- 	local dir = desiredPos - currentPos
-- 	if dir.Magnitude < 1 then
-- 		return
-- 	end

-- 	local desiredVel = dir.Unit * self.swimSpeed

-- 	local currentVel = self.rootPart.AssemblyLinearVelocity
-- 	local newVel = currentVel:Lerp(desiredVel, math.clamp(dt * SWIM_SMOOTHNESS, 0, 1))
-- 	self.rootPart.AssemblyLinearVelocity = newVel

-- 	local flatDir = Vector3.new(dir.X, 0, dir.Z)
-- 	if flatDir.Magnitude > 0.1 then
-- 		self.align.CFrame = self.align.CFrame:Lerp(CFrame.lookAt(Vector3.zero, flatDir), math.clamp(dt * 5, 0, 1))
-- 	end
-- end

-- --/ /-----------------------------------------------/ /--

-- function SwimEnemy.onMoveToTarget(self: SwimEnemy, pos: Vector3)
-- 	self.targetPosition = pos
-- 	self:changeState("Swim")
-- end

-- function SwimEnemy.onNoTarget(self: SwimEnemy)
-- 	self.targetPosition = nil
-- 	self:changeState("Idle")
-- end

-- function SwimEnemy.onChase(_: SwimEnemy)
-- 	-- можно усилить скорость, агрессивный поворот и т.п.
-- end

-- function SwimEnemy.onDied(self: SwimEnemy)
-- 	self.rootAttachment:Destroy()
-- 	self.align:Destroy()

-- 	Enemy.onDied(self)
-- end

-- return table.freeze(SwimEnemy) :: SwimEnemy

return false
