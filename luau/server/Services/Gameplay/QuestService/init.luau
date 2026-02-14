local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local DataService = require(ServerScriptService.Server.Services.Core.DataService)
local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local QuestConfigs = require(ReplicatedStorage.Shared.Configs.QuestConfigs)
local QuestPools = require(ReplicatedStorage.Shared.Configs.QuestPools)
local QuestUtils = require(ReplicatedStorage.Shared.Utils.QuestUtils)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signals = require(ServerScriptService.Server.Data.Signals)

local log = Logger.new(script.Name)

local QS = {}
QS.activeEvent = nil :: string?

type QuestPool = QuestPools.QuestPool

type QuestData = QuestUtils.QuestData

type QuestConfig = QuestConfigs.QuestConfig

export type QS = typeof(QS) & {
	networker: Networker.Server,
}

local INTERVALS: { [string]: number } = {
	Daily = 24 * 60 * 60,
	Weekly = 7 * 24 * 60 * 60,
	Monthly = 30 * 24 * 60 * 60,
}
local QUEST_COUNTS = {
	Daily = 10,
	Weekly = 10,
	Monthly = 10,
	Events = 2,
}

local ACTIVE_EVENTS: { [string]: boolean } = {
	Halloween = false,
	Christmas = false,
}
local EVENT_PERIODS: { [string]: { StartAt: number, EndAt: number } } = {
	Halloween = {
		StartAt = 0,
		EndAt = 0,
	},

	Christmas = {
		StartAt = os.time({ year = 2025, month = 11, day = 29 }),
		EndAt = os.time({ year = 2026, month = 1, day = 10 }),
	},
}

--/ /-----------------------------------------------/ /--

local function validateActiveEvents()
	local activeList = {}

	for eventName, isActive in pairs(ACTIVE_EVENTS) do
		if isActive then
			table.insert(activeList, eventName)
		end
	end

	if #activeList > 1 then
		log:warn("Multiple events active at once! Only one should be active.")
		log:warn("Active events:", table.concat(activeList, ", "))

		local keep = activeList[1]
		for eventName in pairs(ACTIVE_EVENTS) do
			ACTIVE_EVENTS[eventName] = (eventName == keep)
		end

		log:warn("Forced to keep only:", keep)
	elseif #activeList == 0 then
		log:warn("No events active. Event quests will be disabled.")
	end
end

--/ /-----------------------------------------------/ /--

local function isExpired(updatedAt: number, interval: number): boolean
	return os.time() - updatedAt >= interval
end

local function isEventRunning(eventName): boolean
	local active = ACTIVE_EVENTS[eventName]
	if not active then
		return false
	end

	local info = EVENT_PERIODS[eventName]
	if not info then
		return false
	end

	local now = os.time()
	return now >= (info.StartAt or 0) and now <= (info.EndAt or 0)
end

local function clearQuestContainer(container)
	container.UpdatedAt = os.time()
	container.Active = {}
end

local function pickRandomFromPool(pool: QuestPool, count: number): { string }
	local available = {}
	for _, id in ipairs(pool) do
		if QuestConfigs[id] then
			table.insert(available, id)
		end
	end

	-- перемешивание Фишера-Йетса
	for i = #available, 2, -1 do
		local j = math.random(1, i)
		available[i], available[j] = available[j], available[i]
	end

	local selected: { string } = {}
	for i = 1, math.min(count, #available) do
		table.insert(selected, available[i])
	end

	return selected
end

--/ /-----------------------------------------------/ /--

function QS.init(self: QS)
	validateActiveEvents()

	self.networker = Networker.Server.new(script.Name, self, {
		{
			Handler = self.getAllActiveQuests,
			Debounce = 1,
		},
		{
			Handler = self.getActiveEvent,
			Debounce = 1,
		},
	})

	self:_defineActiveEvent()
end

function QS.start(self: QS)
	Observers.observePlayer(function(player)
		local cleanup = DataService:observeProfile(player, function(profile)
			-- обновить сразу при загрузке
			self:_updatePlayerQuests(player, profile)

			-- авто-обновление каждые 30 секунд
			local running = true
			local thread = task.spawn(function()
				while running do
					task.wait(30)
					self:_updatePlayerQuests(player, profile)
				end
			end)

			return function()
				running = false
				task.cancel(thread)
			end
		end)

		return cleanup
	end)

	Signals.Quest.Progressed:Connect(function(player, pool, id, progress)
		self.networker:fire(player, "onQuestProgressed", pool, id, progress)
	end)

	Signals.Quest.Completed:Connect(function(player, pool, id)
		self.networker:fire(player, "onQuestCompleted", pool, id)
	end)
end

--/ /-----------------------------------------------/ /--

function QS.getActiveEvent(self: QS): string?
	return self.activeEvent
end

function QS.getAllActiveQuests(_: QS, player: Player): { [string]: QuestData }
	local profile = DataService:waitProfile(player)
	if not profile then
		return {}
	end

	local quests: { [string]: QuestData } = {}
	for pool, data in pairs(profile.Data.Quests) do
		if type(data) == "table" then
			quests[pool] = data.Active
		end
	end

	return quests
end

--/ /-----------------------------------------------/ /--

function QS._defineActiveEvent(self: QS)
	for eventName, _ in pairs(ACTIVE_EVENTS) do
		if isEventRunning(eventName) then
			self.activeEvent = eventName
			break
		end
	end
end

--/ /-----------------------------------------------/ /--

function QS._updatePlayerQuests(self: QS, player: Player, profile)
	if not profile then
		return
	end

	local quests = profile.Data.Quests
	if not quests then
		return
	end

	self:_updateBasicQuests(player, quests)
	self:_updateEventQuests(player, quests)
end

function QS._updateBasicQuests(self: QS, player: Player, quests)
	for key, interval in pairs(INTERVALS) do
		local container = quests[key]
		if container and isExpired(container.UpdatedAt, interval) then
			for _, q in ipairs(container.Active) do
				self.networker:fire(player, "onQuestRemoved", key, q.Id)
			end

			self:_generateQuests(player, container, key)
		end
	end
end

function QS._updateEventQuests(self: QS, player: Player, quests)
	local eventContainer = quests.Events
	if not eventContainer then
		log:warn(`Missing event container in profile data of "@{player.Name}" player!`)
		return
	end

	-- 1) если события нет → удалить event-квесты, но только один раз
	if not self.activeEvent then
		if #eventContainer.Active > 0 then
			for _, q in ipairs(eventContainer.Active) do
				self.networker:fire(player, "onQuestRemoved", "Events", q.Id)
			end

			clearQuestContainer(eventContainer)
		end
		return
	end

	local period = EVENT_PERIODS[self.activeEvent]
	if not period then
		log:warn(`Event period of "{self.activeEvent}" event not found!`)
		return
	end

	-- 2) если событие есть, но квесты ещё НЕ созданы — создаём
	if eventContainer.UpdatedAt < period.StartAt then
		self:_generateQuests(player, eventContainer, "Events")
	end
end

--/ /-----------------------------------------------/ /--

function QS._generateQuests(self: QS, player: Player, container, key: string)
	local pool = QuestPools[key]
	if not pool then
		log:warn(`Quest pool "{key}" not found!`)
		return
	end

	local count = QUEST_COUNTS[key] or 1
	local selected = pickRandomFromPool(pool, count)

	clearQuestContainer(container)

	for _, id in ipairs(selected) do
		local data = {
			Id = id,
			Progress = 0,
			Completed = false,
		}
		table.insert(container.Active, data)
	end

	for _, data in pairs(container.Active) do
		self.networker:fire(player, "onQuestAdded", key, data)
	end
end

return Service(script.Name, QS) :: QS
