local Utils = require(script.Parent.Utils)

local BN = {}
BN.__index = BN

export type BaseNetworker = typeof(BN) & {
	_event: RemoteEvent,
	_unreliableEvent: UnreliableRemoteEvent,
	_func: RemoteFunction,
	_conns: { RBXScriptConnection },
	_accessLookup: { [string]: Utils.Method },

	tag: string,
	module: { [any]: any },
	methods: { Utils.Method },
}

--/ /-----------------------------------------------/ /--

function BN.constructor(self: BaseNetworker, tag: string, module: { [any]: any }?, accessMethods: { Utils.Method }?): BaseNetworker
	self.tag = tag
	self.module = module or {}
	self.methods = accessMethods or {}
	self._conns = {}
	self._accessLookup = {}
	return self
end

--/ /-----------------------------------------------/ /--

function BN.destroy(self: BaseNetworker)
	self._event:Destroy()
	self._unreliableEvent:Destroy()
	self._func:Destroy()

	for _, conn in pairs(self._conns) do
		conn:Disconnect()
	end
	table.clear(self._conns)
end

--/ /-----------------------------------------------/ /--

function BN._createAccessLookup(self: BaseNetworker)
	for _, method in ipairs(self.methods) do
		for name, func in pairs(self.module) do
			if method.Handler ~= func then
				continue
			end

			if self._accessLookup[name] then
				error(`[🌐 Networker] Access method already exists: "{name}"!`)
				return
			end
			if typeof(func) ~= "function" then
				error(`[🌐 Networker] Access method must be a function: "{name}"!`)
				return
			end

			self._accessLookup[name] = method
		end
	end
end

return table.freeze(BN)
