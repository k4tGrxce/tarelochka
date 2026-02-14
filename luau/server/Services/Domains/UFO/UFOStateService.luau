local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)
local Table = require(ReplicatedStorage.Shared.Modules.Table)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)
local UFOConfigs = require(ReplicatedStorage.Shared.Configs.UFOConfigs)
local UFOUtils = require(ReplicatedStorage.Shared.Utils.UFOUtils)

local log = Logger.new(script.Name)

local USS = {}
USS._states = {} :: { [string]: UFOState }
USS._proxies = {} :: { [string]: UFOState }
USS.StateChanged = Signal.new() :: Signal.Signal<string, UFOState, string, any>

type UFOConfig = UFOConfigs.UFOConfig

export type UFOState = UFOUtils.UFOState

export type USS = typeof(USS) & {
	networker: Networker.Server,
}

local REPLICATABLE_FIELDS = {
	CraftedReceipts = true,
	Gears = true,
}

--/ /-----------------------------------------------/ /--

local function isReplicatable(key: string): boolean
	return REPLICATABLE_FIELDS[key] or false
end

--/ /-----------------------------------------------/ /--

local function createDefaultState(config: UFOConfig): UFOState
	return {
		Fuel = config.FuelLimit,
		Stamina = config.Turbine.MaxStamina,
		CraftedReceipts = {},
		Gears = {},
	}
end

local function createObservableState(realState: UFOState, onChanged: (key: string, value: any) -> ()): UFOState
	local proxy = {}
	setmetatable(proxy, {
		__index = function(_, key)
			return realState[key]
		end,

		__newindex = function(_, key, value)
			local old = realState[key]
			if old == value then
				return
			end

			realState[key] = value
			onChanged(key, value)
		end,

		__pairs = function()
			return pairs(realState)
		end,
	})
	return proxy :: any
end

--/ /-----------------------------------------------/ /--

function USS.init(self: USS)
	self.networker = Networker.Server.new(script.Name, self, {
		{
			Handler = self._fetchState,
			Debounce = 0.1,
		},
	})
end

function USS.start(self: USS)
	Observers.observeTag(Tags.UFO, function(ufo)
		local ufoId = ufo:GetAttribute("Id")
		if not ufoId then
			log:warn(`UFO "{ufo:GetFullName()}" missing UFO Id!`)
			return
		end

		local config = UFOConfigs[ufo.Name]
		if not config then
			log:warn(`Missing UFO config of "{ufo.Name}"!`)
			return
		end

		local proxy, realState = self:_createState(ufoId, config)
		self._states[ufoId] = realState
		self._proxies[ufoId] = proxy

		return function()
			self._states[ufoId] = nil
			self._proxies[ufoId] = nil
		end
	end)
end

--/ /-----------------------------------------------/ /--

function USS.getState(self: USS, ufoId: string): UFOState
	return self._proxies[ufoId]
end

--/ /-----------------------------------------------/ /--

function USS._createState(self: USS, ufoId: string, config: UFOConfig): (UFOState, UFOState)
	local function onChanged(realState: UFOState, key: string, value: any)
		self.StateChanged:Fire(ufoId, realState, key, value)

		if isReplicatable(key) then
			self.networker:fireAll("_updateState", ufoId, key, value)
		end
	end

	-- 1. real state
	local realState = createDefaultState(config)
	local realTables = {}

	-- 2. make table proxies and his real state
	for key, value in pairs(realState) do
		if type(value) == "table" then
			local proxy, raw
			proxy, raw = Table.createObservableMap(function()
				onChanged(realState, key, raw)
			end)

			realTables[key] = raw
			realState[key] = proxy
		end
	end

	-- 3. make real state proxy
	local proxy = createObservableState(realState, function(k, v)
		onChanged(realState, k, v)
	end)

	return proxy, realState
end

function USS._fetchState(self: USS, _: Player, ufoId: string): UFOState?
	return self._states[ufoId]
end

return Service(script.Name, USS) :: USS
