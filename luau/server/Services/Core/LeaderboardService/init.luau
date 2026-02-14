local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local DataService = require(script.Parent.DataService)
local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local _Utils = require(script.LeaderboardUtils)

local log = Logger.new(script.Name)

local Stores = {}
task.spawn(function()
	Stores = {
		Donations = _Utils.registerOrdererStore("Donations"),
		DaysLived = _Utils.registerOrdererStore("DaysLived"),
		TotalCatches = _Utils.registerOrdererStore("TotalCatches"),
		ExpensiveCatch = _Utils.registerOrdererStore("ExpensiveCatch"),
	}
end)

local NameCache: { [number]: string } = {}

local LeaderboardService = {}

type PlayerStats = {
	PlayerId: number,
	PlayerName: string,
	Value: number,
}

export type LeaderboardService = typeof(LeaderboardService) & {}

local SYNC_DATA_INTERVAL = 60

--/ /-----------------------------------------------/ /--

local function getPlayerName(userId: number): string
	if NameCache[userId] then
		return NameCache[userId]
	end

	local success, name = pcall(function()
		return game.Players:GetNameFromUserIdAsync(userId)
	end)

	if success and name then
		NameCache[userId] = name
		return name
	else
		return "Unknown"
	end
end

--/ /-----------------------------------------------/ /--

function LeaderboardService.init(self: LeaderboardService)
	DataService.ProfileLoaded:Connect(function(player: Player, profile)
		self:_updatePlayerInStore(player, profile)
	end)
end

function LeaderboardService.start(self: LeaderboardService)
	task.spawn(function()
		while task.wait(SYNC_DATA_INTERVAL) do
			for _, player in ipairs(game.Players:GetPlayers()) do
				local profile = DataService:getProfile(player)
				if profile then
					self:_updatePlayerInStore(player, profile)
				end
			end
		end
	end)
end

--/ /-----------------------------------------------/ /--

function LeaderboardService._updatePlayerInStore(_: LeaderboardService, player: Player, profile)
	local stats = profile.Data.Stats or {}
	for leaderboardType, store in pairs(Stores) do
		local value = stats[leaderboardType]
		if value == nil or not store then
			continue
		end

		local success, err = pcall(function()
			store:SetAsync(player.UserId, value)
		end)

		if not success then
			log:warn(`Leaderboard "{leaderboardType}" update failed: {err}`)
		end
	end
end

--/ /-----------------------------------------------/ /--

function LeaderboardService.getTop(_: LeaderboardService, leaderboardType: string, limit: number?, descending: boolean?): { PlayerStats }
	local store = Stores[leaderboardType]
	if not store then
		if not RunService:IsStudio() then
			log:warn(`Unknown leaderboard type: {leaderboardType}`)
		end
		return {}
	end

	local success, pages = pcall(function()
		return store:GetSortedAsync(descending or false, limit or 10) -- false = от большего к меньшему
	end)

	if not success then
		log:warn(`Failed to get leaderboard "{leaderboardType}" pages: {pages}`)
		return {}
	end

	local top: { PlayerStats } = {}
	for _, entry in ipairs(pages:GetCurrentPage()) do
		local playerId = entry.key
		local value = entry.value

		local playerName = getPlayerName(playerId)

		table.insert(top, {
			PlayerId = playerId,
			PlayerName = playerName,
			Value = value,
		})
	end

	return top
end

return Service(script.Name, LeaderboardService) :: LeaderboardService
