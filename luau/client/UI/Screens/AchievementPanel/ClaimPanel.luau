local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local AchievementConfigs = require(ReplicatedStorage.Shared.Configs.AchievementConfigs)
local AchievementService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Gameplay.AchievementService)
local AchievementUtils = require(ReplicatedStorage.Shared.Utils.AchievementUtils)
local Colorator = require(ReplicatedStorage.Shared.Modules.Colorator)
local RewardSlot = require(StarterPlayer.StarterPlayerScripts.Client.UI.Elements.RewardSlot)
local RewardUtils = require(ReplicatedStorage.Shared.Utils.RewardUtils)

local ClaimPanel = {}

type RewardData = RewardUtils.RewardData

type AchievementData = AchievementUtils.AchievementData

export type ClaimPanel = typeof(ClaimPanel) & {}

--/ /-----------------------------------------------/ /--

local function clearRewards(frame: Frame)
	for _, reward in ipairs(frame:GetChildren()) do
		if reward:IsA("GuiObject") then
			reward:Destroy()
		end
	end
end

local function fillRewards(frame: Frame, rewards: { RewardData })
	for _, reward in ipairs(rewards) do
		local slot = RewardSlot.new()
		slot:configure(reward)
		slot:setParent(frame)
	end
end

--/ /-----------------------------------------------/ /--

function ClaimPanel.setup(panel: Frame)
	local claim = panel:FindFirstChild("ClaimButton", true) :: GuiButton
	claim.Activated:Connect(function()
		AchievementService:tryClaimSelected()
	end)
end

function ClaimPanel.show(panel: Frame)
	panel.Visible = true
end

function ClaimPanel.hide(panel: Frame)
	panel.Visible = false
end

function ClaimPanel.configure(panel: Frame, data: AchievementData)
	local config = AchievementConfigs[data.Id]
	if not config then
		return
	end

	local claim = panel:FindFirstChild("ClaimButton", true) :: GuiButton
	local claimDisabled = claim:FindFirstChild("Disabled", true) :: Frame
	local claimed = panel:FindFirstChild("Claimed", true) :: TextLabel

	local title = panel:FindFirstChild("Title", true) :: TextLabel
	local difficulty = panel:FindFirstChild("Difficulty", true) :: TextLabel

	claim.Interactable = data.Completed
	claim.Visible = not data.Claimed
	claimDisabled.Visible = not data.Completed
	claimed.Visible = data.Claimed

	title.Text = `{config.Title}`
	difficulty.Text = `{config.Difficulty}`

	Colorator.applyTaggedGradient(difficulty, config.Difficulty)
	ClaimPanel._configureRewards(panel, config.Rewards)
end

function ClaimPanel._configureRewards(panel: Frame, rewards: { RewardData })
	local frame = panel:FindFirstChild("Rewards", true) :: Frame
	if frame then
		clearRewards(frame)
		fillRewards(frame, rewards)
	end
end

return table.freeze(ClaimPanel) :: ClaimPanel
