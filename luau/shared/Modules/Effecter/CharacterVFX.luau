local Registry = require(script.Parent.VFXRegistry)

local CharacterVFX = {}
CharacterVFX._active = setmetatable({}, { __mode = "k" })

function CharacterVFX.clear(character: Model)
	local list = CharacterVFX._active[character]
	if not list then
		return
	end

	for _, inst in ipairs(list) do
		inst:Destroy()
	end

	CharacterVFX._active[character] = nil
end

function CharacterVFX.apply(character: Model, name: string)
	CharacterVFX.clear(character)

	local pack = Registry.find(Registry.Character, name)
	if not pack then
		return
	end

	local applied: { Instance } = {}
	for _, part in ipairs(pack:GetChildren()) do
		if not part:IsA("BasePart") then
			continue
		end

		local body = character:FindFirstChild(part.Name)
		if not body then
			continue
		end

		for _, inst in ipairs(part:GetChildren()) do
			local clone = inst:Clone()
			clone.Parent = body
			table.insert(applied, clone)
		end
	end

	CharacterVFX._active[character] = applied
end

return table.freeze(CharacterVFX)
