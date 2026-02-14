local TweenUtils = require(script.Parent.Parent.TweenUtils)
local tween = require(script.Parent.tween)

return function(label: TextLabel, goals: TweenUtils.TweenGoals?, opts: TweenUtils.TweenOptions?, onComplete: (() -> ())?)
	local g = goals or {}

	local uiStroke = label:FindFirstChildOfClass("UIStroke")
	if uiStroke and g["TextTransparency"] ~= nil then
		tween(uiStroke, {
			Transparency = g["TextTransparency"],
		}, opts)
	end

	tween(label, g, opts, onComplete)
end
