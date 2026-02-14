local BaseAlign = require(script.Parent.BaseAlign)
local DragAttachment = require(script.Parent.Parent.DragAttachment)

local AlignRot = setmetatable({}, BaseAlign)
AlignRot.__index = AlignRot

export type AlignRot = typeof(AlignRot) & BaseAlign.BaseAlign<AlignOrientation> & {}

function AlignRot.new(dragAttachment: DragAttachment.DragAttachment): AlignRot
	local self = setmetatable({}, AlignRot)
	BaseAlign.constructor(self, Instance.new("AlignOrientation"), dragAttachment)
	self.align.Mode = Enum.OrientationAlignmentMode.OneAttachment
	self.align.MaxTorque = math.huge
	self.align.MaxAngularVelocity = math.huge
	self.align.Responsiveness = 25
	return self
end

function AlignRot.set(self: AlignRot, cframe: CFrame)
	self.align.CFrame = cframe
end

return table.freeze(AlignRot) :: AlignRot
