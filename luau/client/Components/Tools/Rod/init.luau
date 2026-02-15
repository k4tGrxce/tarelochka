local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Auditor = require(ReplicatedStorage.Shared.Modules.Auditor)
local BaseToolComponent = require(StarterPlayer.StarterPlayerScripts.Client.Classes.BaseToolComponent)
local CameraService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Core.CameraService)
local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)
local Float = require(script.Float)
local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local RodService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Domains.Fishing.RodService)
local Rods = require(ReplicatedStorage.Shared.Data.Tools.Rods)
local State = require(script.State)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)

local player = Players.LocalPlayer
local mouse = player:GetMouse()

local log = Logger.new(script.Name)

local castParams = RaycastParams.new()
Observers.observeLocalCharacter(function()
	castParams.FilterDescendantsInstances = { player.Character }
	castParams.FilterType = Enum.RaycastFilterType.Exclude
end)

local R = setmetatable({}, BaseToolComponent)
R.__index = R

type RodConfig = Rods.RodConfig

export type R = typeof(R) & BaseToolComponent.BaseToolComponent<{}> & {
	config: RodConfig,
	float: Float.F,
	rope: RopeConstraint,

	state: string,
	touchConn: RBXScriptConnection?,
}

function R.new(inst: Instance): R
	local self = setmetatable({}, R) :: R
	BaseToolComponent.constructor(self, inst)

	self.config = Rods[inst.Name]
	if not self.config then
		log:warn(`R config of "{inst.Name}" not found!`)
		return self
	end

	self.float = Float.new(self.instance:WaitForChild("Float"))
	self.rope = self.root:FindFirstChildOfClass("RopeConstraint")
	self.rope.Length = self.config.CastDistance

	self.state = State.Idle
	return self
end

function R.onStart(self: R)
	self.float:onStart()

	self:connect(RodService.MinigameStarted:Connect(function()
		CameraService:enableBreathing()
		self.state = State.InMinigame
		self.animationer:play("Hooked")
	end))

	self:connect(RodService.MinigameCanceled:Connect(function()
		CameraService:disableBreathing()
		self.animationer:stop("Hooked")
		self:reel()
	end))
end

--/ /-----------------------------------------------/ /--

function R.cast(self: R)
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end

	local dir = self:getCastDirection()
	self.float:cast(dir, self.config.CastPower)

	self.animationer:play("Cast")
	self.state = State.Casting

	self:listenTouched()

	Auditor.play("FishingRodCast")
end

function R.listenTouched(self: R)
	if self.touchConn then
		return
	end

	self.touchConn = self.float.Touched:Connect(function(hitPart)
		print(hitPart)
		if hitPart:IsDescendantOf(self.instance) then
			return
		end

		RodService:sendFloatCFrame(self.float:getCFrame())

		if self.state == State.InMinigame and not hitPart:HasTag(Tags.Water) then
			self:reel()
		end

		if hitPart ~= "Terrain" and hitPart:IsA("BasePart") and self.state == State.Casting then
			RodService:hookAttempt(self.instance, hitPart, function(success, hookType)
				if not success or hookType == nil then
					return
				end

				if hookType == "Water" or hookType == "Catch" then
					self.float:freeze()
				end
			end)
		end
	end)
end

function R.getCastDirection(self: R): (Vector3?, Vector3?)
	local cam = workspace.CurrentCamera
	if not cam then
		return nil, nil
	end

	local unitRay = cam:ScreenPointToRay(mouse.X, mouse.Y)
	local rayOrigin = unitRay.Origin
	local rayDir = unitRay.Direction * 1000

	local result = workspace:Raycast(rayOrigin, rayDir, castParams)

	local targetPos
	if result then
		targetPos = result.Position
	else
		targetPos = rayOrigin + rayDir
	end

	local origin = self.float.root.Position
	local direction = (targetPos - origin).Unit
	return direction, targetPos
end

--/ /-----------------------------------------------/ /--

function R.reel(self: R)
	self:cancelTouch()
	self:cancelHook()

	self.state = State.Reeling
	self.animationer:play("Reelv2")

	self.float:reel(self.config.CastPower)
	self.float.Reeled:Wait()

	self.state = State.Idle

	Auditor.play("FishingRodPull")
end

function R.fastReel(self: R)
	self:cancelTouch()
	self:cancelHook()

	self.float:fastReel()
	self.state = State.Idle
end

function R.cancelTouch(self: R)
	if self.touchConn then
		self.touchConn:Disconnect()
		self.touchConn = nil
	end
end

function R.cancelHook(_: R)
	RodService:cancelHook()
end

--/ /-----------------------------------------------/ /--

function R.onActivated(self: R)
	if self.state == State.Idle then
		self:cast()
	elseif self.state == State.Casting then
		self:reel()
	end
end

function R.onUnequipped(self: R)
	self:fastReel()
end

return Component(script.Name, R, { ancestorBlackList = { ReplicatedStorage } })
