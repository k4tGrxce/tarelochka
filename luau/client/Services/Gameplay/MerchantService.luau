local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local MerchantUtils = require(ReplicatedStorage.Shared.Utils.MerchantUtils)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)

local MS = {}

type SaleableItem = MerchantUtils.SaleableItem

export type MS = typeof(MS) & {
	networker: Networker.Client,
	boughts: { [string]: number },
	saleableItems: { [string]: SaleableItem },
}

function MS.init(self: MS)
	self.networker = Networker.Client.new(script.Name, self, {
		{ Handler = self.updateSaleableItems },
		{ Handler = self.onLeaved },
		{ Handler = self.onArrived },
	})
	self.boughts = {}
	self.saleableItems = {}
end

--/ /-----------------------------------------------/ /--

function MS.buy(self: MS, itemId: string)
	local ok, message = self.networker:fetch("buy", itemId)
	if not ok then
		Signals.Alert.ErrorMessage:Fire(message)
		return
	end

	Signals.Alert.SuccessMessage:Fire(message)
end

function MS.updateSaleableItems(_: MS, saleableItems: { string })
	Signals.Merchant.SalebleItemsUpdated:Fire(saleableItems)
end

function MS.onArrived(_: MS)
	Signals.Alert.WarningMessage:Fire("Merchant arrived to forest!")
end

function MS.onLeaved(self: MS)
	self.boughts = {}
	self.saleableItems = {}
	Signals.Alert.WarningMessage:Fire("Merchant leaved!")
end

return Service(script.Name, MS) :: MS
