local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local AutoRodConfigs = require(ReplicatedStorage.Shared.Configs.AutoRodConfigs)
local BaseComponent = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseComponent)
local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)
local ComponentUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ComponentUtils)
local FishingUtils = require(ReplicatedStorage.Shared.Utils.Game.FishingUtils)
local LakeConfigs = require(ReplicatedStorage.Shared.Configs.LakeConfigs)
local LootService = require(ServerScriptService.Server.Services.Core.LootService)
local Randomizer = require(ReplicatedStorage.Shared.Modules.Randomizer)

local AR = setmetatable({}, BaseComponent)
AR.__index = AR

type Component<A, T> = ComponentUtils.Component<A, T>

export type AR = typeof(AR) & Component<{
	RodLevel: number,
	TimeLeft: number,
	NextCatchAt: number,
}, Model> & {
	_config: AutoRodConfigs.AutoRodConfig,
	_rodLevel: number,
	_nextCatchAt: number,
	_secondTickerThread: thread?,
	_loopThread: thread?,
	float: Model,
}

--/ /-----------------------------------------------/ /--

local function randFloat(a: number, b: number): number
	if b < a then
		b = a
	end
	return a + (b - a) * math.random()
end

--/ /-----------------------------------------------/ /--

function AR.new(inst: Instance): AR
	local self = setmetatable({}, AR) :: AR
	BaseComponent.constructor(self, inst)
	self._config = AutoRodConfigs[self.instance.Name]
	self._rodLevel = 1
	self._nextCatchAt = 0
	self._secondTickerThread = nil
	self._loopThread = nil

	self.float = self:get("Float")
	return self
end

function AR.onStart(self: AR)
	self.attributes.RodLevel = 1
	self.attributes.TimeLeft = 0
	self.attributes.NextCatchAt = 0

	self:_startSecondTicker()
	self:_startLoop()
end

--/ /-----------------------------------------------/ /--

function AR._startSecondTicker(self: AR)
	if self._secondTickerThread then
		return
	end
	self._secondTickerThread = task.spawn(function()
		while self.instance.Parent ~= nil do
			local left = math.max(0, self._nextCatchAt - tick())
			self.attributes.TimeLeft = math.floor(left + 0.0001)
			self.attributes.NextCatchAt = self._nextCatchAt

			task.wait(1)
		end
	end)
end

function AR._scheduleNextCatch(self: AR): number
	local interval = randFloat(self._config.IntervalMin, self._config.IntervalMax)
	self._nextCatchAt = tick() + interval
	self.attributes.NextCatchAt = self._nextCatchAt
	self.attributes.TimeLeft = math.max(0, math.floor(interval + 0.0001))
	return interval
end

function AR._doCatch(self: AR)
	local dropTable = LakeConfigs["Ocean"].ItemChances
	local dropName = Randomizer.fetchRandom(dropTable, 1)
	if not dropName then
		return
	end

	local spawnCFrame = self.float:GetPivot()
	for _ = 1, self._rodLevel do
		local item = LootService:spawn(dropName, spawnCFrame)
		local dir = -self.instance:GetPivot().LookVector
		FishingUtils.launchItem(item, nil, dir)
	end
end

function AR._startLoop(self: AR)
	if self._loopThread then
		return
	end

	self._loopThread = task.spawn(function()
		while self.instance.Parent ~= nil do
			local interval = self:_scheduleNextCatch()
			task.wait(interval)

			if self.instance.Parent == nil then
				break
			end

			self:_doCatch()
		end
	end)
end

return Component(script.Name, AR, { ancestorWhiteList = { workspace.Game } })
