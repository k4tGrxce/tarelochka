local BaseAlign = require(script.Parent.BaseAlign)
local DragAttachment = require(script.Parent.Parent.DragAttachment)

local AlignPos = setmetatable({}, BaseAlign)
AlignPos.__index = AlignPos

export type AlignPos = typeof(AlignPos) & BaseAlign.BaseAlign<AlignPosition> & {}

function AlignPos.new(dragAttachment: DragAttachment.DragAttachment): AlignPos
	local self = setmetatable({}, AlignPos)
	BaseAlign.constructor(self, Instance.new("AlignPosition"), dragAttachment)
	self.align.Mode = Enum.PositionAlignmentMode.OneAttachment
	self.align.MaxForce = math.huge
	self.align.MaxVelocity = math.huge
	self.align.Responsiveness = 25
	return self
end

function AlignPos.set(self: AlignPos, position: Vector3)
	self.align.Position = position
end

return table.freeze(AlignPos) :: AlignPos
