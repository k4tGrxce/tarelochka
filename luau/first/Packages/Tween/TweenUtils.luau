local TweenService = game:GetService("TweenService")

local TweenUtils = {}

export type TweenGoals = {
	[string]: any,
}

export type TweenOptions = {
	time: number?,
	style: Enum.EasingStyle?,
	direction: Enum.EasingDirection?,
	repeatCount: number?,
	reverses: boolean?,
	delayTime: number?,
}

local DEFAULT_OPTIONS = {
	time = 0.3,
	style = Enum.EasingStyle.Quad,
	direction = Enum.EasingDirection.InOut,
	repeatCount = 0,
	reverses = false,
	delayTime = 0,
}

--/ /-----------------------------------------------/ /--

local function makeInfo(opts: TweenOptions?): TweenInfo
	local o = opts or {}
	return TweenInfo.new(
		o.time or DEFAULT_OPTIONS.time,
		o.style or DEFAULT_OPTIONS.style,
		o.direction or DEFAULT_OPTIONS.direction,
		o.repeatCount or DEFAULT_OPTIONS.repeatCount,
		o.reverses or DEFAULT_OPTIONS.reverses,
		o.delayTime or DEFAULT_OPTIONS.delayTime
	)
end

--/ /-----------------------------------------------/ /--

function TweenUtils.createPropertyTweens(inst: Instance, goals: TweenGoals, opts: TweenOptions?): { [string]: Tween }
	local info = makeInfo(opts)
	local tweens = {}
	for prop, target in pairs(goals) do
		tweens[prop] = TweenService:Create(inst, info, { [prop] = target })
		tweens[prop].Parent = inst
	end
	return tweens
end

return table.freeze(TweenUtils)
