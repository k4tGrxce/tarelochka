local TweenUtils = require(script.Parent.Parent.TweenUtils)
local tween = require(script.Parent.tween)

type TweenAllOptions = TweenUtils.TweenOptions & {
	includeRoot: boolean?,
}

return function(inst: Instance, goals: TweenUtils.TweenGoals, opts: TweenAllOptions?)
	local options: TweenAllOptions = opts or { includeRoot = false }

	local parts = {}
	local seen: { [BasePart]: boolean } = {}

	local function tryAdd(part: BasePart)
		if seen[part] then
			return
		end

		-- Является ли часть PrimaryPart какой-либо модели выше по иерархии
		local model = part:FindFirstAncestorOfClass("Model")
		local isPrimary = (model ~= nil and model.PrimaryPart == part) or false

		-- Добавляем только если это не PrimaryPart ИЛИ разрешено includeRoot
		if not isPrimary or options.includeRoot then
			table.insert(parts, part)
			seen[part] = true
		end
	end

	if inst:IsA("BasePart") then
		tryAdd(inst)
	end

	-- Если inst — Model и нужно включать корневой PrimaryPart
	if inst:IsA("Model") and inst.PrimaryPart and options.includeRoot then
		tryAdd(inst.PrimaryPart)
	end

	-- Проходимся по всем потомкам
	for _, obj in ipairs(inst:GetDescendants()) do
		if obj:IsA("BasePart") then
			tryAdd(obj)
		end
	end

	-- Запускаем твины
	for _, part in ipairs(parts) do
		tween(part, goals, opts)
	end
end
