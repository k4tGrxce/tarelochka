local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local AlertService = require(ServerScriptService.Server.Services.Core.AlertService)
local Effecter = require(ReplicatedStorage.Shared.Modules.Effecter)
local EntityService = require(script.Parent.EntityService)
local Math = require(ReplicatedStorage.Shared.Modules.Math)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signals = require(ServerScriptService.Server.Data.Signals)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)
local TimeService = require(ServerScriptService.Server.Services.Core.TimeService)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local MBS = {}
MBS._active = false
MBS._lastTriggeredDay = nil :: number?
MBS._bossEntity = nil :: Model?

export type MBS = typeof(MBS) & {
	networker: Networker.Networker,
}

local TIME_LOCK_KEY = "MeteorBoss"
local EVERY_N_NIGHTS = 1 -- 5

local FLIGHT_TIME = 4.5
local SKY_UP = Vector3.new(0, 1, 0)

local BOSS_NAMES = {
	"BigZombie",
	"BigFireZombie",
	"BigShadowZombie",
}

--/ /-----------------------------------------------/ /--

local function getBossSpawnZone(): BasePart?
	return workspace.Game.Map:FindFirstChild("BossSpawnZone", true)
end

local function getRandomBossName(): string
	if #BOSS_NAMES <= 0 then
		return "BigZombie"
	end
	return BOSS_NAMES[math.random(1, #BOSS_NAMES)]
end

--/ /-----------------------------------------------/ /--

function MBS.init(self: MBS)
	self.networker = Networker.new(script.Name, self, {})
end

function MBS.start(self: MBS)
	TimeService.NightStarted:Connect(function()
		self:_tryStartEvent()
	end)

	Signals.Entity.Died:Connect(function(entity)
		if self._active and self._bossEntity == entity then
			self:_finishEvent()
		end
	end)
end

--/ /-----------------------------------------------/ /--

function MBS._tryStartEvent(self: MBS)
	if self._active then
		return
	end

	local day = TimeService:getDay()
	if day % EVERY_N_NIGHTS ~= 0 then
		return
	end

	if self._lastTriggeredDay == day then
		return
	end
	self._lastTriggeredDay = day

	self:_startEvent(day)
end

function MBS._startEvent(self: MBS, day: number)
	self._active = true

	TimeService:acquireTimeLock(TIME_LOCK_KEY)
	AlertService:globalAll(`☄️ Meteor incoming! Day {day} boss event started!`)

	local success = self:_spawnMeteorAndBoss()
	if not success then
		self:_finishEvent()
	end

	self.networker:fireAll("_onEventStarted")
end

function MBS._finishEvent(self: MBS)
	if not self._active then
		return
	end

	self._active = false
	self._bossEntity = nil

	self.networker:fireAll("_onEventFinished")
	AlertService:globalAll(`Boss defeated. Time continues.`)
	TimeService:releaseTimeLock(TIME_LOCK_KEY)
end

--/ /-----------------------------------------------/ /--

function MBS._spawnMeteorAndBoss(self: MBS): boolean
	local mainHitbox = getBossSpawnZone()
	if not mainHitbox then
		return false
	end

	local meteor = Effecter.cloneVFX("Meteor")
	if not meteor then
		return false
	end

	local hitPos, hitNormal = Math.randomPointOnCapCylinder(mainHitbox)
	local startPos = hitPos
		+ hitNormal * 220 -- “издалека” по направлению нормали
		+ SKY_UP * 260 -- высота

	local startCF = CFrame.lookAt(startPos, hitPos)
	meteor:PivotTo(startCF)
	meteor.Parent = workspace

	local hitCF = CFrame.lookAt(hitPos, hitPos - hitNormal)
	Tween.tweenPivot(meteor, hitCF, {
		time = FLIGHT_TIME,
		style = Enum.EasingStyle.Circular,
		direction = Enum.EasingDirection.In,
	})

	task.delay(FLIGHT_TIME, function()
		if not meteor or not meteor.Parent then
			return
		end

		meteor:Destroy()

		self:_onMeteorImpact(hitPos)
		self:_spawnBossAtPos(hitPos)
	end)

	return true
end

function MBS._spawnBossAtPos(self: MBS, position: Vector3): boolean
	local bossName = getRandomBossName()

	local entity = EntityService:spawnEntity(bossName, CFrame.new(position))
	entity:AddTag(Tags.Boss)

	local height = Math.getModelHeight(entity)
	local targetCF = CFrame.new(position + Vector3.new(0, height * 2, 0))
	entity:PivotTo(targetCF)

	self._bossEntity = entity
	return self._bossEntity ~= nil
end

--/ /-----------------------------------------------/ /--

function MBS._onMeteorImpact(self: MBS, hitPos: Vector3)
	self.networker:fireAll("_onMeteorImpact", hitPos)
end

return Service(script.Name, MBS) :: MBS
