local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)

local isServer, isClient = RunService:IsServer(), RunService:IsClient()

local cachedProductsInfo: { [number]: GamepassInfo & ProductInfo } = {}

local ProductService = {}
ProductService.OnPlayerBuyProduct = Signal.new() :: Signal.Signal<>

export type ProductInfo = {
	AssetId: number,
	AssetTypeId: number,
	Name: string,
	Description: string,
	PriceInRobux: number,
	PriceInTickets: number?,
	IsForSale: boolean,
	ProductId: number?,
	IconImageAssetId: number,
	Creator: {
		Id: number,
		Name: string,
		CreatorType: Enum.CreatorType,
	},
}

export type GamepassInfo = {
	AssetId: number,
	AssetTypeId: number,
	Description: string,
	IconImageAssetId: number,
	IsForSale: boolean,
	IsLimited: boolean,
	IsLimitedUnique: boolean,
	IsNew: boolean,
	IsPublicDomain: boolean,
	MinimumMembershipLevel: number,
	Name: string,
	PriceInRobux: number,
	ProductId: number,
	ProductType: string,
	Sales: number,
	TargetId: number,
	Updated: string,
	Created: string,
	Creator: {
		Id: number,
		Name: string,
		Type: string,
	},
}

export type ProductService = typeof(ProductService) & {
	networker: Networker.Server | Networker.Client,
}

--/ /-----------------------------------------------/ /--

function ProductService.init(self: ProductService)
	if isServer then
		self.networker = Networker.Server.new(script.Name, self, {
			{ Handler = self._fetchProductInfo },
		})
	else
		self.networker = Networker.Client.new(script.Name, self)
	end
end

--/ /-----------------------------------------------/ /--

function ProductService.promptPurchase(_: ProductService, productId: number, productType: Enum.InfoType)
	if RunService:IsServer() then
		return
	end

	if productType == Enum.InfoType.Product then
		MarketplaceService:PromptProductPurchase(Players.LocalPlayer, productId)
	elseif productType == Enum.InfoType.GamePass then
		MarketplaceService:PromptGamePassPurchase(Players.LocalPlayer, productId)
	end
end

function ProductService.getProductInfo(self: ProductService, productId: number, infoType: Enum.InfoType): (GamepassInfo & ProductInfo)?
	if cachedProductsInfo[productId] then
		return cachedProductsInfo[productId]
	end

	if isClient then
		local productInfo: ProductInfo & GamepassInfo = self.networker:fetch("_fetchProductInfo", productId, infoType)
		if not productInfo then
			return nil
		end

		cachedProductsInfo[productId] = productInfo
		return productInfo
	end

	local success, productInfo = pcall(function()
		return MarketplaceService:GetProductInfo(productId, infoType) :: GamepassInfo & ProductInfo
	end)

	if success then
		cachedProductsInfo[productId] = productInfo
		return productInfo
	end

	return nil
end

--/ /-----------------------------------------------/ /--

function ProductService._fetchProductInfo(self: ProductService, _: Player, productId: number, infoType: Enum.InfoType): (GamepassInfo & ProductInfo)?
	return self:getProductInfo(productId, infoType)
end

return Service(script.Name, ProductService) :: ProductService
