local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CurrencyService = require(script.Parent.CurrencyService)
local LootService = require(script.Parent.LootService)
local Math = require(ReplicatedStorage.Shared.Modules.Math)
local RewardUtils = require(ReplicatedStorage.Shared.Utils.RewardUtils)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)

local RewardService = {}

type RewardData = RewardUtils.RewardData

export type RewardService = typeof(RewardService) & {}

function RewardService.award(_: RewardService, player: Player, rewards: { RewardData })
	for _, reward in ipairs(rewards) do
		if reward.Type == "Currency" then
			CurrencyService:add(player, reward.Name, reward.Amount)
		elseif reward.Type == "Item" then
			local char = player.Character or player.CharacterAdded:Wait()
			local cframe = Math.getForwardCFrame(char)
			LootService:spawn(reward.Name, cframe)
		end
	end
end

return Service(script.Name, RewardService) :: RewardService
