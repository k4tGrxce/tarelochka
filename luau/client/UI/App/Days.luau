local Lighting = game:GetService("Lighting")
local ReplicatedFirst = game:GetService("ReplicatedFirst")

local BaseFrame = require(script.Parent.BaseFrame)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local D = setmetatable({}, BaseFrame)
D._previousDay = 1

export type D = typeof(D) & BaseFrame.BaseFrame & {
	_previousDay: number,
	counter: TextLabel,
}

function D.init(self: D)
	BaseFrame.constructor(self, script.Name)
	self.counter = self.frame:FindFirstChild("Counter", true)
end

function D.start(self: D)
	self:_scheduleShow()

	Lighting:GetAttributeChangedSignal("Day"):Connect(function()
		local day = Lighting:GetAttribute("Day") or 1
		self:_updateCount(day)
	end)
end

function D.hide(self: D)
	BaseFrame.hide(self, self:_calcHiddenPos())
end

function D._calcHiddenPos(self: D): UDim2
	return UDim2.fromScale(self._startPosition.X.Scale, 0 - self._startSize.Y.Scale)
end

function D._scheduleShow(self: D)
	self.frame.Position = self:_calcHiddenPos()

	self:show()
end

function D._updateCount(self: D, count: number)
	Tween.tweenByValue(Instance.new("IntValue"), self._previousDay, count, function(day)
		self.counter.Text = `Day {day}`
	end)

	self._previousDay = count
end

return D :: D
