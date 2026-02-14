local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

if RunService:IsServer() then
	return {} :: InputCategorizer
end

local InputCategory = require(script.Parent.Data.InputCategory)
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)

type InputCategoryType = "KeyboardAndMouse" | "Gamepad" | "Touch" | "Unknown"

local InputCategorizer = {}
InputCategorizer.__index = InputCategorizer

export type InputCategorizer = typeof(InputCategorizer) & {
	LastInputCategoryChanged: Signal.Signal<InputCategoryType>,
}

function InputCategorizer.new()
	local self = setmetatable({}, InputCategorizer)

	self._lastInputCategory = "Unknown" :: InputCategoryType
	self._initialized = false
	self.LastInputCategoryChanged = Signal.new()

	self:_initialize()
	return self
end

function InputCategorizer:getLastInputCategory(): InputCategoryType
	return self._lastInputCategory
end

--/ /-----------------------------------------------/ /--

function InputCategorizer:_initialize()
	if self._initialized then
		return
	end

	UserInputService.LastInputTypeChanged:Connect(function(inputType)
		self:_onInputTypeChanged(inputType)
	end)

	local defaultCategory = self:_getDefaultInputCategory()
	self:_setLastInputCategory(defaultCategory)

	self._initialized = true
end

function InputCategorizer:_setLastInputCategory(inputCategory: InputCategoryType)
	if self._lastInputCategory ~= inputCategory then
		self._lastInputCategory = inputCategory
		self.LastInputCategoryChanged:Fire(inputCategory)
	end
end

function InputCategorizer:_getCategoryOfInputType(
	inputType: Enum.UserInputType
): InputCategoryType
	local name = inputType.Name

	if
		inputType == Enum.UserInputType.Keyboard
		or string.find(name, "Mouse", 1, true)
	then
		return InputCategory.KeyboardAndMouse
	elseif string.find(name, "Gamepad", 1, true) then
		return InputCategory.Gamepad
	elseif inputType == Enum.UserInputType.Touch then
		return InputCategory.Touch
	else
		return InputCategory.Unknown
	end
end

function InputCategorizer:_onInputTypeChanged(inputType: Enum.UserInputType)
	local category = self:_getCategoryOfInputType(inputType)
	if category ~= InputCategory.Unknown then
		self:_setLastInputCategory(category)
	end
end

function InputCategorizer:_getDefaultInputCategory(): InputCategoryType
	local lastInputType = UserInputService:GetLastInputType()
	local lastCategory = self:_getCategoryOfInputType(lastInputType)
	if lastCategory ~= InputCategory.Unknown then
		return lastCategory
	end

	if UserInputService.KeyboardEnabled and UserInputService.MouseEnabled then
		return InputCategory.KeyboardAndMouse
	elseif UserInputService.TouchEnabled then
		return InputCategory.Touch
	elseif UserInputService.GamepadEnabled then
		return InputCategory.Gamepad
	else
		warn(`[{script.Name}] No input devices detected!`)
		return InputCategory.Unknown
	end
end

return InputCategorizer.new()
