local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseElement = require(ReplicatedStorage.Shared.UI.Elements.BaseElement)
local CurrencyConfigs = require(ReplicatedStorage.Shared.Configs.CurrencyConfigs)
local Formatting = require(ReplicatedStorage.Shared.Packages.Formatting)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local F = setmetatable({}, BaseElement)
F.__index = F

export type F = BaseElement.BaseElement<Frame> & typeof(F) & {
	icon: ImageLabel,
	shadow: ImageLabel,
	sunrays: ImageLabel,
	counter: TextLabel,
}

local TTL = 3
local TTHide = 0.3
local TTShow = 0.5

function F.new()
	local self = setmetatable({}, F) :: F
	BaseElement.constructor(self, script.Name)
	self.icon = self.element:FindFirstChild("Icon", true)
	self.shadow = self.element:FindFirstChild("Shadow", true)
	self.sunrays = self.element:FindFirstChild("Sunrays", true)
	self.counter = self.element:FindFirstChild("Counter", true)
	return self
end

function F.configure(self: F, currency: string, value: number)
	local config = CurrencyConfigs[currency]
	if not config then
		return
	end

	self.icon.Image = config.Image
	self.shadow.Image = self.icon.Image
	self.counter.TextColor3 = config.AccentColor
	self.counter.Text = "0"
	self:_updateCount(value)
end

--/ /-----------------------------------------------/ /--

function F.hide(self: F, time: number?)
	local opts = {
		time = time or TTHide,
	}

	Tween.tween(self.icon, { ImageTransparency = 1 }, opts)
	Tween.tween(self.shadow, { ImageTransparency = 1 }, opts)
	Tween.tween(self.sunrays, { ImageTransparency = 1 }, opts)
	Tween.tweenText(self.counter, { TextTransparency = 1 }, opts)

	Tween.tween(self.element, { Size = UDim2.fromScale(0, 0) }, {
		time = time or TTHide,
		style = Enum.EasingStyle.Back,
		direction = Enum.EasingDirection.In,
	})
end

function F.show(self: F)
	local opts = {
		time = TTShow,
	}

	Tween.tween(self.icon, { ImageTransparency = 0 }, opts)
	Tween.tween(self.shadow, { ImageTransparency = 0 }, opts)
	Tween.tween(self.sunrays, { ImageTransparency = 0 }, opts)
	Tween.tweenText(self.counter, { TextTransparency = 0 }, opts)

	Tween.tween(self.element, { Size = self._startSize }, {
		time = TTShow,
		style = Enum.EasingStyle.Back,
		direction = Enum.EasingDirection.Out,
	})
end

function F.push(self: F)
	self:show()
	task.delay(TTL, self._hideAndDestroy, self)
end

--/ /-----------------------------------------------/ /--

function F._hideAndDestroy(self: F)
	self:hide()
	task.delay(TTHide, self.destroy, self)
end

function F._updateCount(self: F, count: number)
	Tween.tweenByValue(Instance.new("IntValue"), 0, count, function(value)
		self.counter.Text = Formatting.abbreviate(value)
	end)
end

return table.freeze(F) :: F
