local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local BasePanel = require(StarterPlayer.StarterPlayerScripts.Client.UI.Screens.Base.BasePanel)
local QuestService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Gameplay.QuestService)
local QuestSlot = require(script.QuestSlot)
local QuestUtils = require(ReplicatedStorage.Shared.Utils.QuestUtils)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)
local Table = require(ReplicatedStorage.Shared.Modules.Table)

local QP = setmetatable({}, BasePanel)

type QuestSlot = QuestSlot.QS

type QuestData = QuestUtils.QuestData

export type QP = typeof(QP) & BasePanel.BasePanel & {
	_currentSection: string,
	_questSlots: { [string]: QuestSlot },

	section: TextLabel,
	quests: ScrollingFrame,
	empty: Frame,
}

local START_SECTION = "Daily"

function QP.init(self: QP)
	BasePanel.constructor(self, script.Name)
	self._questSlots = {}
	self.section = self.panel:FindFirstChild("Section", true)
	self.quests = self.panel:FindFirstChild("Quests", true)
	self.empty = self.panel:FindFirstChild("Empty", true)
end

function QP.start(self: QP)
	self:_generateSectionButtons()

	Signals.Quest.Added:Connect(function(pool, data)
		if self._currentSection == pool then
			self:addQuestSlot(data)
		end
	end)

	Signals.Quest.Removed:Connect(function(pool, id)
		if self._currentSection == pool then
			self:removeQuestSlot(id)
		end
	end)

	Signals.Quest.Progressed:Connect(function()
		self:_updateQuestSlots()
	end)

	self:_changeSection(START_SECTION)
end

--/ /-----------------------------------------------/ /--

function QP._generateSectionButtons(self: QP)
	local sections = self.panel:FindFirstChild("Sections", true)
	for _, button in ipairs(sections:GetChildren()) do
		if button:IsA("GuiButton") then
			if button.Name == "Events" then
				local activeEvent = QuestService:getActiveEvent()
				local isEvent = activeEvent ~= nil

				if not isEvent then
					button.Visible = isEvent
					continue
				end
			end

			button.Activated:Connect(function()
				self:_changeSection(button.Name)
			end)
		end
	end
end

function QP._changeSection(self: QP, section: string)
	if self._currentSection == section then
		return
	end
	self._currentSection = section

	self.section.Text = `>{section}<`
	self:_refillQuestsBySection(section)
end

--/ /-----------------------------------------------/ /--

function QP.addQuestSlot(self: QP, data: QuestData)
	local slot = QuestSlot.new()
	slot:configure(data)
	slot:setParent(self.quests)

	local _questSlots = self._questSlots
	_questSlots[data.Id] = slot
end

function QP.removeQuestSlot(self: QP, id: string)
	local _questSlots = self._questSlots
	local slot = _questSlots[id]
	if slot then
		slot:destroy()
	end
	_questSlots[id] = nil
end

--/ /-----------------------------------------------/ /--

function QP._refillQuestsBySection(self: QP, section: string)
	local quests = QuestService:getQuests(section)

	local hasQuests = quests and Table.getLength(quests) > 0
	self:_toggleEmptyLabel(not hasQuests)
	self:_clearQuestSlots()

	if not hasQuests then
		return
	end

	for _, data in pairs(quests) do
		self:addQuestSlot(data)
	end
end

function QP._clearQuestSlots(self: QP)
	for _, slot in pairs(self._questSlots) do
		slot:destroy()
	end
	table.clear(self._questSlots)
end

function QP._updateQuestSlots(self: QP)
	if not self._currentSection then
		return
	end

	local _questSlots = self._questSlots
	local quests = QuestService:getQuests(self._currentSection)
	for _, data in pairs(quests) do
		local slot = _questSlots[data.Id]
		if not slot then
			continue
		end

		slot:update(data.Progress)
	end
end

function QP._toggleEmptyLabel(self: QP, visible: boolean)
	self.empty.Visible = visible
end

return QP :: QP
