local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animationer = require(ReplicatedStorage.Shared.Packages.Animationer)
local Auditor = require(ReplicatedStorage.Shared.Modules.Auditor)
local BaseComponent = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseComponent)
local ChestConfigs = require(ReplicatedStorage.Shared.Configs.ChestConfigs)
local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)
local ComponentUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ComponentUtils)
local Effecter = require(ReplicatedStorage.Shared.Modules.Effecter)
local Items = require(ReplicatedStorage.Shared.Configs.Items)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local RarityIndex = require(ReplicatedStorage.Shared.Enums.RarityIndex)

local C = setmetatable({}, BaseComponent)
C.__index = C

export type C = typeof(C) & ComponentUtils.Component<{
	_Opened: boolean?,
}, Model> & {
	chestConfig: ChestConfigs.ChestConfig,
	itemConfig: Items.ItemConfig,
	animationer: Animationer.Animationer,
}

function C.new(inst: Instance)
	local self = setmetatable({}, C) :: C
	BaseComponent.constructor(self, inst)

	self.chestConfig = ChestConfigs[self.instance.Name]
	self.itemConfig = Items[self.instance.Name]

	local animator = inst:FindFirstChild("Animator", true)
	self.animationer = Animationer.new(animator, { script.Name })
	return self
end

function C.onStart(self: C)
	self:attach(Observers.observeAttribute(self.instance, "_Opened", function(opened)
		if opened then
			self:open()
		end
	end))
end

--/ /-----------------------------------------------/ /--

function C.open(self: C)
	local root = self.instance.PrimaryPart
	if root then
		root.Anchored = true
	end

	local track = self.animationer:play(`Open [{self.chestConfig.AnimationId}]`)
	if not track then
		return
	end

	local cframe = root.CFrame
	local rarityIndex = RarityIndex[self.itemConfig.Rarity]

	if rarityIndex >= 4 then
		Auditor.playAtCFrame("MagicHit", cframe)
		Auditor.playAtCFrame("SuperChestOpening", cframe)
	else
		Auditor.playAtCFrame("ChestOpening", cframe)
	end

	Auditor.playAtCFrame("ChestItemReceived", cframe)
	Effecter.emitAtCFrame("Spawn", cframe)

	task.delay(track.Length, function()
		self.animationer:switch(`Idle [{self.chestConfig.AnimationId}]`)
	end)
end

return Component(script.Name, C, { ancestorWhiteList = { workspace.Game } })
