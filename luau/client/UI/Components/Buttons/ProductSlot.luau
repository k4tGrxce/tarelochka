local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseComponent = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseComponent)
local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)
local ComponentUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ComponentUtils)
local Formatting = require(ReplicatedStorage.Shared.Packages.Formatting)
local ProductConfigs = require(ReplicatedStorage.Shared.Configs.ProductConfigs)
local ProductService = require(ReplicatedStorage.Shared.Services.Core.ProductService)

local PS = setmetatable({}, BaseComponent)
PS.__index = PS

type ProductConfig = ProductConfigs.ProductConfig

type GamepassInfo = ProductService.GamepassInfo

type ProductInfo = ProductService.ProductInfo

export type PS = typeof(PS) & ComponentUtils.Component<{}, GuiButton> & {
	_productConfig: ProductConfig,
	_productInfo: GamepassInfo & ProductInfo,

	title: TextLabel,
	cost: TextLabel,
	oldCost: TextLabel?,
	amount: TextLabel?,
	features: Frame?,
}

function PS.new(inst: Instance): PS
	local self = setmetatable({}, PS) :: PS
	BaseComponent.constructor(self, inst)
	self.title = self.instance:FindFirstChild("Title", true)
	self.cost = self.instance:FindFirstChild("Cost", true)
	self.oldCost = self.instance:FindFirstChild("OldCost", true)
	self.amount = self.instance:FindFirstChild("Amount", true)
	self.features = self.instance:FindFirstChild("Features", true)
	return self
end

function PS.onStart(self: PS)
	local productId = tonumber(self.instance.Name) :: number
	local productType = self.instance:GetAttribute("ProductType") or Enum.InfoType.Product
	self._productConfig = ProductConfigs[productId] or {} :: typeof(self._productConfig)
	self._productInfo = ProductService:getProductInfo(productId, productType) or {} :: typeof(self._productInfo)

	self.title.Text = `{self._productConfig.Title or "Loading.."}`

	if self.amount then
		self.amount.Text = `x{Formatting.abbreviate(self._productConfig.Amount or 0)}`
		self.amount.Visible = self._productConfig.Amount ~= nil
	end

	local cost = self._productInfo.PriceInRobux or 0
	if self.cost then
		self.cost.Text = `{Formatting.commaFormat(cost)}R$`
	end

	if self.oldCost then
		local oldCost = cost * 1.5
		self.oldCost.Text = `{Formatting.commaFormat(oldCost)}R$`
	end

	if self.features then
		local template = self.features:FindFirstChildOfClass("TextLabel")
		local features = self._productConfig.Features or {}

		for order, feature in ipairs(features) do
			local f = template:Clone()
			f.Text = `{feature}`
			f.LayoutOrder = order
			f.Parent = self.features
		end

		template:Destroy()
	end

	self:connect(self.instance.Activated:Connect(function()
		ProductService:promptPurchase(productId, productType)
	end))
end

return Component(script.Name, PS, { ancestorWhiteList = { workspace.Game, Players.LocalPlayer } })
