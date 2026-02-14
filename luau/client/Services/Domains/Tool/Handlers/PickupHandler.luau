local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Action = require(ReplicatedStorage.Shared.Packages.Action)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)
local ToolService = require(script.Parent.Parent.ToolService)

local PH = {}
PH._selectedTool = nil :: Tool?
PH._actionBinded = false

export type PH = typeof(PH) & {}

local PICKUP_TOOL_ACTION_NAME = "Pickup tool"
local PICKUP_TOOL_KEYCODE = Enum.KeyCode.E
local PICKUP_TOOL_GAMEPAD = Enum.KeyCode.ButtonA

function PH.start(self: PH)
	Signals.Selection.ModelChanged:Connect(function(model)
		if model and model:IsA("Tool") then
			self._selectedTool = model
			self:bindAction()
		else
			self._selectedTool = nil
			self:unbindAction()
		end
	end)
end

--/ /-----------------------------------------------/ /--

function PH.pickupTool(self: PH)
	local tool = self._selectedTool
	if tool then
		ToolService:pickup(tool)
	end
end

--/ /-----------------------------------------------/ /--

function PH.bindAction(self: PH)
	if not self._actionBinded then
		self._actionBinded = true

		Action:bind(PICKUP_TOOL_ACTION_NAME, function()
			self:pickupTool()
		end, PICKUP_TOOL_KEYCODE, PICKUP_TOOL_GAMEPAD)
	end
end

function PH.unbindAction(self: PH)
	if self._actionBinded then
		self._actionBinded = false
		Action:unbind(PICKUP_TOOL_ACTION_NAME)
	end
end

return Service(script.Name, PH) :: PH
