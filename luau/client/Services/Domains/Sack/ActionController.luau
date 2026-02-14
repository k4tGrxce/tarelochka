local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")

local Action = require(ReplicatedStorage.Shared.Packages.Action)
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)

local selectedModel: Model? = nil
local bindedAction: string? = nil

local holding = false
local holdStartTime = 0
local dropCooldown = 0
local dropConn: RBXScriptConnection? = nil

local AC = {}
AC.Collect = Signal.new()
AC.Drop = Signal.new()

local COLLECT_ACTION_NAME = "Collect"
local COLLECT_ACITON_KEYCODE = Enum.KeyCode.F
local COLLECT_ACTION_GAMEPAD = Enum.KeyCode.ButtonB

local DROP_ACTION_NAME = "Drop"
local DROP_ACTION_KEYCODE = Enum.KeyCode.F
local DROP_ACTION_GAMEPAD = Enum.KeyCode.ButtonB

local HOLD_TIME_TO_DROP = 2 -- сколько нужно удерживать F, чтобы начать выбрасывать
local DROP_INTERVAL = 0.1 -- интервал между выбросами, пока F удерживается

export type AC = typeof(AC) & {}

function AC.init(self: AC)
	Signals.Selection.ModelChanged:Connect(function(model)
		if model and model:HasTag(Tags.Storable) then
			selectedModel = model
		else
			selectedModel = nil
		end

		self:_updateActions()
	end)
end

--/ /-----------------------------------------------/ /--

function AC._collect(self: AC)
	if selectedModel then
		self.Collect:Fire(selectedModel)
	end
end

function AC._drop(self: AC)
	if not selectedModel then
		self.Drop:Fire()
	end
end

--/ /-----------------------------------------------/ /--

function AC._updateActions(self: AC)
	self:_unbind(COLLECT_ACTION_NAME)
	self:_unbind(DROP_ACTION_NAME)
	bindedAction = nil

	if selectedModel then
		self:_bindCollect()
	else
		self:_bindDrop()
	end
end

function AC._bindCollect(self: AC)
	if bindedAction == COLLECT_ACTION_NAME then
		return
	end
	bindedAction = COLLECT_ACTION_NAME

	Action:bind(COLLECT_ACTION_NAME, function()
		self:_collect()
	end, COLLECT_ACITON_KEYCODE, COLLECT_ACTION_GAMEPAD)
end

function AC._bindDrop(self: AC)
	if bindedAction == DROP_ACTION_NAME then
		return
	end
	bindedAction = DROP_ACTION_NAME

	local function onBegin()
		holding = true
		holdStartTime = tick()
		dropCooldown = 0

		self:_drop()

		if dropConn then
			return
		end

		dropConn = RunService.Heartbeat:Connect(function(dt)
			if not holding then
				return
			end

			local heldTime = tick() - holdStartTime
			if heldTime < HOLD_TIME_TO_DROP then
				return
			end

			dropCooldown -= dt
			if dropCooldown <= 0 then
				dropCooldown = DROP_INTERVAL
				self:_drop()
			end
		end)
	end

	local function onEnd()
		holding = false
		holdStartTime = 0
		dropCooldown = 0

		if dropConn then
			dropConn:Disconnect()
			dropConn = nil
		end
	end

	Action:bind(DROP_ACTION_NAME, onBegin, DROP_ACTION_KEYCODE, DROP_ACTION_GAMEPAD, onEnd)
end

function AC._unbind(_: AC, name: string)
	Action:unbind(name)
	if bindedAction == name then
		bindedAction = nil
	end
end

return AC :: AC
