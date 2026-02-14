local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local ArrivingService = require(script.Parent.ArrivingService)
local CurrencyService = require(ServerScriptService.Server.Services.Core.CurrencyService)
local MerchantUtils = require(ReplicatedStorage.Shared.Utils.MerchantUtils)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Randomizer = require(ReplicatedStorage.Shared.Modules.Randomizer)
local SaleableItems = require(ReplicatedStorage.Shared.Data.SaleableItems)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)

local MS = {}

type SaleableItem = MerchantUtils.SaleableItem

export type MS = typeof(MS) & {
	networker: Networker.Server,

	playerBoughts: { [Player]: { [string]: number } },
	saleableItems: { string },
	saleableItemsMap: { [string]: true },
	--exchangableItem: ExchangableItem?,

	playerObservingConn: RBXScriptConnection?,
}

--/ /-----------------------------------------------/ /--

local function chooseRandomSaleableItems(): { string }
	local pool: { [string]: number } = {}
	for questId, cfg in pairs(SaleableItems) do
		pool[questId] = cfg.Chance or 1
	end

	local selected: { string } = {}
	local used: { [string]: true } = {}

	for _ = 1, MerchantUtils.SALEABLE_ITEMS_COUNT do
		local questId = Randomizer.fetchRandom(pool)
		if not questId or used[questId] then
			break
		end

		table.insert(selected, questId)

		used[questId] = true
		pool[questId] = nil
	end

	return selected
end

--/ /-----------------------------------------------/ /--

function MS.init(self: MS)
	self.networker = Networker.Server.new(script.Name, self, {
		{ Handler = self.buy, Debounce = 0.5 },
	})

	self.playerBoughts = {}
	self.saleableItems = {}
	self.saleableItemsMap = {}

	ArrivingService.Arrived:Connect(function()
		self:_onArrived()
	end)
	ArrivingService.Leaved:Connect(function()
		self:_onLeaved()
	end)
end

function MS.start(_: MS) end

--/ /-----------------------------------------------/ /--

function MS.buy(self: MS, player: Player, itemName: string): (boolean, string)
	if not itemName then
		return false, "Internal error."
	end

	local config = SaleableItems[itemName]
	if not config then
		return false, "Current item not exist!"
	end

	local bought = self.playerBoughts[player]
	if not bought then
		bought = {}
		self.playerBoughts[player] = bought
	end

	local timesBought = bought[itemName] or 0
	if timesBought >= config.PerPlayer then
		return false, `You already bought max amount ({config.PerPlayer})!`
	end

	for _, cost in ipairs(config.Cost) do
		local has = CurrencyService:has(player, cost.Currency, cost.Value)
		if not has then
			local current = CurrencyService:get(player, cost.Currency)
			local diff = math.floor(math.max(cost.Value - current, 0))
			return false, `Not enough {diff} {cost.Currency}!`
		end
	end

	--/ /-----------------------------------------------/ /--

	for _, cost in ipairs(config.Cost) do
		CurrencyService:add(player, cost.Currency, -cost.Value)
	end

	bought[itemName] = (bought[itemName] or 0) + 1

	return true, "Successfully purchase!"
end

function MS._clearPlayerBoughts(self: MS)
	self.playerBoughts = {}
end

--/ /-----------------------------------------------/ /--

function MS._refreshSaleableItems(self: MS)
	local items = chooseRandomSaleableItems()
	for _, itemId in ipairs(items) do
		table.insert(self.saleableItems, itemId)
		self.saleableItemsMap[itemId] = true
	end
end

function MS._clearSaleableItems(self: MS)
	self.saleableItems = {}
	self.saleableItemsMap = {}
end

--/ /-----------------------------------------------/ /--

function MS._cancelPlayerObserving(self: MS)
	self.networker:fireAll("onLeaved")

	if self.playerObservingConn then
		self.playerObservingConn:Disconnect()
		self.playerObservingConn = nil
	end
end

function MS._observePlayerWhileActive(self: MS)
	self.networker:fireAll("onArrived")
	self.networker:fireAll("updateSaleableItems", self.saleableItems)

	if self.playerObservingConn then
		return
	end

	self.playerObservingConn = Players.PlayerAdded:Connect(function(p: Player)
		self.networker:fire(p, "updateSaleableItems", self.saleableItems)
	end)
end

--/ /-----------------------------------------------/ /--

function MS._onArrived(self: MS)
	self:_refreshSaleableItems()
	self:_observePlayerWhileActive()
end

function MS._onLeaved(self: MS)
	self:_clearSaleableItems()
	self:_cancelPlayerObserving()
end

return Service(script.Name, MS) :: MS
