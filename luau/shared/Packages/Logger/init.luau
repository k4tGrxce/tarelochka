local L = {}
L.__index = L

type Logger = typeof(L) & {
	_context: string,
	_enabled: boolean,
}

--/ /-----------------------------------------------/ /--

local function parse(context: string, text: string): string
	return `[{context}] {text}`
end

--/ /-----------------------------------------------/ /--

function L.new(context: string?, enabled: boolean?): Logger
	local self = setmetatable({}, L)
	self._enabled = enabled or true
	self._context = context or "Logger"
	return self :: Logger
end

--/ /-----------------------------------------------/ /--

function L.toggle(self: Logger, value: boolean)
	self._enabled = value
end

function L.info(self: Logger, text: string)
	if self._enabled then
		print(parse(self._context, text))
	end
end

function L.warn(self: Logger, text: string, level: number?)
	if self._enabled or (level or 0) >= 3 then
		warn(parse(self._context, text))
	end
end

function L.error(self: Logger, text: string)
	error(parse(self._context, text))
end

return table.freeze(L)
