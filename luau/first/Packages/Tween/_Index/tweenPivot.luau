local TweenUtils = require(script.Parent.Parent.TweenUtils)
local tweenByValue = require(script.Parent.tweenByValue)

return function(model: Model, targetCFrame: CFrame, opts: TweenUtils.TweenOptions?)
	tweenByValue(Instance.new("CFrameValue"), model:GetPivot(), targetCFrame, function(cframe)
		model:PivotTo(cframe)
	end, opts)
end
