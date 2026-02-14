local Table = {}

function Table.getLength(table: { [any]: any }): number
	if not next(table) then
		return 0
	end

	if #table > 0 then
		return #table
	end

	local count = 0
	for _ in pairs(table) do
		count += 1
	end
	return count
end

function Table.shuffle(arr)
	local copy = table.clone(arr)
	for i = #copy, 2, -1 do
		local j = math.random(1, i)
		copy[i], copy[j] = copy[j], copy[i]
	end
	return copy
end

function Table.createSet(arr: { any }): { [any]: true }
	local set = {}
	for _, index in ipairs(arr) do
		set[index] = true
	end
	return set
end

function Table.insert(source: { any }, ...: { any })
	local n = #source
	for i = 1, select("#", ...) do
		local array = select(i, ...)
		if type(array) == "table" then
			for j = 1, #array do
				n += 1
				source[n] = array[j]
			end
		end
	end
end

function Table.createObservableMap(onChanged: (key: any, value: any) -> ()): ({ [any]: any }, { [any]: any })
	local real = {}
	local proxy = {}

	setmetatable(proxy, {
		__index = function(_, key)
			return real[key]
		end,
		__newindex = function(_, key, value)
			real[key] = value
			onChanged(key, value)
		end,
		__pairs = function()
			return real
		end,
		__tostring = function()
			return "{ Observable Map }"
		end,
	})

	return proxy :: any, real :: any
end

return table.freeze(Table)
