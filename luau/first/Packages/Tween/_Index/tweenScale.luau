local TweenUtils = require(script.Parent.Parent.TweenUtils)
local tweenByValue = require(script.Parent.tweenByValue)

return function(model: Model, targetScale: number, opts: TweenUtils.TweenOptions?)
	tweenByValue(Instance.new("NumberValue"), model:GetScale(), targetScale, function(scale)
		model:ScaleTo(scale)
	end, opts)
end
