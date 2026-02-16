local Debris = game:GetService("Debris")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local BaseComponent = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseComponent)
local ChestConfigs = require(ReplicatedStorage.Shared.Configs.ChestConfigs)
local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)
local ComponentUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ComponentUtils)
local Creator = require(ReplicatedStorage.Shared.Modules.Creator)
local DataService = require(ServerScriptService.Server.Services.Core.DataService)
local Items = require(ReplicatedStorage.Shared.Configs.Items)
local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local LootService = require(ServerScriptService.Server.Services.Core.LootService)
local Randomizer = require(ReplicatedStorage.Shared.Modules.Randomizer)
local Rarities = require(ReplicatedStorage.Shared.Enums.Rarities)
local Scanner = require(ReplicatedStorage.Shared.Modules.Scanner)
local Signals = require(ServerScriptService.Server.Data.Signals)
local Tagger = require(ReplicatedStorage.Shared.Modules.Tagger)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local log = Logger.new(script.Name)

local Chest = setmetatable({}, BaseComponent)
Chest.__index = Chest

export type Chest = typeof(Chest) & ComponentUtils.Component<{
	_Opened: boolean?,
}, Model> & {
	chestConfig: ChestConfigs.ChestConfig,
	itemConfig: Items.ItemConfig,
	prompt: ProximityPrompt,
}

local OPEN_DISTANCE = 15
local TIME_TO_DESPAWN = 4
local DESPAWN_DURATION = 1

--/ /-----------------------------------------------/ /--

local function validateDistance(player: Player, chest: Model): boolean
	local char = player.Character
	if not char then
		return false
	end

	local charCFrame = char:GetPivot()
	local chestCFrame = chest:GetPivot()
	local distance = (charCFrame.Position - chestCFrame.Position).Magnitude
	return distance <= OPEN_DISTANCE
end

--/ /-----------------------------------------------/ /--

function Chest.new(inst: Instance)
	local self = setmetatable({}, Chest) :: Chest
	BaseComponent.constructor(self, inst)

	self.chestConfig = ChestConfigs[self.instance.Name]
	self.itemConfig = Items[self.instance.Name]

	self.prompt = Creator.createPrompt(self.instance, {
		ActionText = "Open?",
		ObjectText = `{self.itemConfig.Title}`,
		Distance = OPEN_DISTANCE,
		HoldDuration = self.chestConfig.OpenDuration or 0.5,
		Style = Enum.ProximityPromptStyle.Custom,
	})
	self:connect(self.prompt.Triggered:Connect(function(player)
		self:open(player)
	end))

	return self
end

function Chest.spawnLoot(self: Chest, actor: Player)
	local item = Randomizer.fetchRandom(self.chestConfig.ItemChances)
	if not item then
		log:warn(`Item not fetched from "{self.itemConfig.Title}" chest!`)
		return
	end

	local itemConfig = Items[item]
	if itemConfig and itemConfig.Rarity == Rarities.Rainbow then
		Signals.Achievement.Progress:Fire(actor, "GetRainbowItem", 1)
		Signals.Quest.Progress:Fire(actor, "GetRainbowItem", 1)
	end

	local dropper: BasePart? = self.instance:FindFirstChild("Dropper", true)
	local cframe = dropper and dropper.CFrame or self.instance:GetPivot()
	LootService:spawn(item, cframe)
end

function Chest.scheduleDespawn(self: Chest)
	Tagger.removeTags(self.instance)

	Scanner.forEachBasePart(self.instance, function(part: BasePart)
		part.CollisionGroup = "Phantom"
	end)

	task.delay(TIME_TO_DESPAWN, function()
		Tween.tweenAllParts(self.instance, { Transparency = 1 }, { time = DESPAWN_DURATION })
		Debris:AddItem(self.instance, DESPAWN_DURATION)
	end)
end

function Chest.open(self: Chest, player: Player)
	if self.attributes._Opened or not validateDistance(player, self.instance) then
		return
	end
	self.prompt.Enabled = false
	self.attributes._Opened = true

	self:spawnLoot(player)
	self:scheduleDespawn()

	Signals.Achievement.Progress:Fire(player, "OpenChest", 1)
	Signals.Quest.Progress:Fire(player, "OpenChest", 1)

	DataService:add(player, "Stats.TotalChestsOpened", 1)
end

return Component(script.Name, Chest, { ancestorWhiteList = { workspace.Game } })
