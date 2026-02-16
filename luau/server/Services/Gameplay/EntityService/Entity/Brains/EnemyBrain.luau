local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AIMode = require(script.Parent.Parent.AIMode)
local EntityConfigs = require(ReplicatedStorage.Shared.Configs.EntityConfigs)

local EB = {}
EB.__index = EB

type EntityConfig = EntityConfigs.EntityConfig

export type EnemyBrain = typeof(EB) & {
	attackCd: number,
}

function EB.new()
	return setmetatable({
		attackCd = 0,
	}, EB)
end

--/ /-----------------------------------------------/ /--

function EB.tick(self: EnemyBrain, entity, dt: number)
	if not entity.alive then
		return
	end

	-- 1) найти цель
	local config: EntityConfig = entity.config
	local targetPlayer = entity.targeting:update(dt, config.Perception.DetectionRange)

	local char = targetPlayer and targetPlayer.Character
	local pp = char and char.PrimaryPart

	if not pp then
		entity:setMode(AIMode.Walk)
		entity:applyPatrol(dt)
		return
	end

	-- 2) решить состояние по дистанции
	local entityRoot = entity.rootPart
	local source = entityRoot.Position - Vector3.new(0, entityRoot.Size.Y, 0)

	local goal = pp.Position
	local dist = (goal - source).Magnitude

	local combat = config.Combat or error(`Combat config is missing: {entity.instance.Name}`)
	if dist <= combat.AttackRange then
		entity:setMode(AIMode.Attack)

		-- атака по кулдауну (если хочешь оставить в entity.applyAttack — убери этот блок)
		self.attackCd -= dt
		if self.attackCd <= 0 then
			self.attackCd = combat.AttackCooldown
			entity:applyAttack(dt, char)
		end
	else
		entity:setMode(AIMode.Chase)
		entity:applyChase(dt, goal)
	end
end

return table.freeze(EB) :: EnemyBrain
