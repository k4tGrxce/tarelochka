local Scanner = {}

--/ /-----------------------------------------------/ /--

local function forEachClass(parent: Instance, className: string, predicate: (inst: any) -> (), includeParent: boolean?): number
	if not parent or not predicate then
		return 0
	end

	local count = 0

	local function tryApply(inst: Instance)
		if inst:IsA(className) then
			predicate(inst)
			count += 1
		end
	end

	if includeParent then
		tryApply(parent)
	end

	for _, inst in ipairs(parent:GetDescendants()) do
		tryApply(inst)
	end

	return count
end

--/ /-----------------------------------------------/ /--

function Scanner.forEachBasePart(parent: Instance, predicate: (BasePart) -> (), includeParent: boolean?): number
	return forEachClass(parent, "BasePart", predicate, includeParent)
end

function Scanner.destroyDescendantsIsA(inst: Instance?, ...: string)
	if not inst then
		return
	end

	local classNames = { ... }
	for _, className in ipairs(classNames) do
		if typeof(className) ~= "string" then
			continue
		end

		forEachClass(inst, className, function(i: Instance)
			i:Destroy()
		end)
	end
end

function Scanner.getBasePart(inst: Instance?): BasePart?
	if not inst then
		return nil
	end
	if inst:IsA("BasePart") then
		return inst
	end
	if not inst:IsA("Model") then
		return nil
	end

	return inst.PrimaryPart or (inst:FindFirstChild("RootPart")) :: BasePart or inst:FindFirstChildOfClass("BasePart")
end

-- path template: "Folder1.Folder2.Folder3"
function Scanner.waitForChildByPath(parent: Instance, path: string, timeout: number?)
	local currentParent = parent
	local pathSegments = string.split(path, ".")

	-- Проверяем, задан ли путь
	if #pathSegments == 0 then
		return nil, "Invalid path"
	end

	-- Устанавливаем максимальное время ожидания (по умолчанию 10 секунд)
	timeout = timeout or 10
	local startTime = tick()

	for _, segment in ipairs(pathSegments) do
		local child = currentParent:WaitForChild(segment, timeout)
		if child then
			currentParent = child
		else
			return nil, "Timed out while waiting for " .. segment
		end

		-- Если время ожидания истекло
		if tick() - startTime > timeout then
			return nil, "Timed out waiting for full path"
		end
	end

	-- Возвращаем последний найденный объект
	return currentParent
end

--/ /-----------------------------------------------/ /--

function Scanner.togglePrompts(parent: Instance, enabled: boolean)
	forEachClass(parent, "ProximityPrompt", function(inst: ProximityPrompt)
		if inst.Enabled ~= enabled then
			inst.Enabled = enabled
		end
	end)
end

function Scanner.toggleSounds(parent: Instance, playing: boolean)
	forEachClass(parent, "Sound", function(inst: Sound)
		if inst.Playing ~= playing then
			inst.Playing = playing
		end
	end)
end

function Scanner.toggleEmitters(parent: Instance, enabled: boolean)
	forEachClass(parent, "ParticleEmitter", function(inst: ParticleEmitter)
		if inst.Enabled ~= enabled then
			inst.Enabled = enabled
		end
	end)
end

function Scanner.toggleLights(parent: Instance, enabled: boolean)
	forEachClass(parent, "PointLight", function(inst: PointLight)
		if inst.Enabled ~= enabled then
			inst.Enabled = enabled
		end
	end)
end

function Scanner.getTopCarrier(inst: Instance?): Model?
	if not inst then
		return nil
	end

	local tool = inst:FindFirstAncestorOfClass("Tool")
	if tool then
		return tool
	end

	local topModel: Model? = nil
	local current = inst
	while current do
		if current:IsA("Model") then
			topModel = current
		end
		current = current:FindFirstAncestorOfClass("Model")
	end

	return topModel
end

function Scanner.getHRP(player: Player, waitCharacter: boolean?): BasePart?
	local char = player.Character
	if not char and waitCharacter then
		char = player.CharacterAdded:Wait()
	end
	if not char then
		return
	end

	local hrp = char:FindFirstChild("HumanoidRootPart", true)
	return hrp
end

return table.freeze(Scanner)
