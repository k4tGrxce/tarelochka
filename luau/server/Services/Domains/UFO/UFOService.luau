local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)

local US = {}
US._ufos = {} :: { [string]: Model }

export type US = typeof(US) & {}

function US.get(self: US, ufoId: string): Model
	return self._ufos[ufoId]
end

function US.getAll(self: US): { [string]: Model }
	return self._ufos
end

--/ /-----------------------------------------------/ /--

function US.registry(self: US, ufoId: string, ufo: Model)
	self._ufos[ufoId] = ufo
end

function US.unregistry(self: US, ufoId: string)
	self._ufos[ufoId] = nil
end

return Service(script.Name, US) :: US
