local Creator = {}

function Creator.createPrompt(
	parent: Instance,
	opts: {
		ActionText: string?,
		ObjectText: string?,
		Distance: number?,
		HoldDuration: number?,
		RequiresLineOfSight: boolean?,
		ClickablePrompt: boolean?,
		Style: Enum.ProximityPromptStyle?,
		UIOffset: Vector2?,
	}
): ProximityPrompt
	local p = Instance.new("ProximityPrompt")
	p.ActionText = opts.ActionText or p.ActionText
	p.ObjectText = opts.ObjectText or p.ObjectText
	p.MaxActivationDistance = opts.Distance or p.MaxActivationDistance
	p.HoldDuration = opts.HoldDuration or p.HoldDuration
	p.RequiresLineOfSight = opts.RequiresLineOfSight or p.RequiresLineOfSight
	p.ClickablePrompt = opts.ClickablePrompt or p.ClickablePrompt
	p.Style = opts.Style or p.Style
	p.UIOffset = opts.UIOffset or p.UIOffset
	p.Parent = parent
	return p
end

function Creator.createHighlight(
	parent: Instance,
	opts: {
		FillTransparency: number?,
		FillColor: Color3?,
		OutlineTransparency: number?,
		OutlineColor: Color3?,
		DepthMode: Enum.HighlightDepthMode?,
	}
): Highlight
	local h = Instance.new("Highlight")
	h.FillTransparency = opts.FillTransparency or 0.75
	h.FillColor = opts.FillColor or Color3.fromRGB(255, 255, 255)
	h.OutlineTransparency = opts.OutlineTransparency or 0
	h.OutlineColor = opts.OutlineColor or Color3.fromRGB(255, 255, 255)
	h.DepthMode = opts.DepthMode or Enum.HighlightDepthMode.Occluded
	h.Parent = parent
	return h
end

function Creator.createAttachment(
	parent: BasePart,
	opts: {
		Name: string?,
		WorldCFrame: CFrame?,
		CFrame: CFrame?,
	}
): Attachment
	local a = Instance.new("Attachment")
	a.Name = opts.Name or a.Name
	a.Parent = parent

	if opts.WorldCFrame then
		a.WorldCFrame = opts.WorldCFrame
	elseif opts.CFrame then
		a.CFrame = opts.CFrame
	end

	return a
end

function Creator.createWeld(p0: BasePart, p1: BasePart): WeldConstraint
	local w = Instance.new("WeldConstraint")
	w.Part0 = p0
	w.Part1 = p1
	w.Parent = p0
	return w
end

return table.freeze(Creator)
