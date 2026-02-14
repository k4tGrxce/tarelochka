local RunService = game:GetService("RunService")

local Utils = require(script._Index.Utils)
local _Client = require(script._Index._Client)
local _Server = require(script._Index._Server)

type Method = Utils.Method

export type Client = _Client.Client

export type Server = _Server.Server

export type Networker = Client & Server

local N = {}
N.Server = _Server
N.Client = _Client

function N.new(tag: string, module: { [any]: any }?, accessMethods: { Method }?): Networker
	if RunService:IsServer() then
		return _Server.new(tag, module, accessMethods)
	else
		RunService:IsClient()
		return _Client.new(tag, module, accessMethods)
	end
end

return table.freeze(N) :: typeof(N)
