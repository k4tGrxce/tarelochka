local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local AIMode = require(script.AIMode)
local BaseComponent = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseComponent)
local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)
local ComponentUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ComponentUtils)
local EnemyBrain = require(script.Brains.EnemyBrain)
local EntityConfigs = require(ReplicatedStorage.Shared.Configs.EntityConfigs)
local EntityService = require(ServerScriptService.Server.Services.Gameplay.EntityService)
local EntityUtils = require(ReplicatedStorage.Shared.Utils.EntityUtils)
local LocomotionPath = require(script.Systems.LocomotionPath)
local PassiveBrain = require(script.Brains.PassiveBrain)
local PatrolRoute = require(script.Systems.PatrolRoute)
local Signals = require(ServerScriptService.Server.Data.Signals)
local Tagger = require(ReplicatedStorage.Shared.Modules.Tagger)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)
local Targeting = require(script.Systems.Targeting)
local Utils = require(ReplicatedStorage.Shared.Modules.Utils)

local E = setmetatable({}, BaseComponent)
E.__index = E

type Component<A, T> = ComponentUtils.Component<A, T>

type EntityConfig = EntityConfigs.EntityConfig

type Brain = {
	tick: (self: Brain, entity: E, dt: number) -> (),
}

export type E = typeof(E) & Component<{
	Mode: string,
}, Model> & {
	alive: boolean,
	dead: boolean,
	ai: {
		Mode: string,
	},
	brain: Brain,

	rootPart: BasePart,
	config: EntityConfig,
	targeting: Targeting.Targeting,
	locomotion: LocomotionPath.LocomotionPath,
	patrol: PatrolRoute.PatrolRoute?,
}

local BRAINS = {
	Passive = PassiveBrain,
	Enemy = EnemyBrain,
}

--/ /-----------------------------------------------/ /--

local function findHumanoid(inst: Instance): Humanoid
	return inst:FindFirstChildOfClass("Humanoid") or inst:FindFirstChild("Humanoid", true) :: Humanoid
end

local function findRootPart(model: Model): BasePart
	return model.PrimaryPart or model:FindFirstChild("HumanoidRootPart", true) :: BasePart
end

local function getBrain(model: Model): Brain
	for tag, brain in pairs(BRAINS) do
		if model:HasTag(tag) then
			return brain.new()
		end
	end
	return PassiveBrain.new()
end

local function getPatrolPoints(rootPart: BasePart): { Vector3 }
	local start = rootPart.Position
	local getRandom = EntityUtils.getRandomPatrolPoint

	return {
		start,
		getRandom(start),
		getRandom(start),
		getRandom(start),
		getRandom(start),
	}
end

--/ /-----------------------------------------------/ /--

function E.new(inst: Instance): E
	local self = setmetatable({}, E) :: E
	BaseComponent.constructor(self, inst)
	EntityService:addEntity(self)

	self.alive = true
	self.dead = false
	self.ai = {
		Mode = AIMode.Idle,
	}
	self.brain = getBrain(self.instance)

	self.humanoid = findHumanoid(self.instance)
	self.rootPart = findRootPart(self.instance)
	self.config = EntityConfigs[self.instance.Name]
	self.targeting = Targeting.new(function()
		return self.rootPart.Position
	end)
	self.locomotion = LocomotionPath.new(self.humanoid, function()
		return self.rootPart.Position
	end)

	local patrolCfg = self.config.Patrol
	if patrolCfg and patrolCfg.Mode == "ToPoint" then
		self.patrol = PatrolRoute.new({
			Mode = "Center",
			Center = patrolCfg.Center,
			Radius = patrolCfg.Radius,
			GoalInterval = patrolCfg.GoalInterval,
			ArriveDistance = patrolCfg.ArriveDistance,
		})
	elseif patrolCfg and patrolCfg.Mode == "Route" then
		self.patrol = PatrolRoute.new({
			Mode = "Route",
			Points = getPatrolPoints(self.rootPart),
			ArriveDistance = patrolCfg.ArriveDistance,
		})
	else
		self.patrol = nil
	end

	return self
end

function E.onStart(self: E)
	self:connect(self.humanoid.Died:Once(function()
		self.alive = false
		self.dead = true
		EntityService:removeEntity(self)

		if self.attributes.DeleteOnDied then
			Debris:AddItem(self.instance, 2)
		else
			Tagger.addTags(self.instance, Tags.Draggable, Tags.Flammable)
		end

		Signals.Entity.Died:Fire(self.instance)
	end))

	Utils.setCollisionGroup(self.instance, "Entity", true)
	Utils.setCanCollide(self.instance, true, true)
end

--/ /-----------------------------------------------/ /--

function E.isAlive(self: E): boolean
	return self.alive and not self.dead
end

function E.setMode(self: E, newMode: string)
	if self.ai.Mode == newMode then
		return
	end
	self.ai.Mode = newMode
	self.attributes.Mode = newMode
end

function E.applyIdle(self: E, _: number)
	self.humanoid:Move(Vector3.zero, false)
end

function E.applyPatrol(self: E, dt: number)
	-- патруль лучше тоже через goal
	self.humanoid.WalkSpeed = self.config.Movement.PatrolSpeed

	if self.patrol then
		local goal = self.patrol:getGoal(self.rootPart.Position, dt)
		self.locomotion:update(dt, goal)
	end
end

function E.applyChase(self: E, dt: number, goal: Vector3)
	self.humanoid.WalkSpeed = self.config.Movement.RunSpeed
	self.locomotion:update(dt, goal)
end

function E.applyAttack(self: E, _: number, char: Model)
	Signals.Entity.Attack:Fire(self.instance, char)
end

function E.tickAI(self: E, dt: number)
	if self.alive then
		self.brain:tick(self, dt)
	end
end

return Component(script.Name, E, { ancestorWhiteList = { workspace.Game } })
