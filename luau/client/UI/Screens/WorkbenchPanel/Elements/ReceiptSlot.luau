local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local BaseElement = require(ReplicatedStorage.Shared.UI.Elements.BaseElement)
local CraftReceipts = require(ReplicatedStorage.Shared.Configs.CraftReceipts)
local ResourceCounter = require(StarterPlayer.StarterPlayerScripts.Client.UI.Elements.ResourceCounter)
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)
local UFOReceiptService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Domains.UFO.UFOReceiptService)
local UFOUtils = require(ReplicatedStorage.Shared.Utils.UFOUtils)

local RS = setmetatable({}, BaseElement)
RS.__index = RS

type ReceiptState = UFOUtils.ReceiptState

export type RS = typeof(RS) & BaseElement.BaseElement<GuiButton> & {
	_receiptId: string,
	_receiptConfig: CraftReceipts.ReceiptConfig,
	_receiptSelected: boolean,
	_resourceCounters: { [string]: ResourceCounter.RS },

	name: TextLabel,
	icon: ImageLabel,
	shadow: ImageLabel,
	counter: TextLabel,
	locked: TextLabel,
	soldout: TextLabel,
	crafted: TextLabel,
	resourceCounters: CanvasGroup,
	requirements: CanvasGroup,
	requirementList: TextLabel,
	uistroke: UIStroke,

	SelectedChanged: Signal.Signal<>,
}

local SELECTED_THICKNESS = 2
local DEFAULT_STROKE_COLOR = Color3.fromRGB(255, 255, 255)
local SPECIFIC_STROKE_COLOR = Color3.fromRGB(255, 208, 0)
local SPECIFIC_BACKGROUND_COLOR = Color3.fromRGB(160, 135, 0)

--/ /-----------------------------------------------/ /--

local function buildRequirementsList(hasRequiredCrafts: { [string]: boolean }): string
	local list = `Required:`
	for receiptId, has in pairs(hasRequiredCrafts) do
		if has then
			continue
		end

		local config = CraftReceipts[receiptId]
		list = `{list} {config and config.Name or receiptId}`
	end
	return list
end

--/ /-----------------------------------------------/ /--

function RS.new(receiptId: string): RS
	local self = setmetatable({}, RS) :: RS
	BaseElement.constructor(self, script.Name)
	self._receiptId = receiptId
	self._receiptConfig = CraftReceipts[receiptId]
	self._receiptSelected = false
	self._resourceCounters = {}

	self.name = self:get("Name")
	self.icon = self:get("Icon")
	self.shadow = self:get("Shadow")
	self.counter = self:get("Counter")
	self.locked = self:get("Locked")
	self.soldout = self:get("Soldout")
	self.crafted = self:get("Crafted")
	self.resourceCounters = self:get("ResourceCounters")
	self.requirements = self:get("Requirements")
	self.requirementList = self:get("RequirementList")
	self.uistroke = self.element:FindFirstChildOfClass("UIStroke")

	self.SelectedChanged = Signal.new()
	return self
end

function RS.configure(self: RS)
	if not self._receiptConfig then
		warn(`[{script.Name}] Missing receipt config of "{self._receiptId or "nil"}" craft!`)
		return
	end

	self.scope:add(self.element.Activated:Connect(function()
		if self._receiptSelected then
			self:deselect()
		else
			self:select()
		end

		UFOReceiptService:selectReceipt(self._receiptSelected and self._receiptId or nil)
	end))

	self:_configureLayout()
	self:_configureResourceCounters()
end

function RS._configureLayout(self: RS)
	local config = self._receiptConfig
	self.name.Text = `{config.Name}`

	self.icon.Image = `{config.Image}`
	self.shadow.Image = `{config.Image}`

	self.counter.Text = `{config.CraftLimit or "∞"}`
	self.counter.Visible = (config.CraftLimit or 0) > 1

	self.element.BackgroundColor3 = config.Specific and SPECIFIC_BACKGROUND_COLOR or self.element.BackgroundColor3
	self.uistroke.Color = config.Specific and SPECIFIC_STROKE_COLOR or DEFAULT_STROKE_COLOR
	self.uistroke.Thickness = 0

	self.locked.Visible = false
	self.soldout.Visible = false
	self.crafted.Visible = false
end

function RS._configureResourceCounters(self: RS)
	local counters = self._resourceCounters
	for name, value in pairs(self._receiptConfig.Resources) do
		if counters[name] ~= nil then
			continue
		end

		local c = ResourceCounter.new(name)
		c:configure()
		c:setCount(value)
		c:setParent(self.resourceCounters)
		counters[name] = c
	end
end

--/ /-----------------------------------------------/ /--

function RS.updateState(self: RS, state: ReceiptState)
	self:_updateUnlocked(state)
	self:_updateCrafted(state)
	self:_updateResourceCounters(state)
end

function RS._updateUnlocked(self: RS, state: ReceiptState)
	local unlocked = state.IsUnlocked
	local requirementsList = buildRequirementsList(state.HasRequiredCrafts)

	self.element.Interactable = unlocked
	self.requirements.Visible = not unlocked
	self.requirementList.Text = requirementsList
end

function RS._updateCrafted(self: RS, state: ReceiptState)
	local craftLimit = self._receiptConfig.CraftLimit
	if not craftLimit then
		self.crafted.Visible = false
		return
	end

	local craftedCount = state.CraftedCount
	local limitReached = craftedCount >= craftLimit
	self.crafted.Visible = limitReached
end

function RS._updateResourceCounters(self: RS, state: ReceiptState)
	for name, counter in pairs(self._resourceCounters) do
		local enough = state.HasRequiredResources[name]
		counter:setEnough(enough)
	end
end

--/ /-----------------------------------------------/ /--

function RS.select(self: RS)
	if self._receiptSelected then
		return
	end
	self._receiptSelected = true

	if self.uistroke then
		Tween.tween(self.uistroke, { Thickness = SELECTED_THICKNESS })
	end

	self.SelectedChanged:Fire(self._receiptSelected)
end

function RS.deselect(self: RS)
	if not self._receiptSelected then
		return
	end
	self._receiptSelected = false

	if self.uistroke then
		Tween.tween(self.uistroke, { Thickness = 0 })
	end

	self.SelectedChanged:Fire(self._receiptSelected)
end

return RS :: RS
