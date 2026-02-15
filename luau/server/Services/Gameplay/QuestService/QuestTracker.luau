local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local DataService = require(ServerScriptService.Server.Services.Core.DataService)
local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local QuestConfigs = require(ReplicatedStorage.Shared.Configs.QuestConfigs)
local Signals = require(ServerScriptService.Server.Data.Signals)

local log = Logger.new(script.Name)

local QuestTracker = {}

export type QuestTracker = typeof(QuestTracker) & {}

function QuestTracker.start(self: QuestTracker)
	Signals.Quest.Progress:Connect(function(player, target, amount)
		self:addProgress(player, target, amount)
	end)

	Signals.Quest.ProgressMany:Connect(function(players, target, amount)
		for _, player in ipairs(players) do
			self:addProgress(player, target, amount)
		end
	end)
end

function QuestTracker.addProgress(_: QuestTracker, player: Player, target: string, amount: number)
	local profile = DataService:waitProfile(player)
	local quests = profile and profile.Data.Quests
	if not quests then
		return
	end

	for pool, container in pairs(quests) do
		if type(container) ~= "table" then
			quests[pool] = nil
			log:warn(`Not a table value [{type(container)}]: "{container}" was CLEARED`)
			continue
		end

		for _, active in ipairs(container.Active) do
			local config = QuestConfigs[active.Id]
			if config and config.Target == target and not active.Completed then
				active.Progress = math.clamp(active.Progress + amount, 0, config.Required)
				Signals.Quest.Progressed:Fire(player, pool, active.Id, active.Progress)

				if active.Progress >= config.Required then
					active.Completed = true
					Signals.Quest.Completed:Fire(player, pool, active.Id)
				end
			end
		end
	end
end

return QuestTracker :: QuestTracker
