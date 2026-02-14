local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Shared.Packages.Signal)

local services: { [string]: Module } = {}

local _Service = {}
_Service.ServiceAdded = Signal.new() :: Signal.Signal<Module>

type Module = { [any]: any }

export type _Service = typeof(_Service)

function _Service.getServices(): { [string]: Module }
	return services
end

function _Service.createService(key: string, module: Module): Module
	if services[key] then
		warn(`[Service] Service with equal key "{key} already exist!"`)
		return module
	end

	module.__name = module.__name or key
	module.__tostring = module.__tostring or function()
		return key
	end

	services[key] = module
	_Service.ServiceAdded:Fire(module)

	return module
end

return table.freeze(_Service) :: _Service
