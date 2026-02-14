local StarterPlayer = game:GetService("StarterPlayer")

local BaseFrame = require(script.Parent.BaseFrame)
local FieldEntryService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Gameplay.FieldEntryService)
local GlobalTeleportService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Gameplay.GlobalTeleportService)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)

local H = setmetatable({}, BaseFrame)
H.__name = script.Name

export type H = typeof(H) & BaseFrame.BaseFrame & {
	startButton: GuiButton,
	changeServerButton: GuiButton,
}

--/ /-----------------------------------------------/ /--

function H.init(self: H)
	BaseFrame.constructor(self, script.Name)
	self.startButton = self.frame:FindFirstChild("Start", true)
	self.changeServerButton = self.frame:FindFirstChild("ChangeServer", true)
end

function H.start(self: H)
	self:_scheduleShow()

	self.startButton.Activated:Connect(function()
		FieldEntryService:toField()
		self:hide()
	end)

	self.changeServerButton.Activated:Connect(function()
		GlobalTeleportService:changeServer()
		self:hide()
	end)

	Signals.LobbyZone.EnteredLocal:Connect(function()
		self:show()
	end)

	Signals.LobbyZone.ExitedLocal:Connect(function()
		self:hide()
	end)
end

--/ /-----------------------------------------------/ /--

function H.hide(self: H)
	BaseFrame.hide(self, self:_calcHiddenPos())
end

function H._calcHiddenPos(self: H): UDim2
	return UDim2.fromScale(self._startPosition.X.Scale, 1 + self._startSize.Y.Scale)
end

function H._scheduleShow(self: H)
	self.frame.Position = self:_calcHiddenPos()
	self:show()
end

return H :: H
