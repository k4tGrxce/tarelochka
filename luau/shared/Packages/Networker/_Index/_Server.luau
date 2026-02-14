local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Utils = require(script.Parent.Utils)
local _BaseNetworker = require(script.Parent._BaseNetworker)

local SN = setmetatable({}, _BaseNetworker)
SN.__index = SN

type Method = Utils.Method & { Debounce: number? }

export type Server = typeof(SN) & _BaseNetworker.BaseNetworker

--/ /-----------------------------------------------/ /--

local function executeExceptPlayer(exceptPlayer: Player, fn: (player: Player) -> ())
	for _, player in ipairs(Players:GetPlayers()) do
		if player == exceptPlayer then
			continue
		end

		fn(player)
	end
end

--/ /-----------------------------------------------/ /--

function SN.new(tag: string, module: { [any]: any }?, accessMethods: { Method }?): Server
	if not RunService:IsServer() then
		return error("[🌐 Networker] NetworkServer can only be created on the server!")
	end

	local self = setmetatable({}, SN)
	_BaseNetworker.constructor(self, tag, module, accessMethods)
	self._event, self._unreliableEvent, self._func = Utils.createRemotes(tag)

	self:_createAccessLookup()
	self:_connectRemotes()
	return self
end

--/ /-----------------------------------------------/ /--

function SN.fire(self: Server, player: Player, key: string, ...: any)
	self._event:FireClient(player, key, ...)
end

function SN.fireUnreliable(self: Server, player: Player, key: string, ...: any)
	self._unreliableEvent:FireClient(player, key, ...)
end

function SN.fireExcept(self: Server, exceptPlayer: Player, key: string, ...: any)
	local data = { ... }
	executeExceptPlayer(exceptPlayer, function(player)
		self._event:FireClient(player, key, table.unpack(data))
	end)
end

function SN.fireExceptUnreliable(self: Server, exceptPlayer: Player, key: string, ...: any)
	local data = { ... }
	executeExceptPlayer(exceptPlayer, function(player)
		self._unreliableEvent:FireClient(player, key, table.unpack(data))
	end)
end

function SN.fireAll(self: Server, key: string, ...: any)
	local data = { ... }
	for _, player in ipairs(Players:GetPlayers()) do
		self._event:FireClient(player, key, table.unpack(data))
	end
end

function SN.fireAllUnreliable(self: Server, key: string, ...: any)
	local data = { ... }
	for _, player in ipairs(Players:GetPlayers()) do
		self._unreliableEvent:FireClient(player, key, table.unpack(data))
	end
end

--/ /-----------------------------------------------/ /--

function SN._connectRemotes(self: Server)
	table.insert(
		self._conns,
		self._event.OnServerEvent:Connect(function(player: Player, ...: any)
			self:_onEvent(player, ...)
		end)
	)
	table.insert(
		self._conns,
		self._unreliableEvent.OnServerEvent:Connect(function(player: Player, ...: any)
			self:_onEvent(player, ...)
		end)
	)

	self._func.OnServerInvoke = function(player: Player, ...: any)
		return self:_onFetch(player, ...)
	end
end

function SN._onEvent(self: Server, player: Player, key: string, ...: any)
	local method = (self._accessLookup :: any)[key]
	if not method then
		warn(`[🌐 Networker] Event method with "{key}" key not found in tagged "{self.tag}"! [Fired by @{player.Name}!]`)
		return
	end

	if method.Debounce ~= nil and Utils.isDebounced(player, self.tag, key, method.Debounce) then
		return
	end

	method.Handler(self.module, player, ...)
end

function SN._onFetch(self: Server, player: Player, key: string, ...: any): ...any
	local method = (self._accessLookup :: any)[key]
	if not method then
		warn(`[🌐 Networker] Function method with "{key}" key not found in tagged "{self.tag}"! [Invoked by @{player.Name}]`)
		return
	end

	if method.Debounce ~= nil and Utils.isDebounced(player, self.tag, key, method.Debounce) then
		return false, "Debounced"
	end

	return method.Handler(self.module, player, ...)
end

return table.freeze(SN) :: Server
