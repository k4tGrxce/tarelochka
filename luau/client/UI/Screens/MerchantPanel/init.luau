local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local BasePanel = require(StarterPlayer.StarterPlayerScripts.Client.UI.Screens.Base.BasePanel)
local Formatting = require(ReplicatedStorage.Shared.Packages.Formatting)
local MerchantSlot = require(script.MerchantSlot)
local SaleableItems = require(ReplicatedStorage.Shared.Data.SaleableItems)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)

local MP = setmetatable({}, BasePanel)

export type MP = typeof(MP) & BasePanel.BasePanel & {
	_slots: { [string]: MerchantSlot.MS },
	timer: TextLabel,
	itemsContainer: ScrollingFrame,
}

function MP.init(self: MP)
	BasePanel.constructor(self, script.Name)
	self._slots = {}
	self.timer = self.gui:FindFirstChild("Timer", true)
	self.itemsContainer = self.gui:FindFirstChild("Items", true)
end

function MP.start(self: MP)
	Signals.Merchant.SalebleItemsUpdated:Connect(function(items)
		self:_updateSlots(items)
	end)

	Signals.Merchant.RemainingTimeChanged:Connect(function(seconds)
		self:updateTimer(seconds)
	end)
end

--/ /-----------------------------------------------/ /--

function MP.updateTimer(self: MP, seconds: number)
	self.timer.Text = Formatting.toRemainingTime(seconds)
end

function MP._updateSlots(self: MP, items: { string })
	self:clearSlots()

	for _, itemId in ipairs(items) do
		self:_createSlot(itemId)
	end
end

function MP._createSlot(self: MP, itemId: string)
	local config = SaleableItems[itemId]
	if not config then
		return
	end

	local slot = MerchantSlot.new()
	slot:configure(itemId)
	slot:setParent(self.itemsContainer)

	local existing = self._slots
	existing[itemId] = slot
end

function MP.clearSlots(self: MP)
	for _, slot in pairs(self._slots) do
		slot:destroy()
	end
	table.clear(self._slots)
end

return MP :: MP
