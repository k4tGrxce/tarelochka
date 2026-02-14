local ReplicatedStorage = game:GetService("ReplicatedStorage")

local cached: { [Folder]: { [string]: Instance } } = {}

local Registry = {}

local VFX = ReplicatedStorage:FindFirstChild("Assets"):FindFirstChild("VFX")
Registry.VFX = VFX
Registry.Character = VFX:FindFirstChild("Character")
Registry.Emitters = VFX:FindFirstChild("Emitters")
Registry.Trails = VFX:FindFirstChild("Trails")

--/ /-----------------------------------------------/ /--

local function getFolderCache(folder: Folder): { [string]: Instance }
	local c = cached[folder] or {}
	cached[folder] = c
	return c
end

--/ /-----------------------------------------------/ /--

function Registry.find(folder: Folder, name: string): Instance?
	local cache = getFolderCache(folder)
	if cache[name] then
		return cache[name]
	end

	local inst = folder:FindFirstChild(name, true)
	if not inst then
		warn(`[VFXRegistry] VFX "{name}" not found in {folder.Name}`)
	end

	cache[name] = inst
	return inst
end

return table.freeze(Registry)
