local S = {}
S.__index = S

export type CleanupItem = RBXScriptConnection | (() -> ()) | { Destroy: (self: any) -> () } | Instance

export type Scope = typeof(S) & {
	_items: { [number]: () -> () },
}

function S.new(): Scope
	local self = setmetatable({
		_items = table.create(4),
	}, S)

	return self
end

--/ /-----------------------------------------------/ /--

function S.add(self: Scope, item: CleanupItem): CleanupItem
	local t = typeof(item)

	if t == "RBXScriptConnection" then
		table.insert(self._items, function()
			if (item :: RBXScriptConnection).Connected then
				(item :: RBXScriptConnection):Disconnect()
			end
		end)
	elseif t == "function" then
		table.insert(self._items, item :: () -> ())
	elseif (t == "table" or t == "Instance") and typeof((item :: any).Destroy) == "function" then
		table.insert(self._items, function()
			(item :: any):Destroy()
		end)
	else
		error(`[{script.Name}] Unsupported cleanup item: {t}`)
	end

	return item
end

function S.cleanup(self: Scope)
	for i = #self._items, 1, -1 do
		self._items[i]()
	end
	table.clear(self._items)
end

function S.extend(self: Scope, other: Scope)
	self:add(function()
		other:cleanup()
	end)
end

return table.freeze(S) :: Scope
