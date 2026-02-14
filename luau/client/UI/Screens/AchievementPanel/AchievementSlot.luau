local AchievementService = game:GetService("AchievementService")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local AchievementConfigs = require(ReplicatedStorage.Shared.Configs.AchievementConfigs)
local AchievementUtils = require(ReplicatedStorage.Shared.Utils.AchievementUtils)
local BaseElement = require(ReplicatedStorage.Shared.UI.Elements.BaseElement)
local Colorator = require(ReplicatedStorage.Shared.Modules.Colorator)
local DifficultyIndex = require(ReplicatedStorage.Shared.Enums.DifficultyIndex)
local Formatting = require(ReplicatedStorage.Shared.Packages.Formatting)
local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local TitleIcon = require(StarterPlayer.StarterPlayerScripts.Client.UI.Elements.TitleIcon)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local log = Logger.new(script.Name)

local AS = setmetatable({}, BaseElement)
AS.__index = AS

type AchievementData = AchievementUtils.AchievementData

type AchievementConfig = AchievementConfigs.AchievementConfig

export type AS = typeof(AS) & BaseElement.BaseElement<Frame> & {
	_id: string,
	_config: AchievementConfig,

	button: ImageButton,
	title: TextLabel,
	description: TextLabel,
	difficulty: TextLabel,
	categoryIcon: ImageLabel,
	bar: Frame,
	completed: Frame,
	counter: TextLabel,
	texture: ImageLabel,
}

function AS.new(): AS
	local self = setmetatable({}, AS) :: AS
	BaseElement.constructor(self, script.Name)
	self.button = self.element:FindFirstChild("Button", true)
	self.title = self.element:FindFirstChild("Title", true)
	self.titleIcons = self.element:FindFirstChild("TitleIcons", true)
	self.description = self.element:FindFirstChild("Description", true)
	self.difficulty = self.element:FindFirstChild("Difficulty", true)
	self.categoryIcon = self.element:FindFirstChild("CategoryIcon", true)
	self.bar = self.element:FindFirstChild("Bar", true)
	self.completed = self.element:FindFirstChild("Completed", true)
	self.counter = self.element:FindFirstChild("Counter", true)
	self.texture = self.element:FindFirstChild("Texture", true)
	return self
end

function AS.configure(self: AS, data: AchievementData)
	self.scope:add(self.button.Activated:Connect(function()
		AchievementService:select(self._id)
	end))

	self._id = data.Id
	self._config = AchievementConfigs[data.Id]
	if not self._config then
		log:warn(`Achievement config of "{data.Id}" id not found!`)
		return
	end

	self.texture.Image = self._config.Texture or self.texture.Image
	self.categoryIcon.Image = ""
	self.element.LayoutOrder = DifficultyIndex[self._config.Difficulty] or 0

	self.difficulty.Text = `{self._config.Difficulty}`
	Colorator.applyTaggedGradient(self.difficulty, self._config.Difficulty)

	self:_configureTitle()
	self:update(data.Progress)
end

function AS._configureTitle(self: AS)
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

--/ /-----------------------------------------------/ /--

function AS.update(self: AS, progress: number)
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

return AS :: AS
