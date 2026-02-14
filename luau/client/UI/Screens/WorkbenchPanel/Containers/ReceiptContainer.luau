local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local BaseElement = require(ReplicatedStorage.Shared.UI.Elements.BaseElement)
local CraftUnlocks = require(ReplicatedStorage.Shared.Configs.CraftUnlocks)
local ReceiptGroup = require(StarterPlayer.StarterPlayerScripts.Client.UI.Screens.WorkbenchPanel.Elements.ReceiptGroup)
local ReceiptSlot = require(StarterPlayer.StarterPlayerScripts.Client.UI.Screens.WorkbenchPanel.Elements.ReceiptSlot)
local UFOUtils = require(ReplicatedStorage.Shared.Utils.UFOUtils)

local RC = setmetatable({}, BaseElement)
RC.__index = RC

export type RC = typeof(RC) & BaseElement.BaseElement<Frame> & {
	_groups: { [number]: ReceiptGroup.RG },
	_slots: { [string]: ReceiptSlot.RS },
	frame: Frame,
}

function RC.new(frame: Frame): RC
	local self = setmetatable({}, RC)
	self._groups = {}
	self._slots = {}
	self.frame = frame
	return self :: RC
end

function RC.configure(self: RC)
	local groups, slots = self._groups, self._slots
	for level, receipts in ipairs(CraftUnlocks) do
		local g = ReceiptGroup.new()
		g:configure(level)
		g:setParent(self.frame)
		groups[level] = g

		for _, receiptId in ipairs(receipts) do
			local s = ReceiptSlot.new(receiptId)
			s:configure()
			s:setParent(g.receipts)
			slots[receiptId] = s

			self:_connectSelectedChanged(s)
		end
	end
end

--/ /-----------------------------------------------/ /--

function RC.updateStates(self: RC, states: { [string]: UFOUtils.ReceiptState })
	for receiptId, slot in pairs(self._slots) do
		local state = states[receiptId]
		if state then
			slot:updateState(state)
		end
	end
end

--/ /-----------------------------------------------/ /--

function RC._connectSelectedChanged(self: RC, slot: ReceiptSlot.RS)
	slot.scope:add(slot.SelectedChanged:Connect(function(selected)
		if selected == false then
			return
		end

		for _, s in pairs(self._slots) do
			if slot ~= s then
				s:deselect()
			end
		end
	end))
end

return RC :: RC
