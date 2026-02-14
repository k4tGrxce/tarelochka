local UA = {}
UA.__index = UA

export type UA = typeof(UA) & {
	ufo: Model,
	alignPos: AlignPosition,
	alignRot: AlignOrientation,
}

function UA.new(ufo: Model): UA
	local self = setmetatable({}, UA)
	local root = ufo.PrimaryPart
	self.ufo = ufo
	self.alignPos = root:FindFirstChildOfClass("AlignPosition")
	self.alignRot = root:FindFirstChildOfClass("AlignOrientation")
	return self :: UA
end

function UA.onStart(self: UA)
	local origin = self.ufo:GetPivot()
	self.alignPos.Position = origin.Position
	self.alignPos.Enabled = true

	self.alignRot.CFrame = origin
	self.alignRot.Enabled = true
end

return table.freeze(UA) :: UA
