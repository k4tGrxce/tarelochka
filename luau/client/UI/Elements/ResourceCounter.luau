local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseElement = require(ReplicatedStorage.Shared.UI.Elements.BaseElement)
local BaseResourceConfigs = require(ReplicatedStorage.Shared.Configs.BaseResourceConfigs)
local Formatting = require(ReplicatedStorage.Shared.Packages.Formatting)
local Items = require(ReplicatedStorage.Shared.Configs.Items)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local RS = setmetatable({}, BaseElement)
RS.__index = RS

type BaseResourceConfig = BaseResourceConfigs.BaseResourceConfig

export type RS = typeof(RS) & BaseElement.BaseElement<Frame> & {
	_resource: string,
	_resourceConfig: BaseResourceConfig,
	_count: number,

	icon: ImageLabel,
	shadow: ImageLabel,
	counter: TextLabel,
}

local NOT_ENOUGH_COLOR = Color3.fromRGB(255, 81, 0)
local ENOUGH_COLOR = Color3.fromRGB(170, 255, 0)

--/ /-----------------------------------------------/ /--

local function createSimpleResourceConfig(resource: string): BaseResourceConfig
	local itemConfig = Items[resource]
	return {
		Image = itemConfig and itemConfig.Image or "",
		LayoutOrder = 1,
	}
end

--/ /-----------------------------------------------/ /--

function RS.new(resource: string): RS
	local self = setmetatable({}, RS) :: RS
	BaseElement.constructor(self, script.Name)
	self._resource = resource
	self._resourceConfig = BaseResourceConfigs[resource :: any] or createSimpleResourceConfig(resource)
	self._count = 0

	self.icon = self:get("Icon")
	self.shadow = self:get("Shadow")
	self.counter = self:get("Counter")
	return self :: RS
end

--/ /-----------------------------------------------/ /--

function RS.configure(self: RS)
	self.icon.Image = self._resourceConfig.Image or ""
	self.shadow.Image = self.icon.Image
end

--/ /-----------------------------------------------/ /--

function RS.setCount(self: RS, count: number)
	if self._count == count then
		return
	end

	Tween.tweenByValue(Instance.new("IntValue"), self._count, count, function(value)
		self.counter.Text = Formatting.abbreviate(value)
	end)

	self._count = count
end

function RS.setColor(self: RS, color: Color3?)
	local currentColor = self.counter.TextColor3
	if color == currentColor then
		return
	end

	Tween.tween(self.counter, {
		TextColor3 = color or Color3.fromRGB(255, 255, 255),
	})
end

function RS.setEnough(self: RS, value: boolean?)
	if value == true then
		self:setColor(ENOUGH_COLOR)
	else
		self:setColor(NOT_ENOUGH_COLOR)
	end
end

return table.freeze(RS) :: RS
