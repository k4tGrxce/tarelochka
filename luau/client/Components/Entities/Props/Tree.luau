local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseComponent = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseComponent)
local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)
local ComponentUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ComponentUtils)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local T = setmetatable({}, BaseComponent)
T.__index = T

export type T = typeof(T) & ComponentUtils.Component<{}, Model> & {
	_startCFrame: Vector3,
}

local GROWTH_DELAY_RANGE = { 1, 3 }
local GROWTH_TWEEN_OPTIONS = {
	time = 1,
	style = Enum.EasingStyle.Quart,
	direction = Enum.EasingDirection.InOut,
}

function T.new(inst: Instance): T
	local self = setmetatable({}, T) :: T
	BaseComponent.constructor(self, inst)
	self._startCFrame = self.instance:GetPivot()

	self:pivotDown()
	self:setTransparency(1)

	local delay = math.random(GROWTH_DELAY_RANGE[1], GROWTH_DELAY_RANGE[2])
	task.delay(delay, function()
		self:setTransparency(0)
		self:animateGrowth()
	end)

	return self
end

--/ /-----------------------------------------------/ /--

function T.pivotDown(self: T)
	local root = self.instance.PrimaryPart
	if not root then
		return
	end

	local size = root.Size
	local downCFrame = CFrame.new(root.Position - Vector3.new(0, size.Y, 0))
	self.instance:PivotTo(downCFrame)
end

function T.setTransparency(self: T, transp: number)
	Tween.tweenAllParts(self.instance, { Transparency = transp }, {
		time = transp >= 1 and 0 or 0.5,
	})
end

function T.animateGrowth(self: T)
	Tween.tweenByValue(Instance.new("CFrameValue"), self.instance:GetPivot(), self._startCFrame, function(cframe)
		self.instance:PivotTo(cframe)
	end, GROWTH_TWEEN_OPTIONS)
end

return Component(script.Name, T, { ancestorWhiteList = { workspace.Game } })
