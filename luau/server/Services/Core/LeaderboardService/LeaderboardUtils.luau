local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")

local Utils = {}
Utils._registeredOrdererStores = {} :: { [string]: true }

local function toKey(sortBy: string): string
	return `Leaderboard_{sortBy}`
end

function Utils.hasStore(sortBy: string): boolean
	return Utils._registeredOrdererStores[toKey(sortBy)]
end

function Utils.registerOrdererStore(sortBy: string): OrderedDataStore?
	local key = toKey(sortBy)
	local ok, store = pcall(function()
		return DataStoreService:GetOrderedDataStore(key)
	end)

	if not ok then
		if not RunService:IsStudio() then
			warn(`[{script.Name}] {store}`)
		end
		return nil
	end

	return store
end

return table.freeze(Utils)
