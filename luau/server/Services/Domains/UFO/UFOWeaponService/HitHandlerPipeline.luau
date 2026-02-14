local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HitHandlers = require(script.Parent.HitHandlers)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)

local HHP = {}

type SortedHandler = {
	Id: string,
	Priority: number,
	Handler: HitHandler,
}

type HitHandler = HitHandlers.HitHandler

export type HHP = typeof(HHP) & {
	handlers: { SortedHandler },
}

function HHP.init(self: HHP)
	self.handlers = {}
end

function HHP.start(self: HHP)
	for id, handler in pairs(HitHandlers) do
		table.insert(self.handlers, {
			Id = id,
			Handler = handler,
			Priority = handler.Priority or 0,
		})
	end

	table.sort(self.handlers, function(a, b)
		return a.Priority < b.Priority
	end)
end

--/ /-----------------------------------------------/ /--

function HHP.apply(self: HHP, data, config)
	for _, entry in ipairs(self.handlers) do
		local handler = entry.Handler
		if handler.AppliesTo(data) then
			handler.Handle(data, config)
		end
	end
end

return Service(script.Name, HHP) :: HHP
