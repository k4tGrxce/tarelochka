local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseElement = require(ReplicatedStorage.Shared.UI.Elements.BaseElement)
local Colorator = require(ReplicatedStorage.Shared.Modules.Colorator)
local CurrencyConfigs = require(ReplicatedStorage.Shared.Configs.CurrencyConfigs)
local Formatting = require(ReplicatedStorage.Shared.Packages.Formatting)
local Items = require(ReplicatedStorage.Shared.Configs.Items)
local Rarities = require(ReplicatedStorage.Shared.Enums.Rarities)

local RS = setmetatable({}, BaseElement)
RS.__index = RS

type RewardConfig = {
	Type: "Currency" | "Item",
	Name: string,
	Amount: number,
}

export type RS = typeof(RS) & BaseElement.BaseElement<Frame> & {
	icon: ImageLabel,
	_shadow: ImageLabel,
	counter: TextLabel,
}

function RS.new(): RS
	local self = setmetatable({}, RS) :: RS
	BaseElement.constructor(self, script.Name)

	self.icon = self.element:FindFirstChild("Icon", true)
	self._shadow = self.icon:FindFirstChild("Shadow", true)
	self.counter = self.element:FindFirstChild("Counter", true)

	return self
end

function RS.configure(self: RS, config: RewardConfig)
	local isCurrency = config.Type == "Currency"
	local image = isCurrency and CurrencyConfigs[config.Name].Image or "" -- item image [Items[name].Image]
	self.icon.Image = image
	self._shadow.Image = self.icon.Image

	self.counter.Text = `{Formatting.abbreviate(config.Amount)}`

	local rarity = isCurrency and Rarities.Common or Items[config.Name].Rarity -- item rarity [Items[name].Rarity]
	Colorator.applyTaggedGradient(self.element, rarity)
end

return RS :: RS
