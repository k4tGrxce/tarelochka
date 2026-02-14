local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CraftHandlers = require(script.Parent.CraftHandlers)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)

local HP = {}

type HandlerConfig = CraftHandlers.HandlerConfig

type SortedHandler = {
	Id: string,
	Priority: number,
	Handler: HandlerConfig,
}

export type CraftActionData = CraftHandlers.CraftActionData

export type HP = typeof(HP) & {
	handlers: { SortedHandler },
}

function HP.init(self: HP)
	self.handlers = {}
end

function HP.start(self: HP)
	for id, handler in pairs(CraftHandlers) do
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

function HP.apply(self: HP, data: CraftActionData)
	for _, entry in ipairs(self.handlers) do
		local handler = entry.Handler
		if handler.AppliesTo(data) then
			handler.Apply(data)
		end
	end
end

return Service(script.Name, HP) :: HP
