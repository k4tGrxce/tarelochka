local TweenUtils = require(script.Parent.Parent.TweenUtils)
local tween = require(script.Parent.tween)

return function(inst: Instance, property: string, base: any, target: any, forwardOpts: TweenUtils.TweenOptions?, backwardOpts: TweenUtils.TweenOptions?)
	tween(inst, { [property] = target }, forwardOpts, function()
		tween(inst, { [property] = base }, backwardOpts)
	end)
end
