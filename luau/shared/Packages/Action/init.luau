local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

if RunService:IsServer() then
	return {} :: Action
end

local InputCategorizer = require(script.InputCategorizer)
local InputCategory = require(script.Data.InputCategory)
local InputDisplay = require(script.InputDisplay)
local Positioning = require(script.Positioning)
local UIFactory = require(script.UIFactory)

local assets = ReplicatedStorage:WaitForChild("Assets")
local actionGui = assets:WaitForChild("UI"):WaitForChild("ActionInstances"):FindFirstChild("ActionGui") :: Frame

type Binding = {
	Connections: { RBXScriptConnection },
	KeyboardAndMouseInput: Enum.KeyCode | Enum.UserInputType,
	GamepadInput: (Enum.KeyCode | Enum.UserInputType)?,
	Frame: Frame?,
}

local Action = {}
Action.__index = Action

export type Action = typeof(Action) & {
	_bindings: { [string]: Binding },
}

function Action.new()
	local self = setmetatable({}, Action)
	self._bindings = {}
	self:_initialize()
	return self
end

function Action.isBound(self: Action, actionName: string): boolean
	return self._bindings[actionName] ~= nil
end

function Action.bind(
	self: Action,
	actionName: string,
	onBegin: () -> any,
	keyboardAndMouseInput: Enum.KeyCode | Enum.UserInputType,
	gamepadInput: (Enum.KeyCode | Enum.UserInputType)?,
	onEnd: (() -> any)?,
	displayOrder: number?
)
	if self._bindings[actionName] ~= nil then
		warn(`[{script.Name}] {actionName} is already bound`)
		return
	end

	local lastInputCategory = InputCategorizer:getLastInputCategory()
	if keyboardAndMouseInput == Enum.UserInputType.MouseButton1 and lastInputCategory == "Touch" then
		keyboardAndMouseInput = Enum.UserInputType.Touch
	end

	local binding: Binding = {
		Connections = {},
		KeyboardAndMouseInput = keyboardAndMouseInput,
		GamepadInput = gamepadInput,
		Frame = nil,
	}

	local frame = UIFactory.createActionFrame(actionName, displayOrder or 0)
	frame.Parent = actionGui:WaitForChild("ListFrame") :: Frame
	binding.Frame = frame

	self:_updateInputDisplay(binding, lastInputCategory)

	local function callbackWrapper(innerName: string, state: Enum.UserInputState, _: InputObject)
		if innerName == actionName and binding.Frame then
			local actionLabel = (binding.Frame:WaitForChild("ContentFrame") :: Frame):WaitForChild("ActionLabel") :: ImageLabel
			actionLabel.ImageColor3 = (state == Enum.UserInputState.Begin) and Color3.fromRGB(136, 136, 136) or Color3.new(1, 1, 1)
		end

		if state == Enum.UserInputState.Begin then
			onBegin()
		elseif state == Enum.UserInputState.End and onEnd then
			onEnd()
		end
	end

	-- Touch fallback button (если он есть в шаблоне)
	local touchButton = frame:FindFirstChild("TouchButton") :: ImageButton?
	if touchButton then
		table.insert(
			binding.Connections,
			touchButton.InputBegan:Connect(function(obj)
				if obj.UserInputType == Enum.UserInputType.Touch then
					callbackWrapper(actionName, Enum.UserInputState.Begin, obj)
				end
			end)
		)
		table.insert(
			binding.Connections,
			touchButton.InputEnded:Connect(function(obj)
				if obj.UserInputType == Enum.UserInputType.Touch then
					callbackWrapper(actionName, Enum.UserInputState.End, obj)
				end
			end)
		)
	end

	local inputs = {}
	table.insert(inputs, keyboardAndMouseInput)
	if gamepadInput ~= nil then
		table.insert(inputs, gamepadInput)
	end

	ContextActionService:BindAction(actionName, function(name, state, inputObj)
		callbackWrapper(name, state, inputObj)
		return Enum.ContextActionResult.Pass
	end, false, table.unpack(inputs))

	self._bindings[actionName] = binding
end

function Action.unbind(self: Action, actionName: string)
	local binding = self._bindings[actionName]
	if binding then
		for _, c in ipairs(binding.Connections) do
			c:Disconnect()
		end
		if binding.Frame then
			binding.Frame:Destroy()
			binding.Frame = nil
		end
		self._bindings[actionName] = nil
	end
	ContextActionService:UnbindAction(actionName)
end

--/ /-----------------------------------------------/ /--

function Action._updateInputDisplay(_: Action, binding: Binding, category: string)
	if not binding.Frame then
		return
	end
	local inputFrame = binding.Frame:FindFirstChild("ContentFrame")
	if inputFrame then
		inputFrame = (inputFrame :: Instance):FindFirstChild("InputFrame")
	end
	if not inputFrame then
		return
	end

	local old = (inputFrame :: Instance):FindFirstChild("ButtonDisplayFrame")
	if old then
		old:Destroy()
	end

	local chosen: (Enum.KeyCode | Enum.UserInputType)?
	if category == InputCategory.KeyboardAndMouse then
		chosen = binding.KeyboardAndMouseInput
	elseif category == InputCategory.Gamepad then
		chosen = binding.GamepadInput
	else
		chosen = Enum.UserInputType.Touch
	end
	if not chosen then
		return
	end

	local display = InputDisplay.getButtonDisplay(chosen, category)
	display.Parent = inputFrame :: Instance

	local touchButton = binding.Frame:FindFirstChild("TouchButton") :: ImageButton?
	if touchButton then
		touchButton.Visible = (category == InputCategory.Touch)
	end
end

function Action._initialize(self: Action)
	InputCategorizer.LastInputCategoryChanged:Connect(function(category)
		for _, b in pairs(self._bindings) do
			self:_updateInputDisplay(b, category)
		end
	end)
	Positioning.initialize()
end

return Action.new()
