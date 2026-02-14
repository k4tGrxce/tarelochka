local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local AIMode = require(ServerScriptService.Server.Components.Entities.Entity.AIMode)
local EntityConfigs = require(ReplicatedStorage.Shared.Configs.EntityConfigs)

local PB = {}
PB.__index = PB

type EntityConfig = EntityConfigs.EntityConfig

export type PassiveBrain = typeof(PB) & {
	fleeing: boolean,
	fleeUntil: number,
	lastHealth: number?,

	threatPlayer: Player?,

	fleeGoal: Vector3?,
	fleeGoalT: number,
	fleeGoalInterval: number,
}

--/ /-----------------------------------------------/ /--

local function getFleeDestination(from: Vector3, threat: Vector3, distance: number): Vector3
	local away = from - threat
	local dir = Vector3.new(away.X, 0, away.Z)
	local unit = dir.Magnitude > 0.001 and dir.Unit or Vector3.new(1, 0, 0)
	local jitter = Vector3.new((math.random() - 0.5) * 6, 0, (math.random() - 0.5) * 6)
	return from + unit * math.max(distance, 8) + jitter
end

--/ /-----------------------------------------------/ /--s

function PB.new()
	return setmetatable({
		fleeing = false,
		fleeUntil = 0,
		lastHealth = nil,

		threatPlayer = nil,

		-- чтобы не пересчитывать точку убегания каждый тик
		fleeGoal = nil,
		fleeGoalT = 0,
		fleeGoalInterval = 0.6,
	}, PB)
end

--/ /-----------------------------------------------/ /--

function PB.bindDamage(self: PassiveBrain, entity)
	if not entity.humanoid then
		return
	end
	self.lastHealth = entity.humanoid.Health

	entity:connect(entity.humanoid.HealthChanged:Connect(function(newHealth)
		if self.lastHealth ~= nil and newHealth < self.lastHealth then
			self.fleeing = true
			self.fleeUntil = tick() + (entity.config.FleeDuration or 2)
			-- threat назначим в tick (по ближайшему) или можно сразу тут, если есть attacker
		end
		self.lastHealth = newHealth
	end))
end

function PB.tick(self: PassiveBrain, entity, dt: number)
	-- lazy bind (один раз)
	if self.lastHealth == nil then
		self:bindDamage(entity)
	end

	-- обновим ближайшую угрозу редко
	local config: EntityConfig = entity.config
	self.threatPlayer = entity.targeting:update(dt, config.Perception.DetectionRange)

	-- fleeing?
	if self.fleeing and tick() < self.fleeUntil then
		local threatChar = self.threatPlayer and self.threatPlayer.Character
		local pp = threatChar and threatChar.PrimaryPart

		if pp then
			entity.humanoid.WalkSpeed = config.Movement.RunSpeed
			entity:setMode(AIMode.Run)

			self.fleeGoalT += dt
			if not self.fleeGoal or self.fleeGoalT >= self.fleeGoalInterval then
				self.fleeGoalT = 0

				local fleeDist = config.Flee and config.Flee.FleeDistance or 20
				self.fleeGoal = getFleeDestination(entity.rootPart.Position, pp.Position, fleeDist)
			end

			entity.locomotion:update(dt, self.fleeGoal)
			return
		end
	else
		self.fleeing = false
	end

	-- patrol
	entity:setMode(AIMode.Walk)
	entity:applyPatrol(dt)
end

return table.freeze(PB) :: PassiveBrain
