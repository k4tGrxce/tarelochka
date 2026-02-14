local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Interval = require(ReplicatedStorage.Shared.Modules.Interval)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local UFOMovementInput = require(script.Parent.UFOMovementInput)
local UFOUtils = require(ReplicatedStorage.Shared.Utils.UFOUtils)

local Sender = {}
Sender.__index = Sender

type InputState = UFOUtils.InputState

export type Sender = typeof(Sender) & {
	_conn: RBXScriptConnection?,

	networker: Networker.Client,
	input: InputState,
	interval: number,
}

function Sender.new(networker: Networker.Client, inputState: InputState, interval: number): Sender
	local self = setmetatable({}, Sender)
	self._conn = nil
	self.networker = networker
	self.input = inputState
	self.interval = interval
	return self
end

--/ /-----------------------------------------------/ /--

function Sender.send(self: Sender)
	if self._conn then
		return
	end

	self._conn = Interval.onHeartbeat(self.interval, function()
		UFOMovementInput.updateAxes(self.input)
		self.networker:fire("_input", self.input)
	end)
end

function Sender.stop(self: Sender)
	if self._conn then
		self._conn:Disconnect()
		self._conn = nil
	end
end

return table.freeze(Sender) :: Sender
