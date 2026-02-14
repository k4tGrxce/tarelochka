local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local ActorPool = require(ReplicatedStorage.Shared.Packages.ActorPool)
local FolderUtils = require(ReplicatedStorage.Shared.Utils.FolderUtils)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local SpawnUtils = require(ReplicatedStorage.Shared.Utils.SpawnUtils)
local Templater = require(ReplicatedStorage.Shared.Packages.Templater)

local templater = Templater.new(ServerStorage.Assets.Environment.Props, true)

local environment = workspace.Game.Runtime.Environment

local PSS = {}

export type PropSpawnConfig = {
	PropName: string,
	Density: number,
	RotationVariance: number,
	ScaleVariance: Vector2,
	Offset: Vector3,
	IgnoreWater: boolean,
}

export type PropSpawnPlan = {
	PropName: string,
	IgnoreWater: boolean,
	Scale: number,
	CFrame: CFrame,
}

export type PSS = typeof(PSS) & {
	_workers: ActorPool.ActorPool,
}

local BLOCKER_TAG = "PropBlocker"

function PSS.init(self: PSS)
	self._workers = ActorPool.new(16, script.Parent:FindFirstChild("PropSpawnPlanner"))
end

--/ /-----------------------------------------------/ /--

function PSS.spawnProps(self: PSS, part: BasePart, config: PropSpawnConfig)
	self._workers:sendMessage("BuildPlan", part, config)
end

--/ /-----------------------------------------------/ /--

function PSS.applyPlan(_: PSS, plan: PropSpawnPlan)
	local canSpawn = SpawnUtils.canPlacePropAt(plan.CFrame, {
		BlockerTag = BLOCKER_TAG,
		IgnoreWater = plan.IgnoreWater,
	})
	if not canSpawn then
		return
	end

	local prop: Model? = templater:clone(plan.PropName)
	if not prop then
		return
	end

	prop:ScaleTo(plan.Scale)
	prop:PivotTo(plan.CFrame)
	prop.Parent = FolderUtils.getOrCreateSection(environment, plan.PropName)
end

function PSS.onPlansBuilded(self: PSS, plans: { PropSpawnPlan })
	for _, plan in ipairs(plans) do
		self:applyPlan(plan)
	end
end

return Service(script.Name, PSS) :: PSS
