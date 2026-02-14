local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local CraftReceipts = require(ReplicatedStorage.Shared.Configs.CraftReceipts)
local ResourceCounter = require(StarterPlayer.StarterPlayerScripts.Client.UI.Elements.ResourceCounter)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)
local UFOCraftService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Domains.UFO.UFOCraftService)
local UFOUtils = require(ReplicatedStorage.Shared.Utils.UFOUtils)

local AR = {}
AR.__index = AR

type ReceiptState = UFOUtils.ReceiptState

type ReceiptConfig = CraftReceipts.ReceiptConfig

type ResourceCounter = ResourceCounter.RS

export type AR = typeof(AR) & {
	_resourceCounters: { [string]: ResourceCounter },

	frame: Frame,
	name: TextLabel,
	description: TextLabel,
	icon: ImageLabel,
	counter: TextLabel,
	locked: TextLabel,
	soldout: TextLabel,
	resourceCounters: CanvasGroup,
	craftButton: ImageButton,
}

--/ /-----------------------------------------------/ /--

local function setTextVisibility(label: TextLabel, enabled: boolean, text: string?)
	if enabled and text ~= nil then
		label.Text = text
	end

	Tween.tweenText(label, { TextTransparency = enabled and 0 or 1 })
end

local function setImageVisibility(label: ImageLabel, enabled: boolean, imageId: string?)
	if enabled and imageId ~= nil then
		label.Image = imageId
	end

	Tween.tween(label, { ImageTransparency = enabled and 0 or 1 })
end

local function setCanvasVisibility(canvas: CanvasGroup, enabled: boolean)
	-- if ZIndex type will "Global", then comment bottom line
	-- Tween.tween(canvas, { GroupTransparency = enabled and 0 or 1 })
	canvas.Visible = enabled
end

--/ /-----------------------------------------------/ /--

local function abs(num: number?): number
	return num or 0
end

--/ /-----------------------------------------------/ /--

function AR.new(frame: Frame): AR
	local self = setmetatable({}, AR)
	self._resourceCounters = {}

	self.frame = frame
	self.name = self.frame:FindFirstChild("Name", true)
	self.description = self.frame:FindFirstChild("Description", true)
	self.icon = self.frame:FindFirstChild("Icon", true)
	self.counter = self.frame:FindFirstChild("Counter", true)
	self.locked = self.frame:FindFirstChild("Locked", true)
	self.soldout = self.frame:FindFirstChild("Soldout", true)
	self.resourceCounters = self.frame:FindFirstChild("ResourceCounters", true)
	self.craftButton = self.frame:FindFirstChild("CraftButton", true) :: ImageButton
	return self :: AR
end

function AR.configure(self: AR)
	self.craftButton.Activated:Connect(function()
		UFOCraftService:tryCraft()
	end)
end

--/ /-----------------------------------------------/ /--

function AR.updateState(self: AR, receiptId: string?, state: ReceiptState?)
	local config = receiptId and CraftReceipts[receiptId]
	self:_updateAboutInfo(config, state)
	self:_updateResourceCounters(config, state)
	self:_updateCraftButton(state)
end

function AR._updateAboutInfo(self: AR, config: ReceiptConfig?, state: ReceiptState?)
	local visible = config ~= nil and state ~= nil
	local locked = state and not state.IsUnlocked or true
	local soldout = (config and state) and (abs(state.CraftedCount) >= abs(config.CraftLimit)) or false

	setImageVisibility(self.icon, visible, config and config.Image)
	setTextVisibility(self.name, visible, config and config.Name)
	setTextVisibility(self.description, visible, config and config.Description)
	setTextVisibility(self.locked, locked)
	setTextVisibility(self.soldout, soldout)
	setCanvasVisibility(self.resourceCounters, visible)
end

function AR._updateResourceCounters(self: AR, config: ReceiptConfig, state: ReceiptState?)
	if not config or not state then
		for _, counter in pairs(self._resourceCounters) do
			counter:destroy()
		end

		table.clear(self._resourceCounters)
		return
	end

	local counters = self._resourceCounters
	for name, value in pairs(config.Resources) do
		local counter = counters[name] or ResourceCounter.new(name)
		if not counters[name] then
			counter:configure()
			counter:setParent(self.resourceCounters)
			counters[name] = counter
		end

		counter:setCount(value)
		counter:setEnough(state.HasRequiredResources[name])
	end

	for name, counter in pairs(counters) do
		if config.Resources[name] == nil then
			counter:destroy()
			counters[name] = nil
		end
	end
end

function AR._updateCraftButton(self: AR, state: ReceiptState?)
	local enabled = state and state.IsCraftable or false
	self:_toggleCraftButton(enabled)
end

--/ /-----------------------------------------------/ /--

function AR._toggleCraftButton(self: AR, enabled: boolean)
	local transp = enabled and 0 or 1
	self.craftButton.Active = enabled

	local label = self.craftButton:FindFirstChildOfClass("TextLabel")
	if label then
		Tween.tweenText(label, { TextTransparency = transp })
	end

	local uistroke = self.craftButton:FindFirstChildOfClass("UIStroke")
	if uistroke then
		Tween.tween(uistroke, { Transparency = transp })
	end

	Tween.tween(self.craftButton, { BackgroundTransparency = transp })
end

return table.freeze(AR) :: AR
