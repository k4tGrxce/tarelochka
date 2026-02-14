local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseBillboard = require(ReplicatedStorage.Shared.UI.Billboards.BaseBillboard)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local PI = setmetatable({}, BaseBillboard)
PI.__index = PI

export type PI = typeof(PI) & BaseBillboard.BaseBillboard & {
	prompt: ProximityPrompt,
	canvas: CanvasGroup,
	button: TextButton,
	buttonText: TextLabel,
	objectText: TextLabel,
	actionText: TextLabel,
	progress: NumberValue,
	leftGradient: UIGradient,
	rightGradient: UIGradient,
}

local SHOW_DURATION = 0.2
local HIDE_DURATION = 0.2
local POPUP_DURATION = 0.3

local PROGRESS_HOLD_OPTIONS = {
	style = Enum.EasingStyle.Quad,
	direction = Enum.EasingDirection.InOut,
}

function PI.new(prompt: ProximityPrompt): PI
	local self = setmetatable({}, PI) :: PI
	BaseBillboard.constructor(self, script.Name)

	local model = prompt:FindFirstAncestorOfClass("Model")
	self.gui.Name = model and `Of {model.Name}` or self.gui.Name

	self.prompt = prompt
	self.canvas = self.gui:FindFirstChildWhichIsA("CanvasGroup", true)
	self.button = self.gui:FindFirstChild("Button", true)

	self.buttonText = self.gui:FindFirstChild("ButtonText", true)
	self.buttonText.Text = prompt.KeyboardKeyCode.Name

	self.objectText = self.gui:FindFirstChild("ObjectText", true)
	self.objectText.Text = prompt.ObjectText

	self.actionText = self.gui:FindFirstChild("ActionText", true)
	self.actionText.Text = prompt.ActionText

	self.progress = self.gui:FindFirstChild("Progress", true)
	self.scope:add(self.progress.Changed:Connect(function()
		self:onProgressChanged()
	end))

	self.leftGradient = self.gui:FindFirstChild("UILeftGradient", true)
	self.rightGradient = self.gui:FindFirstChild("UIRightGradient", true)

	self.scope:add(prompt.PromptShown:Connect(function()
		self:onShown()
	end))
	self.scope:add(prompt.PromptHidden:Connect(function()
		self:onHidden()
	end))

	if prompt.HoldDuration > 0 then
		self.scope:add(prompt.PromptButtonHoldBegan:Connect(function()
			self:onHoldBegan()
		end))
		self.scope:add(prompt.PromptButtonHoldEnded:Connect(function()
			self:onHoldEnded()
		end))
	else
		self.scope:add(self.button.Activated:Connect(function()
			self:popup()

			self.prompt:InputHoldBegin()
			task.delay(self.prompt.HoldDuration, function()
				self.prompt:InputHoldEnd()
			end)
		end))
		self.scope:add(self.prompt.Triggered:Connect(function()
			self:popup()
		end))
	end

	return self
end

function PI.show(self: PI)
	Tween.tween(self.canvas, { GroupTransparency = 0 }, { time = SHOW_DURATION })
	Tween.tween(self.canvas, {
		Size = UDim2.fromScale(1, 1),
	}, {
		time = SHOW_DURATION,
		style = Enum.EasingStyle.Back,
		direction = Enum.EasingDirection.Out,
	})
end

function PI.hide(self: PI)
	Tween.tween(self.canvas, { GroupTransparency = 1 }, { time = HIDE_DURATION })
	Tween.tween(self.canvas, {
		Size = UDim2.fromScale(0, 0),
	}, {
		time = HIDE_DURATION,
		style = Enum.EasingStyle.Back,
		direction = Enum.EasingDirection.In,
	})
end

function PI.popup(self: PI)
	Tween.popup(self.canvas, "Size", UDim2.fromScale(1, 1), UDim2.fromScale(1.1, 1.1), {
		time = POPUP_DURATION / 2,
		style = Enum.EasingStyle.Quad,
		direction = Enum.EasingDirection.Out,
	}, {
		time = POPUP_DURATION / 2,
		style = Enum.EasingStyle.Quad,
		direction = Enum.EasingDirection.In,
	})
end

--/ /-----------------------------------------------/ /--

function PI.onProgressChanged(self: PI)
	local angle = math.clamp(self.progress.Value * 360, 0, 360)
	self.leftGradient.Rotation = math.clamp(angle, 180, 360)
	self.rightGradient.Rotation = math.clamp(angle, 0, 180)
end

function PI.onHoldBegan(self: PI)
	Tween.tween(self.canvas, { Size = UDim2.fromScale(0.8, 0.8) })
	Tween.tween(self.progress, { Value = 1 }, {
		time = self.prompt.HoldDuration,
		style = PROGRESS_HOLD_OPTIONS.style,
		direction = PROGRESS_HOLD_OPTIONS.direction,
	})
end

function PI.onHoldEnded(self: PI)
	Tween.tween(self.canvas, { Size = UDim2.fromScale(1, 1) })
	Tween.tween(self.progress, { Value = 0 }, {
		time = 0.1,
		style = PROGRESS_HOLD_OPTIONS.style,
		direction = PROGRESS_HOLD_OPTIONS.direction,
	})
end

function PI.onShown(self: PI)
	self:show()
end

function PI.onHidden(self: PI)
	self:hide()
end

return PI :: PI
