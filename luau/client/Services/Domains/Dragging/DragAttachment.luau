local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Scanner = require(ReplicatedStorage.Shared.Modules.Scanner)
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)

local DragAttachment = {}
DragAttachment.__index = DragAttachment

export type DragAttachment = typeof(DragAttachment) & {
	attachment: Attachment,
	AttachmentCreated: Signal.Signal<Attachment>,
}

local function createAttachment(): Attachment
	local a = Instance.new("Attachment")
	a.Name = script.Name
	a.Parent = script
	return a
end

function DragAttachment.new()
	local self = setmetatable({}, DragAttachment)
	self.attachment = createAttachment()
	self.AttachmentCreated = Signal.new()
	return self
end

function DragAttachment.get(self: DragAttachment): Attachment
	if not self.attachment or not self.attachment:IsDescendantOf(game) then
		self.attachment = createAttachment()
		self.AttachmentCreated:Fire(self.attachment :: Attachment)
	end
	return self.attachment
end

function DragAttachment.to(self: DragAttachment, inst: Instance?)
	local part = Scanner.getBasePart(inst)
	local a = self:get()
	a.Parent = part or script
end

return table.freeze(DragAttachment) :: DragAttachment
