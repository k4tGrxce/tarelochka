local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local BaseScreen = require(StarterPlayer.StarterPlayerScripts.Client.UI.Screens.Base.BaseScreen)
local QuestConfigs = require(ReplicatedStorage.Shared.Configs.QuestConfigs)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local questOrder = {} :: { string }

local QC = setmetatable({}, BaseScreen)
QC.__index = QC

type QuestConfig = QuestConfigs.QuestConfig

export type QC = typeof(QC) & BaseScreen.BaseScreen & {
	inProcess: boolean,
	_startUpperLinePos: UDim2,
	_startBottomLinePos: UDim2,

	upperLine: Frame,
	bottomLine: Frame,
	questDifficulty: TextLabel,
	questAnonce: TextLabel,
	questName: TextLabel,
}

local IDLE_DURATION = 1
local ANIMATION_DURATION = 4 + IDLE_DURATION
local TEXT_OPTIONS = {
	time = ANIMATION_DURATION / 2 - IDLE_DURATION,
	style = Enum.EasingStyle.Quint,
	direction = Enum.EasingDirection.InOut,
}
local LINES_OPTIONS = {
	time = ANIMATION_DURATION / 2,
	style = Enum.EasingStyle.Quint,
	direction = Enum.EasingDirection.InOut,
	reverses = true,
}

--/ /-----------------------------------------------/ /--

local function calcLeftHiddenPos(gui: GuiObject): UDim2
	return UDim2.fromScale(0 - gui.Size.X.Scale, gui.Position.Y.Scale)
end

local function calcRightHiddenPos(gui: GuiObject): UDim2
	return UDim2.fromScale(1 + gui.Size.X.Scale, gui.Position.Y.Scale)
end

local function calcCenterPos(gui: GuiObject): UDim2
	return UDim2.fromScale(0.5, gui.Position.Y.Scale)
end

local function increasePositionY(gui: GuiObject, offset: number): UDim2
	return UDim2.fromScale(gui.Position.X.Scale, gui.Position.Y.Scale + offset)
end

--/ /-----------------------------------------------/ /--

local function animateLabel(gui: GuiObject, calcLastPosFunc: (gui: GuiObject) -> UDim2)
	Tween.tween(gui, { Position = calcCenterPos(gui) }, TEXT_OPTIONS, function()
		task.wait(IDLE_DURATION)
		Tween.tween(gui, { Position = calcLastPosFunc(gui) }, TEXT_OPTIONS)
	end)
end

local function animateLine(gui: GuiObject, origin: UDim2, offset: number)
	local start = increasePositionY(gui, offset)
	gui.Position = start

	Tween.tween(gui, { BackgroundTransparency = 0, Position = origin }, LINES_OPTIONS, function()
		task.wait(IDLE_DURATION)
		Tween.tween(gui, { BackgroundTransparency = 1, Position = start }, LINES_OPTIONS)
	end)
end

--/ /-----------------------------------------------/ /--

function QC.init(self: QC)
	BaseScreen.constructor(self, script.Name)

	self.inProcess = false

	self.upperLine = self.gui:FindFirstChild("UpperLine", true)
	self.upperLine.Transparency = 1
	self.upperLine.Visible = false
	self._startUpperLinePos = self.upperLine.Position

	self.bottomLine = self.gui:FindFirstChild("BottomLine", true)
	self.bottomLine.Transparency = 1
	self.bottomLine.Visible = false
	self._startBottomLinePos = self.bottomLine.Position

	self.questDifficulty = self.gui:FindFirstChild("QuestDifficulty", true)
	self.questDifficulty.Visible = false

	self.questAnonce = self.gui:FindFirstChild("QuestAnonce", true)
	self.questAnonce.Visible = false

	self.questName = self.gui:FindFirstChild("QuestName", true)
	self.questName.Visible = false

	Signals.Quest.Completed:Connect(function(_, id)
		self:_addToOrder(id)
	end)
end

--/ /-----------------------------------------------/ /--

function QC._pushTitle(self: QC, config: QuestConfig)
	self.questDifficulty.Text = string.upper(config.Difficulty or "???")
	self.questDifficulty.Position = calcLeftHiddenPos(self.questDifficulty)
	self.questDifficulty.Visible = true

	self.questName.Text = config.Title or "???"
	self.questName.Position = calcLeftHiddenPos(self.questName)
	self.questName.Visible = true

	self.questAnonce.Position = calcRightHiddenPos(self.questAnonce)
	self.questAnonce.Visible = true

	animateLabel(self.questDifficulty, calcRightHiddenPos)
	animateLabel(self.questName, calcRightHiddenPos)
	animateLabel(self.questAnonce, calcLeftHiddenPos)
end

function QC._pushLines(self: QC)
	self.upperLine.Visible = true
	animateLine(self.upperLine, self._startUpperLinePos, -0.1)

	self.bottomLine.Visible = true
	animateLine(self.bottomLine, self._startBottomLinePos, 0.1)
end

function QC.push(self: QC, config: QuestConfig)
	if self.inProcess then
		return
	end
	self.inProcess = true

	self:_pushTitle(config)
	self:_pushLines()

	task.delay(ANIMATION_DURATION + 0.5, function()
		self.inProcess = false
		self:_processOrder()
	end)
end

--/ /-----------------------------------------------/ /--

function QC._processOrder(self: QC)
	if #questOrder <= 0 then
		return
	end

	if self.inProcess then
		return
	end

	while #questOrder > 0 do
		local id = table.remove(questOrder, 1)
		local config = QuestConfigs[id]
		if not config then
			warn(`Missing quest config "{id}"!`)
			continue
		end

		self:push(config)
	end
end

function QC._addToOrder(self: QC, id: string)
	table.insert(questOrder, id)
	self:_processOrder()
end

return QC :: QC
