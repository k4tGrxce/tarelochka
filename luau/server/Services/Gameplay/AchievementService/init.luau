local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local AchievementConfigs = require(ReplicatedStorage.Shared.Configs.AchievementConfigs)
local AchievementPools = require(ReplicatedStorage.Shared.Configs.AchievementPools)
local AchievementUtils = require(ReplicatedStorage.Shared.Utils.AchievementUtils)
local DataService = require(ServerScriptService.Server.Services.Core.DataService)
local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signals = require(ServerScriptService.Server.Data.Signals)

local log = Logger.new(script.Name)

local AS = {}

type AchievementPool = AchievementPools.AchievementPool

type AchievementData = AchievementUtils.AchievementData

type AchievementConfig = AchievementConfigs.AchievementConfig

export type AS = typeof(AS) & {
	networker: Networker.Server,
}

--/ /-----------------------------------------------/ /--

local function isCompleted(progress: number, required: number): boolean
	return progress >= required
end

--/ /-----------------------------------------------/ /--

function AS.init(self: AS)
	self.networker = Networker.Server.new(script.Name, self, {
		{
			Handler = self.getAllAchievements,
			Debounce = 1,
		},
		{
			Handler = self.claimReward,
			Debounce = 0.5,
		},
	})
end

function AS.start(self: AS)
	Observers.observePlayer(function(player)
		self:_generateAchievements(player)
	end)

	Signals.Achievement.Progressed:Connect(function(player, id, progress)
		self.networker:fire(player, "onAchievementProgressed", id, progress)
		self:_updateAchievement(player, id, progress)
	end)
end

--/ /-----------------------------------------------/ /--

function AS.getAllAchievements(_: AS, player: Player): { [string]: AchievementData }
	local profile = DataService:waitProfile(player)
	if not profile then
		return {}
	end

	local achievements: { [string]: AchievementData } = {}
	for _, pool in pairs(AchievementPools) do
		for _, id in ipairs(pool) do
			local achievementData = profile.Data.Achievements[id]
			if achievementData then
				achievements[id] = achievementData
			end
		end
	end

	return achievements
end

function AS.getAchievement(_: AS, player: Player, id: string): AchievementData
	local profile = DataService:waitProfile(player)
	if not profile then
		return {} :: AchievementData
	end

	local data = profile.Data.Achievements[id]
	if not data then
		log:warn(`Not found achievement data of "{id}" by @{player.Name}!`)
	end

	return data
end

function AS.claimReward(self: AS, player: Player, id: string)
	local data = self:getAchievement(player, id)
	if not data or data.Claimed then
		return false
	end

	data.Claimed = true
	Signals.Achievement.Claimed:Fire(player, id)
	self.networker:fire(player, "onAchievementClaimed", id)
	return true
end

--/ /-----------------------------------------------/ /--

function AS._updateAchievement(self: AS, player: Player, id: string, progress: number)
	local profile = DataService:waitProfile(player)
	if not profile then
		return
	end

	local achievementData = profile.Data.Achievements[id]
	if not achievementData then
		log:warn(`Achievement "{id}" not found in profile data for player "{player.Name}"!`)
		return
	end

	achievementData.Progress = progress

	local config = AchievementConfigs[id]
	if not config then
		log:warn(`Missing achievement config of "{id}"!`)
		return
	end

	if not achievementData.Completed and isCompleted(achievementData.Progress, config.Required) then
		achievementData.Completed = true
		self.networker:fire(player, "onAchievementCompleted", id)
	end

	self.networker:fire(player, "onAchievementProgressed", id, progress)
end

function AS._generateAchievements(self: AS, player: Player)
	local profile = DataService:waitProfile(player)
	if not profile then
		return
	end

	local achievements = profile.Data.Achievements
	for _, pool in pairs(AchievementPools) do
		for _, id in ipairs(pool) do
			if not achievements[id] then
				local data = {
					Id = id,
					Progress = 0,
					Completed = false,
					Claimed = false,
				}
				achievements[id] = data

				self.networker:fire(player, "onAchievementAdded", data)
			end
		end
	end
end

return Service(script.Name, AS) :: AS
