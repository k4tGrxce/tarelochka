local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseBillboard = require(ReplicatedStorage.Shared.UI.Billboards.BaseBillboard)
local Colorator = require(ReplicatedStorage.Shared.Modules.Colorator)
local Items = require(ReplicatedStorage.Shared.Configs.Items)
local Rarities = require(ReplicatedStorage.Shared.Enums.Rarities)

local HoverInfo = setmetatable({}, BaseBillboard)
HoverInfo.__index = HoverInfo

export type HoverInfo = typeof(HoverInfo) & BaseBillboard.BaseBillboard & {
	rarity: TextLabel,
	title: TextLabel,
}

function HoverInfo.new(): HoverInfo
	local self = setmetatable({}, HoverInfo) :: HoverInfo
	BaseBillboard.constructor(self, script.Name)
	self.rarity = self.gui:FindFirstChild("Rarity", true)
	self.title = self.gui:FindFirstChild("Title", true)
	self:toggle(false)
	return self
end

--/ /-----------------------------------------------/ /--

function HoverInfo.setAdornee(self: HoverInfo, inst: Instance)
	if inst then
		self:_updateRarity(inst)
		self:_updateTitle(inst)
	end

	self:toggle(inst ~= nil)
	BaseBillboard.setAdornee(self, inst)
end

function HoverInfo._updateRarity(self: HoverInfo, inst: Instance)
	local itemConfig = Items[inst.Name]
	local rarity = itemConfig and itemConfig.Rarity or Rarities.Common
	self.rarity.Text = `{rarity}`

	Colorator.applyTaggedGradient(self.rarity, rarity)
end

function HoverInfo._updateTitle(self: HoverInfo, inst: Instance)
	local itemConfig = Items[inst.Name]
	local title = itemConfig and itemConfig.Title or inst.Name
	self.title.Text = `{title}`
end

return HoverInfo :: HoverInfo
