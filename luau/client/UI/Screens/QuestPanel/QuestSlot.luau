local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local BaseElement = require(ReplicatedStorage.Shared.UI.Elements.BaseElement)
local Colorator = require(ReplicatedStorage.Shared.Modules.Colorator)
local Difficulties = require(ReplicatedStorage.Shared.Enums.Difficulties)
local DifficultyIndex = require(ReplicatedStorage.Shared.Enums.DifficultyIndex)
local Formatting = require(ReplicatedStorage.Shared.Packages.Formatting)
local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local QuestConfigs = require(ReplicatedStorage.Shared.Configs.QuestConfigs)
local QuestService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Gameplay.QuestService)
local QuestUtils = require(ReplicatedStorage.Shared.Utils.QuestUtils)
local RewardSlot = require(StarterPlayer.StarterPlayerScripts.Client.UI.Elements.RewardSlot)
local TitleIcon = require(StarterPlayer.StarterPlayerScripts.Client.UI.Elements.TitleIcon)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local log = Logger.new(script.Name)

local QS = setmetatable({}, BaseElement)
QS.__index = QS

type QuestData = QuestUtils.QuestData

type QuestConfig = QuestConfigs.QuestConfig

export type QS = typeof(QS) & BaseElement.BaseElement<Frame> & {
	_config: QuestConfig,

	title: TextLabel,
	titleIcons: Frame,
	description: TextLabel,
	difficulty: TextLabel,
	bar: Frame,
	completed: Frame,
	counter: TextLabel,
	texture: ImageLabel,
	rewards: Frame,
}

function QS.new(): QS
	local self = setmetatable({}, QS) :: QS
	BaseElement.constructor(self, script.Name)
	self.title = self.element:FindFirstChild("Title", true)
	self.titleIcons = self.element:FindFirstChild("TitleIcons", true)
	self.description = self.element:FindFirstChild("Description", true)
	self.difficulty = self.element:FindFirstChild("Difficulty", true)
	self.bar = self.element:FindFirstChild("Bar", true)
	self.completed = self.element:FindFirstChild("Completed", true)
	self.counter = self.element:FindFirstChild("Counter", true)
	self.texture = self.element:FindFirstChild("Texture", true)
	self.rewards = self.element:FindFirstChild("Rewards", true)
	return self
end

function QS.configure(self: QS, data: QuestData)
	self._config = QuestConfigs[data.Id]
	if not self._config then
		log:warn(`Quest config of "{data.Id}" id not found!`)
		return
	end

	self:_configureTitle()

	self.texture.Image = self._config.Texture or self.texture.Image
	self.element.LayoutOrder = DifficultyIndex[self._config.Difficulty] or 0

	local diffic = self._config.Difficulty
	if diffic == "Event" then
		local activeEvent = QuestService:getActiveEvent()
		local tag = activeEvent and `Event/{activeEvent}` or Difficulties.Impossible
		Colorator.applyTaggedGradient(self.element, tag)
	else
		Colorator.applyTaggedGradient(self.element, diffic)
	end

	self.difficulty.Text = `{self._config.Difficulty}`
	Colorator.applyTaggedGradient(self.difficulty, self._config.Difficulty)

	for _, config in ipairs(self._config.Rewards) do
		local slot = RewardSlot.new()
		slot:configure(config)
		slot:setParent(self.rewards)
	end

	self:update(data.Progress)
end

function QS._configureTitle(self: QS)
	local hasIcons = self._config.Icons ~= nil
	self.titleIcons.Visible = hasIcons

	if hasIcons then
		for _, image in ipairs(self._config.Icons) do
			local titleIcon = TitleIcon.new()
			titleIcon:configure(image)
			titleIcon:setParent(self.titleIcons)
		end
	end

	self.title.Text = `{self._config.Title}`
end

function QS.update(self: QS, progress: number)
	progress = progress or 0

	local formatedProgress = Formatting.commaFormat(math.floor(progress))
	local formatedRequired = Formatting.commaFormat(self._config.Required)
	self.description.Text = Formatting.formatDescription(self._config.Description, {
		progress = formatedProgress,
		required = formatedRequired,
	})

	local procent = math.clamp(progress / self._config.Required, 0, 1)
	self.counter.Text = `{formatedProgress}/{formatedRequired}`
	self.completed.Visible = procent >= 1

	Tween.tween(self.bar, { Size = UDim2.fromScale(procent, self.bar.Size.Y.Scale) })
end

return QS :: QS
