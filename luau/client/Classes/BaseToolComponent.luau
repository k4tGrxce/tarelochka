local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Action = require(ReplicatedStorage.Shared.Packages.Action)
local Animationer = require(ReplicatedStorage.Shared.Packages.Animationer)
local BaseComponent = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseComponent)
local ComponentUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ComponentUtils)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)

local BTC = setmetatable({}, BaseComponent)
BTC.__index = BTC

export type BaseToolComponent<A> = typeof(BTC) & ComponentUtils.Component<A, Tool> & {
	_actionsBinded: boolean,
	root: BasePart,
	animationer: Animationer.Animationer,
}

local USE_ACTION_NAME = "Use"
local USE_ACTION_KEYCODE = Enum.UserInputType.MouseButton1
local USE_ACTION_GAMEPAD = Enum.KeyCode.ButtonA

--/ /-----------------------------------------------/ /--

local function waitPrimary(model: Model): BasePart
	while not model.PrimaryPart do
		model:GetPropertyChangedSignal("PrimaryPart"):Wait()
	end
	return model.PrimaryPart :: BasePart
end

--/ /-----------------------------------------------/ /--

function BTC.constructor(self: BaseToolComponent<{}>, inst: Instance): BaseToolComponent<{}>
	BaseComponent.constructor(self, inst)
	self._actionsBinded = false

	self.root = waitPrimary(self.instance)

	local toolType = self.instance:GetAttribute("Type")
	self:attach(Observers.observeLocalCharacter(function(character)
		if self.animationer then
			self.animationer:destroy()
		end

		local animator = character:FindFirstChildWhichIsA("Animator", true)
		self.animationer = Animationer.new(animator, { toolType })
	end))

	self:connect(self.instance.Activated:Connect(function()
		self:_tryExecute("onActivated")
	end))
	self:connect(self.instance.Deactivated:Connect(function()
		self:_tryExecute("onDeactivated")
	end))
	self:connect(self.instance.Equipped:Connect(function()
		self:_tryExecute("onEquipped")
	end))
	self:connect(self.instance.Unequipped:Connect(function()
		self:_tryExecute("onUnequipped")
	end))

	return self
end

--/ /-----------------------------------------------/ /--

function BTC._bindActions(self: BaseToolComponent<{}>)
	if self._actionsBinded then
		return
	end
	self._actionsBinded = true

	Action:bind(USE_ACTION_NAME, function()
		self.instance:Activate()
	end, USE_ACTION_KEYCODE, USE_ACTION_GAMEPAD)
end

function BTC._unbindActions(self: BaseToolComponent<{}>)
	if not self._actionsBinded then
		return
	end
	self._actionsBinded = false

	Action:unbind(USE_ACTION_NAME)
end

function BTC._tryExecute(self: BaseToolComponent<{}>, funcName: string)
	local func = (self :: any)[funcName]
	if func and typeof(func) == "function" then
		func(self)
	end
end

return BTC
