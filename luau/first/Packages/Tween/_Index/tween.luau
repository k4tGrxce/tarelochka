local TweenManager = require(script.Parent.Parent.TweenManager)
local TweenUtils = require(script.Parent.Parent.TweenUtils)

--/ /-----------------------------------------------/ /--

local function countTweens(tweensByProp): number
	local n = 0
	for _ in pairs(tweensByProp) do
		n += 1
	end
	return n
end

local function finalizeTween(inst: Instance, prop: string, tween: Tween, state)
	if not state.alive then
		return
	end

	TweenManager.removeTween(inst, prop, tween)
	tween:Destroy()

	state.remaining -= 1
	if state.remaining == 0 then
		state.alive = false
		if state.onComplete then
			task.spawn(state.onComplete)
		end
	end
end

local function playTweens(inst: Instance, tweensByProp, state)
	for prop, tween in pairs(tweensByProp) do
		tween.Completed:Once(function()
			finalizeTween(inst, prop, tween, state)
		end)
		tween:Play()
	end
end

local function cleanupTweens(inst: Instance, tweensByProp, state)
	if not state.alive then
		return
	end
	state.alive = false

	for prop, tween in pairs(tweensByProp) do
		TweenManager.removeTween(inst, prop, tween)
		tween:Destroy()
	end
end

--/ /-----------------------------------------------/ /--

return function(inst: Instance, goals: TweenUtils.TweenGoals, opts: TweenUtils.TweenOptions?, onComplete: (() -> ...any)?): () -> ()
	TweenManager.cancel(inst, goals)

	local tweensByProp = TweenUtils.createPropertyTweens(inst, goals, opts)
	TweenManager.addMany(inst, tweensByProp)

	local state = {
		alive = true,
		remaining = countTweens(tweensByProp),
		onComplete = onComplete,
	}
	playTweens(inst, tweensByProp, state)

	return function()
		cleanupTweens(inst, tweensByProp, state)
	end
end
