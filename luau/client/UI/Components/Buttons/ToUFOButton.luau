local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local BaseComponent = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseComponent)
local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)
local ComponentUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ComponentUtils)
local Formatting = require(ReplicatedStorage.Shared.Packages.Formatting)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)
local UFOReturnService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Domains.UFO.UFOReturnService)

local State = {
	Ready = "Ready",
	Cooldown = "Cooldown",
}

local TUB = setmetatable({}, BaseComponent)
TUB.__index = TUB

export type TUB = typeof(TUB) & ComponentUtils.Component<{}, GuiButton> & {
	_state: string,

	cooldown: CanvasGroup,
	timer: TextLabel,
}

function TUB.new(inst: Instance): TUB
	local self = setmetatable({}, TUB) :: TUB
	BaseComponent.constructor(self, inst)
	self._state = State.Ready

	self.cooldown = self.instance:WaitForChild("Cooldown")
	self.timer = self.cooldown:WaitForChild("Timer")
	return self
end

function TUB.onStart(self: TUB)
	self:connect(self.instance.Activated:Connect(function()
		UFOReturnService:returnToUFO()
	end))

	self:connect(UFOReturnService.ReturnCooldownUpdated:Connect(function(remaining: number)
		if self._state ~= State.Cooldown then
			self:_enterCooldownState()
		end

		self:_updateTimer(remaining)
	end))

	self:connect(UFOReturnService.ReturnReady:Connect(function()
		if self._state ~= State.Ready then
			self:_enterReadyState()
		end
	end))

	-- init state (если UI загрузился во время кд)
	if UFOReturnService:isOnCooldown() then
		self:_enterCooldownState()
		self:_updateTimer(UFOReturnService:getRemainingCooldown())
	else
		self:_enterReadyState()
	end
end

--/ /-----------------------------------------------/ /--

function TUB._enterCooldownState(self: TUB)
	self._state = State.Cooldown

	self.instance.Active = false
	self.instance.AutoButtonColor = false

	Tween.tweenText(self.timer, { TextTransparency = 0 })
	Tween.tween(self.cooldown, { GroupTransparency = 0 })
end

function TUB._enterReadyState(self: TUB)
	self._state = State.Ready

	self.instance.Active = true
	self.instance.AutoButtonColor = true

	Tween.tweenText(self.timer, { TextTransparency = 1 })
	Tween.tween(self.cooldown, { GroupTransparency = 1 })
end

function TUB._updateTimer(self: TUB, remaining: number)
	self.timer.Text = Formatting.toRemainingTime(remaining)
end

return Component(script.Name, TUB, { ancestorWhiteList = { workspace.Game, Players.LocalPlayer } })
