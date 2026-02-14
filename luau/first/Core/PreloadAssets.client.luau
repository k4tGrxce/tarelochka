local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local ASSET_SOURCES: { Instance } = {
	ReplicatedStorage,
	SoundService,
}
local ASSET_CLASS_NAMES: { string } = {
	"Decal",
	"Texture",
	"ImageLabel",
	"ImageButton",
	"Sound",
}

local function isValidClassName(inst: Instance): boolean
	if inst:IsA("Model") or inst:IsA("Folder") then
		return false
	end

	for _, className in ipairs(ASSET_CLASS_NAMES) do
		if inst:IsA(className) then
			return true
		end
	end

	return false
end

local function collectAssets(): { Instance }
	local assets = {}
	for _, source in ipairs(ASSET_SOURCES) do
		for _, inst in ipairs(source:GetDescendants()) do
			if isValidClassName(inst) then
				table.insert(assets, inst)
			end
		end
	end
	return assets
end

local function preloadAll()
	local assets = collectAssets()
	pcall(function()
		ContentProvider:PreloadAsync(assets)
	end)
end

task.spawn(preloadAll)
