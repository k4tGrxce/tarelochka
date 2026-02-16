local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local BaseScreen = require(StarterPlayer.StarterPlayerScripts.Client.UI.Screens.Base.BaseScreen)
local BossHealthCounter = require(script.BossHealthCounter)
local EntityConfigs = require(ReplicatedStorage.Shared.Configs.EntityConfigs)
local EntityService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Gameplay.EntityService)

local BH = setmetatable({}, BaseScreen)
BH._counters = {} :: { [string]: BossHealthCounter.BHC }

export type BH = typeof(BH) & BaseScreen.BaseScreen & {
	main: Frame,
}

function BH.init(self: BH)
	BaseScreen.constructor(self, script.Name)
	self.main = self:get("Main")
end

function BH.start(self: BH)
	EntityService.BossAdded:Connect(function(boss)
		self:_addBossCounter(boss.Name)
	end)
	EntityService.BossRemoved:Connect(function(boss)
		self:_removeBossCounter(boss.Name)
	end)
	EntityService.BossHealthChanged:Connect(function(boss, health)
		self:_updateBossHealth(boss.Name, health)
	end)
end

--/ /-----------------------------------------------/ /--

function BH._addBossCounter(self: BH, bossName: string)
	local counters = self._counters
	if counters[bossName] then
		return
	end

	local entityConfig = EntityConfigs[bossName]
	if not entityConfig then
		return
	end

	local counter = BossHealthCounter.new(bossName)
	counter:configure(entityConfig)
	counter:setParent(self.main)
	counters[bossName] = counter
end

function BH._removeBossCounter(self: BH, bossName: string)
	local counters = self._counters
	local counter = counters[bossName]
	if counter then
		counter:destroy()
		counters[bossName] = nil
	end
end

function BH._updateBossHealth(self: BH, bossName: string, health: number)
	local counters = self._counters
	local counter = counters[bossName]
	if counter then
		counter:updateHealth(health)
	end
end

return BH :: BH
