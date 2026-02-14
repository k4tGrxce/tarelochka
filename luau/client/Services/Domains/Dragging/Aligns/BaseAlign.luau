local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DragAttachment = require(script.Parent.Parent.DragAttachment)
local Scope = require(ReplicatedStorage.Shared.Packages.Scope)

local things = workspace.Game.Runtime.Things

local BaseAlign = {}
BaseAlign.__index = BaseAlign

export type BaseAlign<T> = typeof(BaseAlign) & {
	align: T,
}

function BaseAlign.constructor(self: BaseAlign<any>, align: AlignPosition | AlignOrientation, dragAttachment: DragAttachment.DragAttachment): BaseAlign<any>
	local function updateAttachment0(): Attachment
		self.align.Attachment0 = dragAttachment:get()
		return self.align.Attachment0 :: Attachment
	end

	self.align = align
	self.align.Parent = things
	self.align.Attachment0 = updateAttachment0()

	local scope = Scope.new()
	scope:add(dragAttachment.AttachmentCreated:Connect(updateAttachment0))

	local conn: RBXScriptConnection?
	conn = align.Destroying:Once(function()
		scope:cleanup()

		if conn then
			conn:Disconnect()
			conn = nil
		end
	end)

	return self
end

return table.freeze(BaseAlign) :: BaseAlign<any>
