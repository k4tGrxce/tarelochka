local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local QuestUtils = require(ReplicatedStorage.Shared.Utils.QuestUtils)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)

local QS = {}
QS.quests = {} :: { [string]: { [string]: QuestData } }
QS.activeEvent = nil :: string?

type QuestData = QuestUtils.QuestData

export type QS = typeof(QS) & {
	networker: Networker.Client,
}

function QS.init(self: QS)
	self.networker = Networker.Client.new(script.Name, self, {
		{
			Handler = self.onQuestAdded,
		},
		{
			Handler = self.onQuestRemoved,
		},
		{
			Handler = self.onQuestProgressed,
		},
		{
			Handler = self.onQuestCompleted,
		},
	})
end

function QS.start(self: QS)
	self:_requestInitialSync()
end

--/ /-----------------------------------------------/ /--

function QS._requestInitialSync(self: QS)
	local quests: { [string]: { QuestData } } = self.networker:fetch("getAllActiveQuests")
	for pool, active in pairs(quests) do
		local list = self.quests[pool] or {}
		for _, data in ipairs(active) do
			list[data.Id] = data
		end
		self.quests[pool] = list
	end

	self.activeEvent = self.networker:fetch("getActiveEvent")
end

function QS.getData(self: QS, pool: string, id: string): QuestData?
	local list = self:getQuests(pool)
	return list[id]
end

function QS.getQuests(self: QS, pool: string): { QuestData }
	return self.quests[pool] or {}
end

function QS.getActiveEvent(self: QS): string?
	return self.activeEvent
end

--/ /-----------------------------------------------/ /--

function QS.onQuestAdded(self: QS, pool: string, data: QuestData)
	local list = self.quests[pool]
	if not list or list[data.Id] ~= nil then
		return
	end
	list[data.Id] = data

	Signals.Quest.Added:Fire(pool, data)
end

function QS.onQuestRemoved(self: QS, pool: string, id: string)
	local list = self.quests[pool]
	if not list or list[id] == nil then
		return
	end

	list[id] = nil

	Signals.Quest.Removed:Fire(pool, id)
end

function QS.onQuestProgressed(self: QS, pool: string, id: string, progress: number)
	local list = self.quests[pool]
	if not list or list[id] == nil then
		return
	end

	local data = list[id]
	data.Progress = progress
	list[id] = data

	Signals.Quest.Progressed:Fire(pool, id, progress)
end

function QS.onQuestCompleted(self: QS, pool: string, id: string)
	local list = self.quests[pool]
	if not list or list[id] == nil then
		return
	end

	local data = list[id]
	data.Completed = true
	list[id] = data

	Signals.Quest.Completed:Fire(pool, id)
end

return Service(script.Name, QS) :: QS
