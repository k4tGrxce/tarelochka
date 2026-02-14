local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseElement = require(ReplicatedStorage.Shared.UI.Elements.BaseElement)
local Formatting = require(ReplicatedStorage.Shared.Packages.Formatting)

local RG = setmetatable({}, BaseElement)
RG.__index = RG

export type RG = typeof(RG) & BaseElement.BaseElement<CanvasGroup> & {
	receipts: Frame,
	header: Frame,
	title: TextLabel,
	icon: ImageLabel,
}

function RG.new(): RG
	local self = setmetatable({}, RG) :: RG
	BaseElement.constructor(self, script.Name)
	self.receipts = self:get("Receipts")
	self.header = self:get("Header")
	self.title = self:get("Title")
	self.icon = self:get("Icon")
	return self
end

function RG.configure(self: RG, minLevel: number?)
	if minLevel then
		self.title.Text = `NEEDS UFO LEVEL {Formatting.toRoman(minLevel)}`
		self.element.LayoutOrder = minLevel
		self.header.Visible = true
	else
		self.header.Visible = false
	end
end

return RG :: RG
