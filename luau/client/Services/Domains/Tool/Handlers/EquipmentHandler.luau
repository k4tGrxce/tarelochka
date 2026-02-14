local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Action = require(ReplicatedStorage.Shared.Packages.Action)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)
local ToolService = require(script.Parent.Parent.ToolService)

local EH = {}
EH.equippedTool = nil :: Tool?
EH.equipConn = nil :: RBXScriptConnection?
EH.unequipConn = nil :: RBXScriptConnection?
EH.actionBinded = false

export type EH = typeof(EH) & {}

local DROP_TOOL_ACTION_NAME = "Drop tool"
local DROP_TOOL_KEYCODE = Enum.KeyCode.Backspace
local DROP_TOOL_GAMEPAD = Enum.KeyCode.ButtonX

function EH.start(self: EH)
	Observers.observeLocalCharacter(function(character)
		self:onCharacterAdded(character)
	end)

	Signals.Tool.Equipped:Connect(function(tool)
		self:onToolEquipped(tool)
	end)

	Signals.Tool.Unequipped:Connect(function(tool)
		self:onToolUnequipped(tool)
	end)
end

--/ /-----------------------------------------------/ /--

function EH.isEquipped(self: EH): boolean
	return self.equippedTool ~= nil
end

function EH.disconnectCharacter(self: EH)
	if self.equipConn then
		self.equipConn:Disconnect()
		self.equipConn = nil
	end

	if self.unequipConn then
		self.unequipConn:Disconnect()
		self.unequipConn = nil
	end
end

function EH.onCharacterAdded(self: EH, character)
	self:disconnectCharacter()

	self.equipConn = character.ChildAdded:Connect(function(child)
		if child:IsA("Tool") then
			Signals.Tool.Equipped:Fire(child)
		end
	end)

	self.unequipConn = character.ChildRemoved:Connect(function(child)
		if child:IsA("Tool") then
			Signals.Tool.Unequipped:Fire(child)
		end
	end)
end

--/ /-----------------------------------------------/ /--

function EH.dropTool(self: EH)
	local tool = self.equippedTool
	if tool then
		ToolService:drop(tool)
	end
end

--/ /-----------------------------------------------/ /--

function EH.onToolEquipped(self: EH, tool)
	if self.equippedTool == tool then
		return
	end
	self.equippedTool = tool

	if not self.actionBinded then
		self.actionBinded = true

		Action:bind(DROP_TOOL_ACTION_NAME, function()
			self:dropTool()
		end, DROP_TOOL_KEYCODE, DROP_TOOL_GAMEPAD)
	end
end

function EH.onToolUnequipped(self: EH, tool)
	if self.equippedTool ~= tool then
		return
	end
	self.equippedTool = nil

	if self.actionBinded then
		self.actionBinded = false
		Action:unbind(DROP_TOOL_ACTION_NAME)
	end
end

return Service(script.Name, EH) :: EH
