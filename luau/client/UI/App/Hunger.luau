local ReplicatedFirst = game:GetService("ReplicatedFirst")
local StarterPlayer = game:GetService("StarterPlayer")

local BaseFrame = require(script.Parent.BaseFrame)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local H = setmetatable({}, BaseFrame)

export type H = typeof(H) & BaseFrame.BaseFrame & {}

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

	Signals.Hunger.Changed:Connect(function(current, max)
		local procent = math.clamp(current / max, 0, 1)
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
