local Math = {}

--/ /-----------------------------------------------/ /--

function Math.bezier(t: number, p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3): Vector3
	local u = 1 - t
	local tt = t * t
	local uu = u * u

	local uuu = uu * u
	local ttt = tt * t

	return p0 * uuu + p1 * (3 * uu * t) + p2 * (3 * u * tt) + p3 * ttt
end

--/ /-----------------------------------------------/ /--

function Math.randomScale(scaleVar: Vector2): number
	local min = scaleVar.X
	local max = scaleVar.Y

	if min <= 0 and max >= 0 then
		if min == max then
			return 0.1
		end
		min = math.max(min, 0.01)
	end

	return min + math.random() * (max - min)
end

--/ /-----------------------------------------------/ /--

function Math.getCFrame(inst: Instance): CFrame
	if inst:IsA("Model") then
		return inst:GetPivot()
	elseif inst:IsA("Attachment") then
		return inst.WorldCFrame
	elseif inst:IsA("BasePart") then
		return inst.CFrame
	end

	return CFrame.identity
end

function Math.getAroundCFrame(inst: Instance, radius: number?, offset: Vector3?): CFrame
	radius = radius or 5
	offset = offset or Vector3.zero

	local cframe = Math.getCFrame(inst)
	local origin = cframe.Position
	local angle = math.random() * math.pi * 2

	local position = Vector3.new(math.cos(angle), 0, math.sin(angle))
	local targetOffset = position * radius + offset
	local dropPosition = origin + targetOffset

	return CFrame.lookAt(dropPosition, origin)
end

function Math.getForwardCFrame(inst: Instance, distance: number?): CFrame
	distance = distance or 3

	local cframe = Math.getCFrame(inst)
	local origin = cframe.Position
	local forward = cframe.LookVector
	local dropPosition = origin + forward * distance

	return CFrame.lookAt(dropPosition, dropPosition + forward)
end

--/ /-----------------------------------------------/ /--

function Math.getTopPosition(part: BasePart): Vector3
	if part:IsA("Part") and part.Shape == Enum.PartType.Cylinder then
		return part.Position + Vector3.new(0, part.Size.X * 0.5, 0)
	else
		return part.Position + Vector3.new(0, part.Size.Y * 0.5, 0)
	end
end

function Math.getBottomPosition(part: BasePart): Vector3
	if part:IsA("Part") and part.Shape == Enum.PartType.Cylinder then
		return part.Position - Vector3.new(0, part.Size.X * 0.5, 0)
	else
		return part.Position - Vector3.new(0, part.Size.Y * 0.5, 0)
	end
end

--/ /-----------------------------------------------/ /--

function Math.getModelHeight(model: Model): number
	if not model then
		return 0
	end

	if not model:IsA("Model") then
		local part: BasePart? = model:IsA("BasePart") and model or model:FindFirstChildOfClass("BasePart")
		if part then
			return part.Size.Y
		end
		return 0
	end

	local root = model.PrimaryPart or model:FindFirstChildOfClass("BasePart")
	return root.Size.Y
end

--/ /-----------------------------------------------/ /--

function Math.calculateDistance(target1: Instance, target2: Instance): number
	local p1 = Math.getCFrame(target1).Position
	local p2 = Math.getCFrame(target2).Position
	return (p1 - p2).Magnitude
end

return table.freeze(Math)
