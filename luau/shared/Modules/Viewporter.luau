local Utils = require(script.Parent.Utils)
local Viewporter = {}

export type PositionOptions = {
	Offset: Vector3?, -- смещение модели по Y (default = 0)
	Angle: Vector3?, -- вращение модели (default = Vector3.new(0, 0, 0))
}

function Viewporter.destroyModels(viewport: ViewportFrame)
	for _, model in ipairs(viewport:GetChildren()) do
		if model:IsA("Model") then
			model:Destroy()
		end
	end
end

function Viewporter.positionModel(viewport: ViewportFrame, model: Model, opts: PositionOptions?)
	if not model.PrimaryPart then
		warn(`[{script.Name}] Model has no PrimaryPart`)
		return
	end

	local o = opts or {}
	local offset = o.Offset or Vector3.zero
	local angles = o.Angle or Vector3.new(0, 0, 0)

	local size = model.PrimaryPart and model.PrimaryPart.Size or Vector3.zero
	local pos: Vector3
	if size.Y > size.Z then
		pos = Vector3.new(0, 0, -size.Y)
	else
		pos = Vector3.new(0, 0, -(math.floor(size.Z * 2)))
	end

	Utils.setCanCollide(model, false, true, true)
	Utils.setAnchored(model, true, true, true)

	local rotationCf = CFrame.Angles(math.rad(angles.X), math.rad(angles.Y), math.rad(angles.Z))
	local finalPos = CFrame.new(pos + offset) * rotationCf
	model.Parent = viewport
	model:PivotTo(finalPos)
end

return table.freeze(Viewporter)
