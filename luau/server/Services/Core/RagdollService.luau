local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Creator = require(ReplicatedStorage.Shared.Modules.Creator)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)

local RS = {}

export type RS = typeof(RS) & {}

--/ /-----------------------------------------------/ /--

local function createSocket(torso: BasePart, part: BasePart, c0: CFrame, c1: CFrame)
	local socket = Instance.new("BallSocketConstraint")
	socket.Name = part.Name .. "_BallSocketConstraint"
	socket.Attachment0 = Creator.createAttachment(torso, { CFrame = c0 })
	socket.Attachment1 = Creator.createAttachment(part, { CFrame = c1 })
	socket.LimitsEnabled = true
	socket.Parent = torso
end

local function replaceMotorsOnSockets(model: Model)
	local torso = model:FindFirstChild("Torso") :: BasePart?
	if not torso or not torso:IsA("BasePart") then
		return
	end

	for _, child in ipairs(torso:GetChildren()) do
		if child:IsA("Motor6D") and child.Name ~= "Neck" then
			local motor = child :: Motor6D
			local part1 = motor.Part1

			if part1 then
				createSocket(torso, part1, motor.C0, motor.C1)
			end

			motor:Destroy()
		end
	end
end

--/ /-----------------------------------------------/ /--

function RS.init(self: RS)
	Observers.observeDescendants(workspace, function(instance)
		if instance:IsA("Model") and instance:FindFirstChildOfClass("Humanoid") then
			self:connectRagdoll(instance)
		end
	end)
end

--/ /-----------------------------------------------/ /--

function RS.connectRagdoll(self: RS, model: Model)
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end

	humanoid.BreakJointsOnDeath = false
	humanoid.RequiresNeck = false

	humanoid.Died:Once(function()
		self:handleDied(model, humanoid)
	end)
end

--/ /-----------------------------------------------/ /--

function RS.handleDied(_: RS, model: Model, humanoid: Humanoid)
	humanoid.PlatformStand = true
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff

	replaceMotorsOnSockets(model)
end

return Service(script.Name, RS) :: RS
