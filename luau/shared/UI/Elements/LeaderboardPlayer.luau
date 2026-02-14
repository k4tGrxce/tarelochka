local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseElement = require(ReplicatedStorage.Shared.UI.Elements.BaseElement)
local Formatting = require(ReplicatedStorage.Shared.Packages.Formatting)

local LeaderboardPlayer = setmetatable({}, BaseElement)
LeaderboardPlayer.__index = LeaderboardPlayer

export type LeaderboardPlayer = BaseElement.BaseElement<Frame> & typeof(LeaderboardPlayer) & {
	playerName: TextLabel,
	playerRank: TextLabel,
	playerValue: TextLabel,
	playerHeadShot: ImageLabel,
	playerAvatars: { ImageLabel },
}

local DEFAULT_BACKGROUND_COLOR = Color3.fromRGB(50, 50, 50)
local RANK_BACKGROUND_COLOR = {
	[1] = Color3.fromRGB(200, 130, 50),
	[2] = Color3.fromRGB(130, 130, 130),
	[3] = Color3.fromRGB(115, 90, 50),
}

--/ /-----------------------------------------------/ /--

local function getPlayerAvatars(inst: Instance): { ImageLabel }
	local avatars = {}
	for _, child in ipairs(inst:GetChildren()) do
		if child.Name == "PlayerAvatar" and child:IsA("ImageLabel") then
			table.insert(avatars, child)
		end
	end
	return avatars
end

local function getBackgroundColorByRank(rank: number): Color3
	return RANK_BACKGROUND_COLOR[rank] or DEFAULT_BACKGROUND_COLOR
end

--/ /-----------------------------------------------/ /--

function LeaderboardPlayer.new()
	local self = setmetatable({}, LeaderboardPlayer) :: LeaderboardPlayer
	BaseElement.constructor(self, script.Name)
	self.playerName = self.element:FindFirstChild("PlayerName", true)
	self.playerRank = self.element:FindFirstChild("PlayerRank", true)
	self.playerValue = self.element:FindFirstChild("PlayerValue", true)
	self.playerHeadShot = self.element:FindFirstChild("PlayerHeadShot", true)
	self.playerAvatars = getPlayerAvatars(self.element)
	return self
end

function LeaderboardPlayer.configure(
	self: LeaderboardPlayer,
	playerData: {
		playerId: number,
		playerName: number,
		playerRank: number,
		playerValue: number,
	},
	formatData: {
		prefix: string?,
		suffix: string?,
	}?
)
	local id = playerData.playerId
	local rank = playerData.playerRank
	local format = formatData or {}

	self.element.BackgroundColor3 = getBackgroundColorByRank(rank)

	self.playerName.Text = `@{playerData.playerName or "Player"}`
	self.playerRank.Text = `#{rank}`
	self.playerValue.Text = `{format.prefix or ""}{Formatting.commaFormat(playerData.playerValue)}{format.suffix or ""}`
	self.playerHeadShot.Image = `rbxthumb://type=AvatarHeadShot&id={id}&w=420&h=420`

	for _, avatar in ipairs(self.playerAvatars) do
		avatar.Image = `rbxthumb://type=Avatar&id={id}&w=420&h=420`
	end
end

return table.freeze(LeaderboardPlayer) :: LeaderboardPlayer
