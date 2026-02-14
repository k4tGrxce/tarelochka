local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataService = require(script.Parent.DataService)
local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local ReceiptHandlers = require(script.ReceiptHandlers)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)

local log = Logger.new(script.Name)

local PHS = {}

export type PHS = typeof(PHS) & {}

function PHS.init(_: PHS)
	MarketplaceService.ProcessReceipt = function(receipt)
		local handler = ReceiptHandlers[receipt.ProductId]
		if not handler then
			log:warn(`Handler for product of '{receipt.ProductId}' id not found!`)
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end

		local player = Players:GetPlayerByUserId(receipt.PlayerId)
		if not player then
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end

		local success = handler(player, receipt)
		if not success then
			log:warn(`Status of purchase by '{receipt.ProductId}' id - invalid!`)
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end

		local spent = receipt.CurrencySpent or 0
		DataService:add(player, "Stats.Donations", spent)

		log:info(`Status of purchase by '{receipt.ProductId}' id - successfully!`)
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
end

return Service(script.Name, PHS) :: PHS
