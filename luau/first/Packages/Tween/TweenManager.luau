local TweenManager = {}

-- [Instance] -> [Property] -> Tween
local activeTweens: { [Instance]: { [string]: Tween } } = setmetatable({}, { __mode = "k" }) :: any

function TweenManager.addMany(inst: Instance, tweensByProp: { [string]: Tween })
	local instanceTweens = activeTweens[inst] or {}
	activeTweens[inst] = instanceTweens
	for prop, tween in pairs(tweensByProp) do
		instanceTweens[prop] = tween
	end
end

function TweenManager.cancel(inst: Instance, goals: { [string]: any }?)
	local instanceTweens = activeTweens[inst]
	if not instanceTweens then
		return
	end
	for prop, tween in pairs(instanceTweens) do
		if not goals or goals[prop] ~= nil then
			tween:Cancel()
			tween:Destroy()
			instanceTweens[prop] = nil
		end
	end
end

function TweenManager.removeAll(inst: Instance)
	TweenManager.cancel(inst)
	activeTweens[inst] = nil
end

function TweenManager.removeTween(inst: Instance, prop: string, tween: Tween)
	local instanceTweens = activeTweens[inst]
	if not instanceTweens then
		return
	end

	if instanceTweens[prop] == tween then
		instanceTweens[prop] = nil
	end
end

return table.freeze(TweenManager)
