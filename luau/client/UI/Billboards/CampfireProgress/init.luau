local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")

local BaseBillboard = require(ReplicatedStorage.Shared.UI.Billboards.BaseBillboard)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local CampfireProgress = setmetatable({}, BaseBillboard)
CampfireProgress.__index = CampfireProgress

export type CampfireProgress = typeof(CampfireProgress) & BaseBillboard.BaseBillboard & {
	canvas: CanvasGroup,
	counter: TextLabel,
	label: TextLabel,
	progress: Frame,
	additionProgress: Frame,
	_updateProgressTask: thread?,
}

local SMOOTH_SPEED = 1.25 -- скорость догоняния в секунду

function CampfireProgress.new(): CampfireProgress
	local self = setmetatable({}, CampfireProgress) :: CampfireProgress
	BaseBillboard.constructor(self, script.Name)

	self.targetProcent = 0
	self.currentProcent = 0

	self.canvas = self.gui:FindFirstChildOfClass("CanvasGroup")
	self.counter = self.canvas:FindFirstChild("Counter", true)
	self.label = self.canvas:FindFirstChild("Label", true)

	self.progress = self.canvas:FindFirstChild("Progress", true)
	self.progress.Size = UDim2.fromScale(0, self.progress.Size.Y.Scale)

	self.additionProgress = self.canvas:FindFirstChild("AdditionProgress", true)
	self.additionProgress.Size = UDim2.fromScale(0, self.additionProgress.Size.Y.Scale)

	local oldProcent = 0
	self.scope:add(Signals.Campfire.FuelChanged:Connect(function(_, progress)
		local increased = progress > oldProcent
		oldProcent = progress

		self:updateProgressBar(progress, increased)
		self:updateProgressCounter(progress)
	end))

	self.scope:add(Signals.Campfire.LevelChanged:Connect(function(level)
		self:updateLabel(`FIRE LEVEL {level}.`)
	end))

	self.scope:add(RunService.Heartbeat:Connect(function(dt)
		self:updateSmoothProgress(dt)
	end))

	return self
end

--/ /-----------------------------------------------/ /--

function CampfireProgress.updateSmoothProgress(self: CampfireProgress, dt: number)
	if self.currentProcent == self.targetProcent then
		return
	end

	local diff = self.targetProcent - self.currentProcent
	local step = diff * math.min(dt * SMOOTH_SPEED, 1)

	self.currentProcent += step

	self.progress.Size = UDim2.fromScale(self.currentProcent, self.progress.Size.Y.Scale)
end

function CampfireProgress.updateProgressBar(self: CampfireProgress, procent: number, increased: boolean)
	self.additionProgress.Size = UDim2.fromScale(procent, self.additionProgress.Size.Y.Scale)

	if increased then
		self.targetProcent = procent
	else
		self.currentProcent = procent
		self.progress.Size = UDim2.fromScale(procent, self.progress.Size.Y.Scale)
	end
end

function CampfireProgress.updateProgressCounter(self: CampfireProgress, procent: number)
	self.counter.Text = `{math.floor(procent * 100)}/100`
end

function CampfireProgress.updateLabel(self: CampfireProgress, text: string)
	self.label.Text = text
end

--/ /-----------------------------------------------/ /--

function CampfireProgress.show(self: CampfireProgress)
	Tween.tween(self.canvas, { GroupTransparency = 0 })
end

function CampfireProgress.hide(self: CampfireProgress)
	Tween.tween(self.canvas, { GroupTransparency = 1 })
end

return CampfireProgress :: CampfireProgress
