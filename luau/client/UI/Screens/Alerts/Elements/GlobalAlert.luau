local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Auditor = require(ReplicatedStorage.Shared.Modules.Auditor)
local BaseElement = require(ReplicatedStorage.Shared.UI.Elements.BaseElement)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local GA = setmetatable({}, BaseElement)
GA.__index = GA

export type GA = typeof(GA) & BaseElement.BaseElement<CanvasGroup> & {
	paper: ImageLabel,
	label: TextLabel,
}

local GRAPHEMES_OPTIONS = {
	time = 2.5,
	style = Enum.EasingStyle.Linear,
}
local SHOW_OPTIONS = {
	time = 0.3,
	style = Enum.EasingStyle.Quad,
	direction = Enum.EasingDirection.InOut,
}
local HIDE_OPTIONS = {
	time = 0.3,
	style = Enum.EasingStyle.Quad,
	direction = Enum.EasingDirection.InOut,
}

function GA.new(text: string): GA
	local self = setmetatable({}, GA) :: GA
	BaseElement.constructor(self, script.Name)
	self.element.GroupTransparency = 1
	self.paper = self.element:FindFirstChild("Paper", true)
	self.label = self.element:FindFirstChild("Label", true)
	self.label.Text = text
	self.label.MaxVisibleGraphemes = 0
	return self
end

--/ /-----------------------------------------------/ /--

function GA.show(self: GA)
	Tween.tween(self.element, { GroupTransparency = 0 }, SHOW_OPTIONS)

	Tween.tweenByValue(Instance.new("IntValue"), self.label.MaxVisibleGraphemes, #self.label.Text, function(length)
		self.label.MaxVisibleGraphemes = length
		Auditor.play("KeyboardTyping")
	end, GRAPHEMES_OPTIONS)
end

function GA.hide(self: GA)
	Tween.tween(self.element, { GroupTransparency = 1 }, HIDE_OPTIONS, function()
		self.element:Destroy()
	end)
end

return GA :: GA
