local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseComponent = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseComponent)
local BaseElement = require(ReplicatedStorage.Shared.UI.Elements.BaseElement)
local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)
local ComponentUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ComponentUtils)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local S = setmetatable({}, BaseComponent)
S.__index = S

export type S = typeof(S) & ComponentUtils.Component<{}, ImageLabel> & {
	_tweenCleanup: (() -> ())?,
}

local ROTATION_DURATION = 10
local ROTATION_STYLE = Enum.EasingStyle.Linear
local ROTATION_DIRECTION = Enum.EasingDirection.InOut

function S.new(inst: Instance): S
	local self = setmetatable({}, S) :: S
	BaseComponent.constructor(self, inst)
	return self
end

function S.onStart(self: S)
	self._tweenCleanup = Tween.tween(self.instance, { Rotation = 360 }, {
		time = ROTATION_DURATION,
		style = ROTATION_STYLE,
		direction = ROTATION_DIRECTION,
		repeatCount = -1,
	})
end

--/ /-----------------------------------------------/ /--

function S.destroy(self: S)
	if self._tweenCleanup then
		self._tweenCleanup()
		self._tweenCleanup = nil
	end

	BaseElement.destroy(self)
end

return Component(script.Name, S, { ancestorWhiteList = { workspace.Game, Players.LocalPlayer } })
