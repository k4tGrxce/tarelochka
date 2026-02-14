local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseElement = require(ReplicatedStorage.Shared.UI.Elements.BaseElement)
local CurrencyConfigs = require(ReplicatedStorage.Shared.Configs.CurrencyConfigs)
local Formatting = require(ReplicatedStorage.Shared.Packages.Formatting)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local CC = setmetatable({}, BaseElement)
CC.__index = CC

export type CC = BaseElement.BaseElement<Frame> & typeof(CC) & {
	_count: number,

	icon: ImageLabel,
	shadow: ImageLabel,
	counter: TextLabel,
}

function CC.new()
	local self = setmetatable({}, CC) :: CC
	BaseElement.constructor(self, script.Name)
	self._count = -1

	self.icon = self.element:FindFirstChild("Icon", true)
	self.shadow = self.element:FindFirstChild("Shadow", true)
	self.counter = self.element:FindFirstChild("Counter", true)

	return self
end

--/ /-----------------------------------------------/ /--

function CC.configure(self: CC, currency: string, value: number?)
	local config = CurrencyConfigs[currency]
	if not config then
		return
	end

	self.icon.Image = config.Image
	self.shadow.Image = config.Image
	self.counter.TextColor3 = config.AccentColor

	self:updateCount(value or 0)
end

function CC.updateCount(self: CC, count: number)
	Tween.tweenByValue(Instance.new("IntValue"), self._count, count, function(value)
		self.counter.Text = Formatting.abbreviate(math.floor(value))
	end)

	self._count = count
end

return table.freeze(CC) :: CC
