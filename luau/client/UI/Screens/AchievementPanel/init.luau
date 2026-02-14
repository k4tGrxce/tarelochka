local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local AchievementPools = require(ReplicatedStorage.Shared.Configs.AchievementPools)
local AchievementService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Gameplay.AchievementService)
local AchievementSlot = require(script.AchievementSlot)
local BasePanel = require(StarterPlayer.StarterPlayerScripts.Client.UI.Screens.Base.BasePanel)
local ClaimPanel = require(script.ClaimPanel)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local AP = setmetatable({}, BasePanel)

type AchievementSlot = AchievementSlot.AS

type AchievementData = {
	Id: string,
	Progress: number,
	Completed: boolean,
}

export type AP = typeof(AP) & BasePanel.BasePanel & {
	_achievementSlots: { [string]: AchievementSlot },
	_currentSection: string,

	section: TextLabel,
	achievements: ScrollingFrame,
	claimPanel: Frame,
	empty: Frame,
}

local START_SECTION = "Progress"

--/ /-----------------------------------------------/ /--

function AP.init(self: AP)
	BasePanel.constructor(self, script.Name)
	self._achievementSlots = {}

	self.section = self.panel:FindFirstChild("Section", true)
	self.achievements = self.panel:FindFirstChild("Achievements", true)
	self.claimPanel = self.panel:FindFirstChild("ClaimPanel", true)
	self.empty = self.panel:FindFirstChild("Empty", true)
end

function AP.start(self: AP)
	self:_generateSectionButtons()
	ClaimPanel.setup(self.claimPanel)

	self.scope:add(self.exit.Activated:Connect(function()
		Signals.Achievement.Selected:Fire(nil)
	end))

	Signals.Achievement.Added:Connect(function(data)
		if self:_isInCurrentSection(data.Id) then
			self:addAchievementSlot(data)
		end
	end)

	Signals.Achievement.Progressed:Connect(function()
		self:_updateAchievementSlots()
	end)

	Signals.Achievement.Completed:Connect(function()
		self:_updateAchievementSlots()
		self:updateClaimPanel()
	end)

	Signals.Achievement.Claimed:Connect(function()
		self:updateClaimPanel()
	end)

	Signals.Achievement.Selected:Connect(function(id)
		if id ~= nil then
			self:showClaimPanel()
		else
			self:hideClaimPanel()
		end
	end)

	self:_changeSection(START_SECTION)
end

--/ /-----------------------------------------------/ /--

function AP._generateSectionButtons(self: AP)
	local sections = self.panel:FindFirstChild("Sections", true)
	for _, button in ipairs(sections:GetChildren()) do
		if button:IsA("GuiButton") then
			button.Activated:Connect(function()
				self:_changeSection(button.Name)
			end)
		end
	end
end

function AP._changeSection(self: AP, section: string)
	if self._currentSection == section then
		return
	end

	self._currentSection = section
	self.section.Text = `>{section}<`

	self:_refillAchievementsBySection(section)
end

--/ /-----------------------------------------------/ /--

function AP.addAchievementSlot(self: AP, data: AchievementData)
	local slot = AchievementSlot.new()
	slot:configure(data)
	slot:setParent(self.achievements)

	local slots = self._achievementSlots
	slots[data.Id] = slot
end

--/ /-----------------------------------------------/ /--

function AP._refillAchievementsBySection(self: AP, section: string)
	local pool = AchievementPools[section]
	if not pool then
		self:_toggleEmptyLabel(true)
		return
	end

	self:_clearAchievementSlots()

	local all = AchievementService:getAll()
	local hasAny = false

	for _, id in ipairs(pool) do
		local data = all[id]
		if data then
			hasAny = true
			self:addAchievementSlot(data)
		end
	end

	self:_toggleEmptyLabel(not hasAny)
end

function AP._clearAchievementSlots(self: AP)
	for _, slot in pairs(self._achievementSlots) do
		slot:destroy()
	end
	table.clear(self._achievementSlots)
end

function AP._updateAchievementSlots(self: AP)
	if not self._currentSection then
		return
	end

	local pool = AchievementPools[self._currentSection]
	if not pool then
		return
	end

	local slots = self._achievementSlots

	local all = AchievementService:getAll()
	for _, id in ipairs(pool) do
		local slot = slots[id]
		local data = all[id]

		if slot and data then
			slot:update(data.Progress, data.Completed)
		end
	end
end

function AP._isInCurrentSection(self: AP, id: string): boolean
	local pool = AchievementPools[self._currentSection]
	if not pool then
		return false
	end

	return table.find(pool, id) ~= nil
end

function AP._toggleEmptyLabel(self: AP, visible: boolean)
	self.empty.Visible = visible
end

--/ /-----------------------------------------------/ /--

function AP.showClaimPanel(self: AP)
	ClaimPanel.show(self.claimPanel)
	Tween.tween(self.panel, { Position = UDim2.fromScale(0.43, self._startPosition.Y.Scale) })

	self:updateClaimPanel()
end

function AP.hideClaimPanel(self: AP)
	ClaimPanel.hide(self.claimPanel)
	Tween.tween(self.panel, { Position = self._startPosition })
end

function AP.updateClaimPanel(self: AP)
	if not self.claimPanel.Visible then
		return
	end

	local data = AchievementService:getSelectedData()
	if data then
		ClaimPanel.configure(self.claimPanel, data)
	end
end

return AP :: AP
