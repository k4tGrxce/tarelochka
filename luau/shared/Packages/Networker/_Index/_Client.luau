local RunService = game:GetService("RunService")

local Utils = require(script.Parent.Utils)
local _BaseNetworker = require(script.Parent._BaseNetworker)

local CN = setmetatable({}, _BaseNetworker)
CN.__index = CN

export type Client = typeof(CN) & _BaseNetworker.BaseNetworker

function CN.new(tag: string, module: { [any]: any }?, accessMethods: { Utils.Method }?): Client
	if not RunService:IsClient() then
		return error("[🌐 Networker] NetworkClient can only be created on the client!")
	end

	local self = setmetatable({}, CN)
	_BaseNetworker.constructor(self, tag, module, accessMethods)
	task.spawn(function()
		self._event, self._unreliableEvent, self._func = Utils.waitRemotes(tag)
		self:_createAccessLookup()
		self:_connectRemotes()
	end)

	return self
end

--/ /-----------------------------------------------/ /--

function CN._connectRemotes(self: Client)
	table.insert(
		self._conns,
		self._event.OnClientEvent:Connect(function(...: any)
			self:_onEvent(...)
		end)
	)
	table.insert(
		self._conns,
		self._unreliableEvent.OnClientEvent:Connect(function(...: any)
			self:_onEvent(...)
		end)
	)
end

function CN.fire(self: Client, key: string, ...: any)
	self._event:FireServer(key, ...)
end

function CN.fireUnreliable(self: Client, key: string, ...: any)
	self._unreliableEvent:FireServer(key, ...)
end

function CN.fetch(self: Client, key: string, ...: any): ...any
	return self._func:InvokeServer(key, ...)
end

function CN._onEvent(self: Client, key: string, ...: any)
	local method = (self._accessLookup :: any)[key]
	if not method then
		warn(`[🌐 Networker] Event method with "{key}" key not found in tagged "{self.tag}"!`)
		return
	end

	method.Handler(self.module, ...)
end

return table.freeze(CN) :: Client
