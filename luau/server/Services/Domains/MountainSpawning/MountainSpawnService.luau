local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local ActorPool = require(ReplicatedStorage.Shared.Packages.ActorPool)
local FolderUtils = require(ReplicatedStorage.Shared.Utils.FolderUtils)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Templater = require(ReplicatedStorage.Shared.Packages.Templater)

local templater = Templater.new(ServerStorage.Assets.Environment.Mountains, true)

local environment = workspace.Game.Runtime.Environment

local MSS = {}

export type MountainSpawnConfig = {
	MountainName: string,
	Density: number,
	HeightVariance: Vector2,
	RotationVariance: number,
	ScaleVariance: Vector2,
	Offset: Vector3,
}

export type MountainSpawnPlan = {
	MountainName: string,
	Scale: number,
	CFrame: CFrame,
}

export type MSS = typeof(MSS) & {
	_workers: ActorPool.ActorPool,
}

function MSS.init(self: MSS)
	self._workers = ActorPool.new(16, script.Parent:FindFirstChild("MountainSpawnPlanner"))
end

--/ /-----------------------------------------------/ /--

function MSS.spawnMountains(self: MSS, part: BasePart, config: MountainSpawnConfig)
	self._workers:sendMessage("BuildPlan", part, config)
end

--/ /-----------------------------------------------/ /--

function MSS.applyPlan(_: MSS, plan: MountainSpawnPlan)
	local mountain: Model? = templater:clone(plan.MountainName)
	if not mountain then
		return
	end

	mountain:ScaleTo(plan.Scale)
	mountain:PivotTo(plan.CFrame)
	mountain.Parent = FolderUtils.getOrCreateSection(environment, plan.MountainName)
end

function MSS.onPlansBuilded(self: MSS, plans: { MountainSpawnPlan })
	for _, plan in ipairs(plans) do
		self:applyPlan(plan)
	end
end

return Service(script.Name, MSS) :: MSS
