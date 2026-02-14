local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local BaseElement = require(ReplicatedStorage.Shared.UI.Elements.BaseElement)
local Colorator = require(ReplicatedStorage.Shared.Modules.Colorator)
local Images = require(ReplicatedStorage.Shared.Data.Images)
local Items = require(ReplicatedStorage.Shared.Configs.Items)
local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local Rarities = require(ReplicatedStorage.Shared.Enums.Rarities)
local RarityIndex = require(ReplicatedStorage.Shared.Enums.RarityIndex)
local Shimmer = require(ReplicatedFirst.Scripts.Packages.Shimmer)
local ToolService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Domains.Tool.ToolService)

local log = Logger.new(script.Name)

local ToolSlot = setmetatable({}, BaseElement)
ToolSlot.__index = ToolSlot

export type ToolSlot = typeof(ToolSlot) & BaseElement.BaseElement<ImageButton> & {
	_shimmer: Shimmer.Shimmer?,
	uiStroke: UIStroke,
	icon: ImageLabel,
	index: TextLabel,
	equipped: Frame,
}

local MIN_RARITY_INDEX_FOR_SHIMMER = RarityIndex[Rarities.Rainbow]

function ToolSlot.new(): ToolSlot
	local self = setmetatable({}, ToolSlot) :: ToolSlot
	BaseElement.constructor(self, script.Name)
	self.uiStroke = self.element:FindFirstChildOfClass("UIStroke")
	self.icon = self.element:FindFirstChild("Icon", true)
	self.index = self.element:FindFirstChild("Index", true)
	self.equipped = self.element:FindFirstChild("Equipped", true)
	return self
end

function ToolSlot.configure(self: ToolSlot, tool: Tool)
	local config = Items[tool.Name]
	if not config then
		log:warn(`Missing item config of tool "{tool.Name}"!`)
		return
	end

	local rarityIndex = RarityIndex[config.Rarity]
	if rarityIndex >= MIN_RARITY_INDEX_FOR_SHIMMER then
		self._shimmer = Shimmer.new(self.element, {
			time = 1,
			delayTime = 2,
		})
		self._shimmer:Play()
	end

	self.icon.Image = config.Image or Images.Sacks.Unknown
	Colorator.applyTaggedGradient(self.uiStroke, config.Rarity)

	self.scope:add(self.element.Activated:Connect(function()
		ToolService:toggleEquip(tool)
	end))
end

--/ /-----------------------------------------------/ /--

function ToolSlot.updateIndex(self: ToolSlot, index: number)
	self.element.LayoutOrder = index
	self.index.Text = `{index}`
end

function ToolSlot.destroy(self: ToolSlot)
	if self._shimmer then
		self._shimmer:Destroy()
	end

	BaseElement.destroy(self)
end

--/ /-----------------------------------------------/ /--

function ToolSlot.onEquipped(self: ToolSlot)
	self.equipped.Visible = true
end

function ToolSlot.onUnequipped(self: ToolSlot)
	self.equipped.Visible = false
end

return ToolSlot :: ToolSlot
