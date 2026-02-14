local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

if RunService:IsServer() then
	return {} :: UIFactory
end

local instances = ReplicatedStorage:FindFirstChild("Assets"):FindFirstChild("UI"):FindFirstChild("ActionInstances")

local UIFactory = {}

export type UIFactory = typeof(UIFactory)

function UIFactory.createActionFrame(actionName: string, displayOrder: number?): Frame
	local actionFrame = (instances:WaitForChild("ActionFrame") :: Frame):Clone()
	local contentFrame = actionFrame:WaitForChild("ContentFrame") :: Frame
	local label = contentFrame:WaitForChild("ActionLabel") :: ImageLabel
	(label:WaitForChild("Label") :: TextLabel).Text = actionName
	actionFrame.LayoutOrder = displayOrder or 0
	return actionFrame
end

function UIFactory.cloneTemplate(name: string): GuiObject
	return (instances:WaitForChild(name) :: GuiObject):Clone()
end

function UIFactory.createTouchIcon(): ImageLabel
	return UIFactory.cloneTemplate("TouchImageLabel") :: ImageLabel
end

function UIFactory.createGamepadIcon(image: string): ImageLabel
	local icon = UIFactory.cloneTemplate("GamepadImageLabel") :: ImageLabel
	icon.Image = image
	return icon
end

function UIFactory.createMouseIcon(image: string): ImageLabel
	local icon = UIFactory.cloneTemplate("MouseImageLabel") :: ImageLabel
	icon.Image = image
	return icon
end

function UIFactory.createKeyboardIcon(image: string): ImageLabel
	local icon = UIFactory.cloneTemplate("KeyboardImageLabel") :: ImageLabel
	icon.Image = image
	return icon
end

function UIFactory.createKeyboardText(text: string, size: number): TextLabel
	local label = UIFactory.cloneTemplate("KeyboardTextLabel") :: TextLabel
	label.Text = text
	label.TextSize = size
	return label
end

function UIFactory.createKeyboardBorder(): ImageLabel
	return UIFactory.cloneTemplate("KeyboardBorderImage") :: ImageLabel
end

return table.freeze(UIFactory)
