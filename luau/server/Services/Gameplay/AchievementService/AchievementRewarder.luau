local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local AchievementConfigs = require(ReplicatedStorage.Shared.Configs.AchievementConfigs)
local RewardService = require(ServerScriptService.Server.Services.Core.RewardService)
local Signals = require(ServerScriptService.Server.Data.Signals)

local AR = {}

export type AR = typeof(AR) & {}

--/ /-----------------------------------------------/ /--

function AR.start(_: AR)
	Signals.Achievement.Claimed:Connect(function(player, id)
		local config = AchievementConfigs[id]
		if not config then
			return
		end

		RewardService:award(player, config.Rewards)
	end)
end

return AR :: AR
