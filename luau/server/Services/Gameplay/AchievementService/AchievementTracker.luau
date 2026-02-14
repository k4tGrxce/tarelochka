local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local AchievementConfigs = require(ReplicatedStorage.Shared.Configs.AchievementConfigs)
local DataService = require(ServerScriptService.Server.Services.Core.DataService)
local Signals = require(ServerScriptService.Server.Data.Signals)

local AT = {}

export type AT = typeof(AT) & {}

--/ /-----------------------------------------------/ /--

function AT.start(self: AT)
	Signals.Achievement.Reset:Connect(function(player, target)
		self:resetProgress(player, target)
	end)

	Signals.Achievement.Progress:Connect(function(player, target, amount)
		self:addProgress(player, target, amount)
	end)

	Signals.Achievement.ProgressMany:Connect(function(players, target, amount)
		for _, player in ipairs(players) do
			self:addProgress(player, target, amount)
		end
	end)
end

--/ /-----------------------------------------------/ /--

function AT.addProgress(_: AT, player: Player, target: string, amount: number)
	local profile = DataService:waitProfile(player)
	local achievements = profile and profile.Data.Achievements
	if not achievements then
		return
	end

	for id, data in pairs(achievements) do
		if data.Completed then
			continue
		end

		local config = AchievementConfigs[id]
		if not config or config.Target ~= target then
			continue
		end

		data.Progress = math.clamp(data.Progress + amount, 0, config.Required)
		Signals.Achievement.Progressed:Fire(player, id, data.Progress)

		if data.Progress >= config.Required then
			data.Completed = true
			Signals.Achievement.Completed:Fire(player, id)
		end
	end
end

function AT.resetProgress(_: AT, player: Player, target: string)
	local profile = DataService:waitProfile(player)
	local achievements = profile and profile.Data.Achievements
	if not achievements then
		return
	end

	for id, data in pairs(achievements) do
		if data.Completed then
			continue
		end

		local config = AchievementConfigs[id]
		if not config or config.Target ~= target then
			continue
		end

		data.Progress = 0
		Signals.Achievement.Progressed:Fire(player, id, 0)
	end
end

return AT :: AT
