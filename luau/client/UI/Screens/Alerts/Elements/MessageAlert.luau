local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseElement = require(ReplicatedStorage.Shared.UI.Elements.BaseElement)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local MA = setmetatable({}, BaseElement)
MA.__index = MA

export type MA = typeof(MA) & BaseElement.BaseElement<TextLabel> & {
	uiscale: UIScale,
}

local SHOW_OPTIONS = {
	time = 0.2,
	style = Enum.EasingStyle.Back,
	direction = Enum.EasingDirection.Out,
}
local HIDE_OPTIONS = {
	time = 0.2,
	style = Enum.EasingStyle.Back,
	direction = Enum.EasingDirection.In,
}

function MA.new(text: string, color: Color3): MA
	local self = setmetatable({}, MA) :: MA
	BaseElement.constructor(self, script.Name)
	self.element.Text = text
	self.element.TextColor3 = color
	self.uiscale = self.element:FindFirstChildOfClass("UIScale")
	self.uiscale.Scale = 0
	return self
end

--/ /-----------------------------------------------/ /--

function MA.show(self: MA)
	Tween.tween(self.uiscale, { Scale = 1 }, SHOW_OPTIONS)
end

function MA.hide(self: MA)
	Tween.tween(self.uiscale, { Scale = 0 }, HIDE_OPTIONS, function()
		self.element:Destroy()
	end)
end

return MA :: MA
