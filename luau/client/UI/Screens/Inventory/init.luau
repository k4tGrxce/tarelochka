local StarterPlayer = game:GetService("StarterPlayer")
local UserInputService = game:GetService("UserInputService")

local BaseScreen = require(StarterPlayer.StarterPlayerScripts.Client.UI.Screens.Base.BaseScreen)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)
local ToolObserver = require(StarterPlayer.StarterPlayerScripts.Client.Services.Domains.Tool.Handlers.ToolObserver)
local ToolService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Domains.Tool.ToolService)
local ToolSlot = require(script.ToolSlot)

local I = setmetatable({}, BaseScreen)
I.__index = I

type ToolSlot = ToolSlot.ToolSlot

export type I = typeof(I) & BaseScreen.BaseScreen & {
	_enabled: boolean,
	_slots: { [Tool]: ToolSlot },
	_toolToIndex: { [Tool]: number },
	_indexToTool: { [number]: Tool },

	main: Frame,
}

local KEY_TO_INDEX = {
	[Enum.KeyCode.One] = 1,
	[Enum.KeyCode.Two] = 2,
	[Enum.KeyCode.Three] = 3,
	[Enum.KeyCode.Four] = 4,
	[Enum.KeyCode.Five] = 5,
	[Enum.KeyCode.Six] = 6,
	[Enum.KeyCode.Seven] = 7,
	[Enum.KeyCode.Eight] = 8,
	[Enum.KeyCode.Nine] = 9,
}

--/ /-----------------------------------------------/ /--

local function getIndexFromKey(key: Enum.KeyCode): number?
	return KEY_TO_INDEX[key]
end

--/ /-----------------------------------------------/ /--

function I.init(self: I)
	BaseScreen.constructor(self, script.Name)
	self._enabled = true
	self._slots = {}
	self._toolToIndex = {}
	self._indexToTool = {}
	self.main = self.gui:FindFirstChildOfClass("Frame")
end

function I.start(self: I)
	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if not self._enabled or gameProcessed then
			return
		end

		local index = getIndexFromKey(input.KeyCode)
		if not index then
			return
		end

		local tool = (self._indexToTool :: any)[index]
		if tool then
			ToolService:toggleEquip(tool)
		end
	end)

	local function onToolAdded(tool: Tool)
		self:_addSlotOf(tool)
		self:_updateIndexes()
	end

	local function onToolRemoved(tool: Tool)
		self:_removeSlotOf(tool)
		self:_updateIndexes()
	end

	Signals.Tool.Added:Connect(onToolAdded)
	Signals.Tool.Removed:Connect(onToolRemoved)

	Signals.Tool.Equipped:Connect(function(tool)
		local slot = (self._slots :: any)[tool]
		if slot then
			slot:onEquipped()
		end
	end)

	Signals.Tool.Unequipped:Connect(function(tool)
		local slot = (self._slots :: any)[tool]
		if slot then
			slot:onUnequipped()
		end
	end)

	Signals.UFO.Entered:Connect(function()
		self._enabled = false
		self.main.Visible = false
	end)

	Signals.UFO.Exited:Connect(function()
		self._enabled = true
		self.main.Visible = true
	end)

	for _, tool in ipairs(ToolObserver:getTools()) do
		onToolAdded(tool)
	end
end

--/ /-----------------------------------------------/ /--

function I._updateIndexes(self: I)
	table.clear(self._toolToIndex)
	table.clear(self._indexToTool)

	local ordered = {}
	for tool, slot in pairs(self._slots) do
		table.insert(ordered, {
			Tool = tool,
			Slot = slot,
		})
	end

	table.sort(ordered, function(a, b)
		return a.Tool.Name < b.Tool.Name
	end)

	for index, data in ipairs(ordered) do
		data.Slot:updateIndex(index);

		(self._toolToIndex :: any)[data.Tool] = index;
		(self._indexToTool :: any)[index] = data.Tool
	end
end

function I._addSlotOf(self: I, tool: Tool)
	local slots = self._slots
	if slots[tool] then
		return
	end

	local slot = ToolSlot.new()
	slot:configure(tool)
	slot:setParent(self.main)
	slots[tool] = slot
end

function I._removeSlotOf(self: I, tool: Tool)
	local slot = (self._slots :: any)[tool]
	if not slot then
		return
	end

	(self._slots :: any)[tool] = nil
	slot:destroy()
end

return I :: I
