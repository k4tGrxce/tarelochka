local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseComponent = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseComponent)
local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)
local ComponentUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ComponentUtils)
local ProductConfigs = require(ReplicatedStorage.Shared.Configs.ProductConfigs)
local ProductService = require(ReplicatedStorage.Shared.Services.Core.ProductService)

local PB = setmetatable({}, BaseComponent)
PB.__index = PB

type ProductConfig = ProductConfigs.ProductConfig

type GamepassInfo = ProductService.GamepassInfo

type ProductInfo = ProductService.ProductInfo

export type PB = typeof(PB) & ComponentUtils.Component<{}, GuiButton> & {
	_productConfig: ProductConfig,
	_productInfo: GamepassInfo & ProductInfo,
}

function PB.new(inst: Instance): PB
	local self = setmetatable({}, PB) :: PB
	BaseComponent.constructor(self, inst)
	return self
end

function PB.onStart(self: PB)
	local productId = tonumber(self.instance.Name) :: number
	local productType = self.instance:GetAttribute("ProductType") or Enum.InfoType.Product
	self._productConfig = ProductConfigs[productId] or {} :: typeof(self._productConfig)
	self._productInfo = ProductService:getProductInfo(productId, productType) or {} :: typeof(self._productInfo)

	self:connect(self.instance.Activated:Connect(function()
		ProductService:promptPurchase(productId, productType)
	end))
end

return Component(script.Name, PB, { ancestorWhiteList = { workspace.Game, Players.LocalPlayer } })
