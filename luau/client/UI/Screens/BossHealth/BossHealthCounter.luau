local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseElement = require(ReplicatedStorage.Shared.UI.Elements.BaseElement)
local EntityConfigs = require(ReplicatedStorage.Shared.Configs.EntityConfigs)
local Formatting = require(ReplicatedStorage.Shared.Packages.Formatting)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local BHC = setmetatable({}, BaseElement)
BHC.__index = BHC

export type BHC = typeof(BHC) & BaseElement.BaseElement<Frame> & {
	_maxHealth: number,
	_oldHealth: number,
	bossName: TextLabel,
	healthCounter: TextLabel,
	bar: string,
}

--/ /-----------------------------------------------/ /--

local function formatHealth(hp: number, maxHP: number): string
	hp = math.max(hp, 0)
	if hp <= 0 then
		return "DEAD"
	end

	return `{Formatting.commaFormat(hp)}/{Formatting.commaFormat(maxHP)} HP`
end

--/ /-----------------------------------------------/ /--

function BHC.new(bossName: string): BHC
	local self = setmetatable({}, BHC) :: BHC
	BaseElement.constructor(self, script.Name)
	self._oldHealth = 0

	self.bossName = self:get("BossName")
	self.bossName.Text = bossName
	self.healthCounter = self:get("HealthCounter")
	self.bar = self:get("Bar")
	return self
end

function BHC.configure(self: BHC, entityConfig: EntityConfigs.EntityConfig)
	self._maxHealth = entityConfig.Stats.Health
end

--/ /-----------------------------------------------/ /--

function BHC.updateHealth(self: BHC, health: number)
	self:_updateProgress(health)
	self:_updateCounter(health)
end

--/ /-----------------------------------------------/ /--

function BHC._updateProgress(self: BHC, health: number)
	local p = math.clamp(health / self._maxHealth, 0, 1)
	local size = UDim2.fromScale(p, self.bar.Size.Y.Scale)
	Tween.tween(self.bar, { Size = size })
end

function BHC._updateCounter(self: BHC, health: number)
	Tween.tweenByValue(Instance.new("IntValue"), self._oldHealth, health, function(hp)
		self.healthCounter.Text = formatHealth(hp, self._maxHealth)
	end)
	self._oldHealth = health
end

return BHC :: BHC
