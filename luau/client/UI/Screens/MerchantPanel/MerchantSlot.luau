local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local BaseElement = require(ReplicatedStorage.Shared.UI.Elements.BaseElement)
local Colorator = require(ReplicatedStorage.Shared.Modules.Colorator)
local CurrencyCounter = require(StarterPlayer.StarterPlayerScripts.Client.UI.Elements.CurrencyCounter)
local CurrencyService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Core.CurrencyService)
local Items = require(ReplicatedStorage.Shared.Configs.Items)
local MerchantService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Gameplay.MerchantService)
local MerchantUtils = require(ReplicatedStorage.Shared.Utils.MerchantUtils)
local RarityIndex = require(ReplicatedStorage.Shared.Enums.RarityIndex)
local SaleableItems = require(ReplicatedStorage.Shared.Data.SaleableItems)
local Templater = require(ReplicatedStorage.Shared.Packages.Templater)
local Viewporter = require(ReplicatedStorage.Shared.Modules.Viewporter)

local templater = Templater.new(ReplicatedStorage.Assets.Items, true)

local MS = setmetatable({}, BaseElement)
MS.__index = MS

type ItemConfig = Items.ItemConfig

type CurrencyService = CurrencyService.CS

export type MS = BaseElement.BaseElement<Frame> & typeof(MS) & {
	_itemId: string,
	_config: MerchantUtils.SaleableItem,
	_itemConfig: ItemConfig,
	_costCounters: { CurrencyService },

	header: TextLabel,
	viewport: ViewportFrame,
	icon: ImageLabel,
	iconStroke: UIStroke,
	stockCounter: TextLabel,
	cost: TextLabel,
	buy: GuiButton,
}

function MS.new()
	local self = setmetatable({}, MS) :: MS
	BaseElement.constructor(self, script.Name)
	self._costCounters = {}
	self.header = self.element:FindFirstChild("Header", true)
	self.viewport = self.element:FindFirstChild("Viewport", true)
	self.icon = self.element:FindFirstChild("Icon", true)
	self.iconStroke = self.element:FindFirstChild("IconUIStroke", true)
	self.stockCounter = self.element:FindFirstChild("StockCounter", true)
	self.cost = self.element:FindFirstChild("Cost", true)
	self.buy = self.element:FindFirstChild("Buy", true)
	return self
end

function MS.configure(self: MS, itemId: string)
	self.scope:add(self.buy.Activated:Connect(function()
		self:_onBuyActivated()
	end))

	self._itemId = itemId
	self._config = SaleableItems[itemId]
	if self._config then
		self.stockCounter.Text = `x{self._config.PerPlayer} Stock`
	end

	self._itemConfig = Items[itemId]
	if self._itemConfig then
		self.header.Text = `{self._itemConfig.Title}`
		self.element.LayoutOrder = RarityIndex[self._itemConfig.Rarity] or 1
	end

	self:_configureIcon()
	self:_configureGradients()
	self:_configureCost()
end

function MS._configureIcon(self: MS)
	local hasImage = self._itemConfig.Image ~= nil
	if hasImage then
		self.icon.Image = self._itemConfig.Image
	end

	local model = templater:clone(self._itemId)
	if model and not hasImage then
		Viewporter.positionModel(self.viewport, model)
	end

	self.icon.Visible = hasImage
	self.viewport.Visible = not hasImage
end

function MS._configureGradients(self: MS)
	Colorator.applyTaggedGradient(self.element, self._itemConfig.Rarity)
	Colorator.applyTaggedGradient(self.iconStroke, self._itemConfig.Rarity)
end

function MS._configureCost(self: MS)
	for _, cost in ipairs(self._config.Cost) do
		local cc = CurrencyCounter.new()
		cc:configure(cost.Currency, cost.Value)
		cc:setParent(self.cost)
		table.insert(self._costCounters, cc)
	end
end

--/ /-----------------------------------------------/ /--

function MS.destroy(self: MS)
	for _, cc in ipairs(self._costCounters) do
		cc:destroy()
	end
	table.clear(self._costCounters)
end

--/ /-----------------------------------------------/ /--

function MS._onBuyActivated(self: MS)
	MerchantService:buy(self._itemId)
end

return table.freeze(MS) :: MS
