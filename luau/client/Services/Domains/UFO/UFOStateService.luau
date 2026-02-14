local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)
local UFOUtils = require(ReplicatedStorage.Shared.Utils.UFOUtils)

local USS = {}
USS._states = {} :: { [string]: UFOState }
USS.StateChanged = Signal.new() :: Signal.Signal<string, UFOState, string, any>

export type UFOState = UFOUtils.UFOState

export type USS = typeof(USS) & {
	networker: Networker.Client,
}

function USS.init(self: USS)
	self.networker = Networker.Client.new(script.Name, self, {
		{
			Handler = self._updateState,
		},
	})
end

function USS.start(self: USS)
	Observers.observeTag(Tags.UFO, function(ufo)
		local ufoId = ufo:GetAttribute("Id")
		if not ufoId then
			return
		end

		self._states[ufoId] = self:getState(ufoId)
		return function()
			self._states[ufoId] = nil
		end
	end)
end

--/ /-----------------------------------------------/ /--

function USS.getState(self: USS, ufoId: string): UFOState?
	local state = self._states[ufoId]
	if not state then
		state = self.networker:fetch("_fetchState", ufoId)
		self._states[ufoId] = state
	end
	return state
end

--/ /-----------------------------------------------/ /--

function USS._updateState(self: USS, ufoId: string, key: string, value: any)
	local state = self:getState(ufoId)
	if state and state[key] then
		state[key] = value
		self.StateChanged:Fire(ufoId, state, key, value)
	end
end

return Service(script.Name, USS) :: USS
