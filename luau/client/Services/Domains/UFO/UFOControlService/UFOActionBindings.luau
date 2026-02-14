local CAS = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UFOUtils = require(ReplicatedStorage.Shared.Utils.UFOUtils)

local UAB = {}

type InputState = UFOUtils.InputState

type Callbacks = { [string]: (input: Enum.UserInputState) -> () }

local ACTION_EXIT = "UFO_Exit"
local ACTION_EXIT_KEYCODE = Enum.KeyCode.Space
local ACTION_EXIT_GAMEPAD = Enum.KeyCode.ButtonX

local ACTION_UP = "UFO_Ascend"
local ACTION_UP_KEYCODE = Enum.KeyCode.E
local ACTION_UP_GAMEPAD = Enum.KeyCode.ButtonA

local ACTION_DOWN = "UFO_Descend"
local ACTION_DOWN_KEYCODE = Enum.KeyCode.Q
local ACTION_DOWN_GAMEPAD = Enum.KeyCode.ButtonB

local ACTION_BOOST = "UFO_Boost"
local ACTION_BOOST_KEYCODE = Enum.KeyCode.LeftShift
local ACTION_BOOST_GAMEPAD = Enum.KeyCode.ButtonA

--/ /-----------------------------------------------/ /--

local function execute(callbacks: Callbacks, name: string, ...: any)
	if callbacks[name] then
		callbacks[name](...)
	end
end

--/ /-----------------------------------------------/ /--

function UAB.bind(callbacks: Callbacks)
	CAS:BindAction(ACTION_UP, function(...)
		execute(callbacks, "Ascend", ...)
	end, true, ACTION_UP_KEYCODE, ACTION_UP_GAMEPAD)

	CAS:BindAction(ACTION_DOWN, function(...)
		execute(callbacks, "Descend", ...)
	end, true, ACTION_DOWN_KEYCODE, ACTION_DOWN_GAMEPAD)

	CAS:BindAction(ACTION_EXIT, function(...)
		execute(callbacks, "Exit", ...)
	end, true, ACTION_EXIT_KEYCODE, ACTION_EXIT_GAMEPAD)

	CAS:BindAction(ACTION_BOOST, function(...)
		execute(callbacks, "Boost", ...)
	end, true, ACTION_BOOST_KEYCODE, ACTION_BOOST_GAMEPAD)
end

function UAB.unbind()
	CAS:UnbindAction(ACTION_UP)
	CAS:UnbindAction(ACTION_DOWN)
	CAS:UnbindAction(ACTION_EXIT)
	CAS:UnbindAction(ACTION_BOOST)
end

return table.freeze(UAB)
