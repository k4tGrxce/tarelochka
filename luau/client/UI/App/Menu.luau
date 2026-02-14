local BaseFrame = require(script.Parent.BaseFrame)

local M = setmetatable({}, BaseFrame)

export type M = BaseFrame.BaseFrame & typeof(M) & {}

function M.init(self: M)
	BaseFrame.constructor(self, script.Name)
end

function M.start(self: M)
	self:_scheduleShow()
end

--/ /-----------------------------------------------/ /--

function M.hide(self: M)
	BaseFrame.hide(self, self:_calcHiddenPos())
end

function M._calcHiddenPos(self: M): UDim2
	return UDim2.fromScale(0 - self._startSize.X.Scale, self._startPosition.Y.Scale)
end

function M._scheduleShow(self: M)
	self.frame.Position = self:_calcHiddenPos()
	self:show()
end

return M :: M
