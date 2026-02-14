local ReplicatedFirst = game:GetService("ReplicatedFirst")
local StarterPlayer = game:GetService("StarterPlayer")

local BaseFrame = require(script.Parent.BaseFrame)
local CharacterService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Gameplay.CharacterService)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local H = setmetatable({}, BaseFrame)

export type H = typeof(H) & BaseFrame.BaseFrame & {
	bar: Frame,
}

local POPUP_SIZE_MULTIPLIER = 1.15

function H.init(self: H)
	BaseFrame.constructor(self, script.Name)
	self.bar = self.frame:FindFirstChild("Bar", true)
end

function H.start(self: H)
	self:hide()

	Signals.LobbyZone.EnteredLocal:Connect(function()
		self:hide()
	end)

	Signals.LobbyZone.ExitedLocal:Connect(function()
		self:show()
	end)

	CharacterService.CharacterChanged:Connect(function()
		local _, _, procent = CharacterService:getHealth()
		self:updateBar(procent)
	end)

	CharacterService.HealthChanged:Connect(function(_, _, procent: number)
		self:updateBar(procent)
	end)
end

--/ /-----------------------------------------------/ /--

function H.updateBar(self: H, procent: number)
	Tween.tween(self.bar, { Size = UDim2.fromScale(procent, self.bar.Size.Y.Scale) })

	local size = self._startSize
	Tween.popup(self.frame, "Size", size, UDim2.fromScale(size.X.Scale * POPUP_SIZE_MULTIPLIER, size.Y.Scale * POPUP_SIZE_MULTIPLIER))
end

function H.hide(self: H)
	BaseFrame.hide(self, self:_calcHiddenPos())
end

function H._calcHiddenPos(self: H): UDim2
	return UDim2.fromScale(0 - self._startSize.X.Scale, self._startPosition.Y.Scale)
end

return H :: H
