local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local AchievementUtils = require(ReplicatedStorage.Shared.Utils.AchievementUtils)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)

local AS = {}
AS.selectedAchievement = nil :: string?
AS.achievements = {} :: { [string]: AchievementData }

type AchievementData = AchievementUtils.AchievementData

export type AS = typeof(AS) & {
	networker: Networker.Client,
}

--/ /-----------------------------------------------/ /--

function AS.init(self: AS)
	self.networker = Networker.Client.new(script.Name, self, {
		{
			Handler = self.onAchievementAdded,
		},
		{
			Handler = self.onAchievementProgressed,
		},
		{
			Handler = self.onAchievementCompleted,
		},
		{
			Handler = self.onAchievementClaimed,
		},
	})
end

function AS.start(self: AS)
	self:_requestInitialSync()
end

--/ /-----------------------------------------------/ /--

function AS._requestInitialSync(self: AS)
	local list: { AchievementData } = self.networker:fetch("getAllAchievements")
	for _, data in ipairs(list) do
		self.achievements[data.Id] = data
	end
end

--/ /-----------------------------------------------/ /--

function AS.getSelectedData(self: AS): AchievementData?
	return self.achievements[self.selectedAchievement]
end

function AS.getData(self: AS, id: string): AchievementData?
	return self.achievements[id]
end

function AS.getAll(self: AS): { [string]: AchievementData }
	return self.achievements
end

function AS.getSelected(self: AS): string?
	return self.selectedAchievement
end

function AS.select(self: AS, id: string?)
	if self.selectedAchievement ~= id and id ~= nil then
		self.selectedAchievement = id
	else
		self.selectedAchievement = nil
	end

	Signals.Achievement.Selected:Fire(self.selectedAchievement)
end

--/ /-----------------------------------------------/ /--

function AS.tryClaimSelected(self: AS): boolean
	if not self.selectedAchievement then
		return false
	end

	local ok = self.networker:fetch("claimReward", self.selectedAchievement)
	return ok
end

--/ /-----------------------------------------------/ /--

function AS.onAchievementAdded(self: AS, data: AchievementData)
	if self.achievements[data.Id] ~= nil then
		return
	end

	self.achievements[data.Id] = data

	Signals.Achievement.Added:Fire(data)
end

function AS.onAchievementProgressed(self: AS, id: string, progress: number)
	local data = self.achievements[id]
	if not data then
		return
	end

	data.Progress = progress
	self.achievements[id] = data

	Signals.Achievement.Progressed:Fire(id, progress)
end

function AS.onAchievementCompleted(self: AS, id: string)
	local data = self.achievements[id]
	if not data then
		return
	end

	data.Completed = true
	self.achievements[id] = data

	Signals.Achievement.Completed:Fire(id)
end

function AS.onAchievementClaimed(self: AS, id: string)
	local data = self.achievements[id]
	if not data then
		return
	end

	data.Claimed = true
	self.achievements[id] = data

	Signals.Achievement.Claimed:Fire(id)
end

return Service(script.Name, AS) :: AS
