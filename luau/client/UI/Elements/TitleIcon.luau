local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseElement = require(ReplicatedStorage.Shared.UI.Elements.BaseElement)

local TI = setmetatable({}, BaseElement)
TI.__index = TI

export type TI = typeof(TI) & BaseElement.BaseElement<ImageLabel> & {}

function TI.new(): TI
	local self = setmetatable({}, TI) :: TI
	BaseElement.constructor(self, script.Name)
	return self
end

function TI.configure(self: TI, image: string)
	self.element.Image = image or ""
end

return TI :: TI
