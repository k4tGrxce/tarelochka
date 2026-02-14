local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local QuestConfigs = require(ReplicatedStorage.Shared.Configs.QuestConfigs)
local RewardService = require(ServerScriptService.Server.Services.Core.RewardService)
local RewardUtils = require(ReplicatedStorage.Shared.Utils.RewardUtils)
local Signals = require(ServerScriptService.Server.Data.Signals)

local QR = {}

type RewardData = RewardUtils.RewardData

export type QR = typeof(QR) & {}

function QR.start(_: QR)
	Signals.Quest.Completed:Connect(function(player, _, id)
		local config = QuestConfigs[id]
		if not config then
			return
		end

		RewardService:award(player, config.Rewards)
	end)
end

return QR :: QR
