local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")

local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local BF = {}
BF.__index = BF

type FrameInstance = Frame | CanvasGroup

export type BaseFrame = typeof(BF) & {
	app: ScreenGui,
	frame: FrameInstance,
	_startPosition: UDim2,
	_startSize: UDim2,

	onStart: ((self: BaseFrame) -> ())?,
	destroy: (self: BaseFrame) -> (),
}

--/ /-----------------------------------------------/ /--

local function waitApp(): ScreenGui
	return playerGui:WaitForChild("App")
end

local function waitFrame(app: ScreenGui, name: string): FrameInstance
	return app:WaitForChild(name) :: FrameInstance
end

--/ /-----------------------------------------------/ /--

function BF.constructor(self: BaseFrame, name: string): BaseFrame
	self.app = waitApp()
	self.frame = waitFrame(self.app, name)
	self._startPosition = self.frame.Position
	self._startSize = self.frame.Size
	return self
end

function BF.destroy(self: BaseFrame)
	if self.frame and self.frame.Parent ~= nil then
		self.frame:Destroy()
	end
end

function BF.hide(self: BaseFrame, hiddenPos: UDim2, time: number?)
	if not hiddenPos then
		return
	end

	Tween.tween(self.frame, { Position = hiddenPos }, {
		time = time or 1,
		style = Enum.EasingStyle.Back,
		direction = Enum.EasingDirection.In,
	})
end

function BF.show(self: BaseFrame, time: number?)
	Tween.tween(self.frame, { Position = self._startPosition }, {
		time = time or 1,
		style = Enum.EasingStyle.Back,
		direction = Enum.EasingDirection.Out,
	})
end

return table.freeze(BF) :: BaseFrame
