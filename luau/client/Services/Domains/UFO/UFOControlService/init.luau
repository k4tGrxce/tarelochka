local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local ActiveUFOContext = require(StarterPlayer.StarterPlayerScripts.Client.Contexts.ActiveUFOContext)
local InputSender = require(script.InputSender)
local InputState = require(script.InputState)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)
local UFOActionBindings = require(script.UFOActionBindings)
local UFOCamera = require(script.UFOCamera)
local UFOUtils = require(ReplicatedStorage.Shared.Utils.UFOUtils)

local UCS = {}
UCS._activeUFO = nil :: Model?

type InputState = UFOUtils.InputState

export type UCS = typeof(UCS) & {
	networker: Networker.Client,
	input: InputState,
	sender: InputSender.Sender,
}

--/ /-----------------------------------------------/ /--

local function toggleAction(state: InputState, name: string, input: Enum.UserInputState)
	if state[name] == nil then
		return
	end

	if input == Enum.UserInputState.Begin then
		state[name] = true
	elseif input == Enum.UserInputState.End then
		state[name] = false
	end
end

--/ /-----------------------------------------------/ /--

function UCS.init(self: UCS)
	self.networker = Networker.Client.new(script.Name, self, {
		{ Handler = self._onEntered },
		{ Handler = self._onExited },
	})

	self.input = InputState.create()
	self.sender = InputSender.new(self.networker, self.input, 0.10)
end

--/ /-----------------------------------------------/ /--

function UCS.getInput(self: UCS): InputState
	return self.input
end

--/ /-----------------------------------------------/ /--

function UCS._onEntered(self: UCS, ufo: Model)
	ActiveUFOContext:set(ufo)

	UFOCamera.set(ufo)
	UFOActionBindings.bind({
		Ascend = function(_, input)
			toggleAction(self.input, "Ascend", input)
		end,

		Descend = function(_, input)
			toggleAction(self.input, "Descend", input)
		end,

		Exit = function(_, input)
			if input == Enum.UserInputState.Begin then
				self.networker:fire("_exit")
			end
		end,

		Boost = function(_, input)
			toggleAction(self.input, "Boost", input)
		end,
	})

	self._activeUFO = ufo
	self.sender:send()

	Signals.UFO.Entered:Fire(ufo)
end

function UCS._onExited(self: UCS, ufo: Model)
	ActiveUFOContext:set(nil)

	UFOCamera.reset()
	UFOActionBindings.unbind()

	self._activeUFO = nil
	self.sender:stop()

	Signals.UFO.Exited:Fire(ufo)
end

return Service(script.Name, UCS) :: UCS
