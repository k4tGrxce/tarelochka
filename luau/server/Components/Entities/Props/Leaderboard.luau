local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local BaseComponent = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseComponent)
local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)
local ComponentUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ComponentUtils)
local Formatting = require(ReplicatedStorage.Shared.Packages.Formatting)
local LeaderboardPlayer = require(ReplicatedStorage.Shared.UI.Elements.LeaderboardPlayer)
local LeaderboardService = require(ServerScriptService.Server.Services.Core.LeaderboardService)
local Leaderboards = require(ServerScriptService.Server.Data.Leaderboards)
local Logger = require(ReplicatedStorage.Shared.Packages.Logger)

local log = Logger.new(script.Name)

local Leaderboard = setmetatable({}, BaseComponent)
Leaderboard.__index = Leaderboard

export type Leaderboard = typeof(Leaderboard) & ComponentUtils.Component<{
	LeaderboardType: string,
}, Model> & {
	leaderboardConfig: Leaderboards.LeaderboardConfig,
	leaderboardRows: { LeaderboardPlayer.LeaderboardPlayer },
	refreshTask: thread?,
	refreshingIn: TextLabel,
}

local REFRESH_INTERVAL = 30

function Leaderboard.new(inst: Instance): Leaderboard
	local self = setmetatable({}, Leaderboard) :: Leaderboard
	BaseComponent.constructor(self, inst)

	self.refreshTask = nil
	self.leaderboardRows = {}
	self.leaderboardConfig = Leaderboards[self.attributes.LeaderboardType]
	if not self.leaderboardConfig then
		log:warn(`Missing leaderboard config for "{self.attributes.LeaderboardType}"!`)
		self.leaderboardConfig = {}
	end

	self.refreshingIn = self.instance:FindFirstChild("RefreshingIn", true)
	return self
end

function Leaderboard.onStart(self: Leaderboard)
	local surfaceGui = self.instance:FindFirstChildWhichIsA("SurfaceGui", true)
	if not surfaceGui then
		return
	end

	local scrollingFrame = surfaceGui:FindFirstChildWhichIsA("ScrollingFrame", true)
	if not scrollingFrame then
		return
	end

	for order = 1, self.leaderboardConfig.Limit do
		local row = LeaderboardPlayer.new()
		row:setVisible(false)
		row:setLayoutOrder(order)
		row:setParent(scrollingFrame)
		table.insert(self.leaderboardRows, row)
	end

	self:refresh()
end

--/ /-----------------------------------------------/ /--

function Leaderboard.refresh(self: Leaderboard)
	local players = LeaderboardService:getTop(self.attributes.LeaderboardType, self.leaderboardConfig.Limit, self.leaderboardConfig.Descending)

	self:updateRows(players)
	self:scheduleRefresh()
end

function Leaderboard.scheduleRefresh(self: Leaderboard)
	if self.refreshTask then
		return
	end

	local remaining = REFRESH_INTERVAL

	self.refreshTask = task.spawn(function()
		while remaining > 0 do
			if remaining <= 0 then
				break
			end

			self:updateRefreshingIn(remaining)
			task.wait(1)
			remaining -= 1
		end

		self.refreshTask = nil
		self:refresh()
	end)
end

--/ /-----------------------------------------------/ /--

function Leaderboard.updateRefreshingIn(self: Leaderboard, seconds: number)
	if seconds <= 0 then
		self.refreshingIn.Text = "Refreshing..."
	else
		self.refreshingIn.Text = `Refreshing in {Formatting.toRemainingTime(seconds)}`
	end
end

function Leaderboard.updateRows(self: Leaderboard, players)
	local rows = self.leaderboardRows
	if not players then
		for _, row in ipairs(rows) do
			row:setVisible(false)
		end
		return
	end

	for rank, data in ipairs(players) do
		local row = rows[rank]
		if not row then
			break
		end

		row:configure({
			playerId = data.PlayerId,
			playerName = data.PlayerName,
			playerRank = rank,
			playerValue = data.Value,
		}, {
			prefix = self.leaderboardConfig.Prefix,
			suffix = self.leaderboardConfig.Suffix,
		})
		row:setVisible(true)
	end
end

return Component(script.Name, Leaderboard, { ancestorWhiteList = { workspace.Game } })
