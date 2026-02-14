local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseUI = require(ReplicatedStorage.Shared.UI.BaseUI)
local Logger = require(ReplicatedStorage.Shared.Packages.Logger)

local log = Logger.new(script.Name)

local elements = ReplicatedStorage:FindFirstChild("Assets"):FindFirstChild("UI"):FindFirstChild("Elements")

local BaseElement = setmetatable({}, BaseUI)
BaseElement.__index = BaseElement

type BaseUI<T> = BaseUI.BaseUI<T>

export type BaseElement<T> = BaseUI<T> & typeof(BaseElement) & {
	element: T,
	_startPosition: UDim2,
	_startSize: UDim2,
}

--/ /-----------------------------------------------/ /--

local function cloneElement(name: string): GuiObject
	local element = elements:FindFirstChild(name, true)
	if not element then
		return log:error(`Missing "{name}" element!`)
	end

	return element:Clone()
end

--/ /-----------------------------------------------/ /--

function BaseElement.constructor(self: BaseElement<GuiObject>, name: string): BaseElement<GuiObject>
	BaseUI.constructor(self, cloneElement(name))

	self.element = self.gui
	self._startPosition = self.element.Position
	self._startSize = self.element.Size
	return self
end

function BaseElement.setPosition(self: BaseElement<GuiObject>, position: UDim2): BaseElement<GuiObject>
	self._startPosition = position
	self.element.Position = position
	return self
end

function BaseElement.setSize(self: BaseElement<GuiObject>, size: UDim2): BaseElement<GuiObject>
	self._startSize = size
	self.element.Size = size
	return self
end

function BaseElement.setVisible(self: BaseElement<GuiObject>, visible: boolean): BaseElement<GuiObject>
	self.element.Visible = visible
	return self
end

function BaseElement.setLayoutOrder(self: BaseElement<GuiObject>, order: number): BaseElement<GuiObject>
	self.element.LayoutOrder = order
	return self
end

function BaseElement.setAnchorPoint(self: BaseElement<GuiObject>, anchorPoint: Vector2)
	self.element.AnchorPoint = anchorPoint
	return self
end

return table.freeze(BaseElement) :: BaseElement<GuiObject>
