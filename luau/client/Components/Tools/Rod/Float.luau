local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local Scope = require(ReplicatedStorage.Shared.Packages.Scope)
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)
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

local COLLISION_GROUP = "RodFloat"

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

	self._scope:add(self.root.Touched:Connect(function(hitPart)
		self.Touched:Fire(hitPart)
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
