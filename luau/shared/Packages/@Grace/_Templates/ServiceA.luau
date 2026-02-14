-- local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
-- local ServiceUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ServiceUtils)

-- local ServiceA = {}
-- ServiceA.__priority = 1

-- export type ServiceA = typeof(ServiceA) & ServiceUtils.Service & {}

-- function ServiceA.init(self: ServiceA)
-- 	print(`{self.__name} inited`)
-- 	print(tostring(self))
-- end

-- function ServiceA.start(self: ServiceA)
-- 	print(`{self.__name} started`)
-- end

-- return Service(script.Name, ServiceA) :: ServiceA

return {}
