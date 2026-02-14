-- local Players = game:GetService("Players")
-- local ReplicatedFirst = game:GetService("ReplicatedFirst")
-- local ReplicatedStorage = game:GetService("ReplicatedStorage")
-- local RunService = game:GetService("RunService")
-- local ServerScriptService = game:GetService("ServerScriptService")

-- local Animationer = require(ReplicatedStorage.Shared.Packages.Animationer)
-- local BaseComponent = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseComponent)
-- local ComponentUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ComponentUtils)
-- local Entities = require(ServerScriptService.Server.Data.Entities)
-- local EntityUtils = require(ReplicatedStorage.Shared.Utils.EntityUtils)
-- local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
-- local Signals = require(ServerScriptService.Server.Data.Signals)
-- local Tagger = require(ReplicatedStorage.Shared.Modules.Tagger)
-- local Tags = require(ReplicatedStorage.Shared.Data.Tags)
-- local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)
-- local Utils = require(ReplicatedStorage.Shared.Modules.Utils)

-- local log = Logger.new(script.Name)

-- local Entity = setmetatable({}, BaseComponent)
-- Entity.__index = Entity

-- type EntityConfig = Entities.EntityConfig

-- type EntityLoot = EntityUtils.EntityLoot

-- export type Entity = typeof(Entity) & ComponentUtils.Component<{
-- 	DeleteOnDied: boolean?,
-- }, Model> & {
-- 	animationPath: { string },
-- 	loot: { EntityLoot },

-- 	rootPart: BasePart,
-- 	humanoid: Humanoid,
-- 	animationer: Animationer.Animationer,
-- 	healthProgress: any,

-- 	config: EntityConfig,
-- 	dead: boolean,
-- 	alive: boolean,
-- 	moving: boolean,
-- 	state: string,
-- }

-- local PARTS_DELETE_DURATION = 1

-- function Entity.constructor(self: Entity, inst: Instance)
-- 	BaseComponent.constructor(self, inst)
-- 	Utils.setCollisionGroup(inst, "Entity")

-- 	self.instance:AddTag(Tags.Entity)

-- 	self.rootPart = inst:FindFirstChild("HumanoidRootPart", true) :: BasePart
-- 	self.humanoid = inst:FindFirstChild("Humanoid", true) :: Humanoid
-- 	self:connect(self.humanoid.Died:Once(function()
-- 		self:onDied()
-- 	end))
-- 	self:connect(self.humanoid.Running:Connect(function(speed)
-- 		self:handleRunning(speed)
-- 	end))
-- 	self:connect(self.humanoid.HealthChanged:Connect(function(health)
-- 		self:handleHealthChanged(health)
-- 	end))

-- 	local animator = self.humanoid:FindFirstChild("Animator", true)
-- 	self.animationer = Animationer.new(animator, self.animationPath)

-- 	-- self.healthProgress = HealthProgress.new(inst)
-- 	-- self.healthProgress:hide()

-- 	self.config = Entities[inst.Name]
-- 	if not self.config then
-- 		log:warn(`Entity config of "{inst.Name}" not found!`)
-- 	end

-- 	self.alive = true
-- 	self.dead = false
-- 	self.moving = false
-- 	self.state = "Idle"

-- 	self:connect(RunService.Heartbeat:Connect(function()
-- 		self:updateAI()
-- 	end))

-- 	return self
-- end

-- function Entity.isAlive(self: Entity): boolean
-- 	return (self.humanoid.Health :: number) > 0
-- end

-- function Entity.jump(self: Entity)
-- 	if self.humanoid then
-- 		self.humanoid.Jump = true
-- 	end
-- end

-- --/ /-----------------------------------------------/ /--

-- function Entity.updateAI(self: Entity) end

-- --/ /-----------------------------------------------/ /--

-- function Entity.findClosestPlayer(self: Entity, range: number)
-- 	local closest = nil
-- 	local nearest = math.huge

-- 	for _, player in ipairs(Players:GetPlayers()) do
-- 		local char = player.Character
-- 		local pp = char and char.PrimaryPart
-- 		if pp then
-- 			local dist = (pp.Position - self.rootPart.Position).Magnitude
-- 			if dist < range and dist < nearest then
-- 				nearest = dist
-- 				closest = player
-- 			end
-- 		end
-- 	end

-- 	return closest
-- end

-- function Entity.changeState(self: Entity, newState: string)
-- 	if self.state ~= newState then
-- 		self.state = newState
-- 	end
-- end

-- function Entity.delete(self: Entity)
-- 	Tween.tweenAllParts(self.instance, { Transparency = 1 }, { time = PARTS_DELETE_DURATION })

-- 	task.delay(PARTS_DELETE_DURATION, function()
-- 		self.instance:Destroy()
-- 	end)
-- end

-- function Entity.addTagsAfterDied(self: Entity)
-- 	Tagger.addTags(self.instance, Tags.Draggable, Tags.Flammable, Tags.Highlightable, Tags.Storable, Tags.Scrappable)
-- end

-- --/ /-----------------------------------------------/ /--

-- function Entity.onDied(self: Entity)
-- 	self.alive = false
-- 	self.dead = true

-- 	self.animationer:stopAll()

-- 	if self.humanoid then
-- 		self.humanoid:Destroy()
-- 		self.humanoid = nil :: any
-- 	end

-- 	if self.attributes.DeleteOnDied then
-- 		self:delete()
-- 	else
-- 		self:addTagsAfterDied()
-- 	end

-- 	Tagger.removeTags(self.instance, Tags.Entity, Tags.Enemy)

-- 	Signals.Entity.Died:Fire(self.instance, self.loot)
-- end

-- function Entity.handleRunning(self: Entity, speed: number)
-- 	if not self.animationer then
-- 		log:warn(`Animationer not found!`)
-- 		return
-- 	end

-- 	if speed > 0 then
-- 		if self.state == "Walk" then
-- 			self.animationer:switch("Walk")
-- 		elseif self.state == "Run" then
-- 			local anim = self.animationer:has("Run") and "Run" or "Walk"
-- 			self.animationer:switch(anim)
-- 		elseif self.state == "Swim" then
-- 			self.animationer:switch("Swim")
-- 		else
-- 			self.animationer:switch("Idle")
-- 		end
-- 	else
-- 		self.animationer:switch("Idle")
-- 	end
-- end

-- function Entity.handleHealthChanged(self: Entity, health: number)
-- 	--local procent = math.clamp(health / self.humanoid.MaxHealth, 0, 1)
-- 	-- self.healthProgress:updateBar(procent)
-- 	-- self.healthProgress:showOnTime(2)
-- end

-- return Entity :: Entity

return false
