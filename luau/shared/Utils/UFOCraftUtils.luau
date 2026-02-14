local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CraftReceipts = require(ReplicatedStorage.Shared.Configs.CraftReceipts)
local UFOUtils = require(script.Parent.UFOUtils)

type UFOState = UFOUtils.UFOState

type ReceiptConfig = CraftReceipts.ReceiptConfig

export type Resources = { [string]: number }

export type ResourceSnapshot = {
	get: (snap: ResourceSnapshot, resource: string) -> number,
	has: (snap: ResourceSnapshot, resource: string, value: number) -> boolean,
	hasAll: (snap: ResourceSnapshot, resources: { [string]: number }) -> boolean,
}

local UCU = {}

function UCU.isReceiptLocked(state: UFOState, config: ReceiptConfig): boolean
	if not config.Requirements then
		return false
	end

	for _, requiredReceiptId in ipairs(config.Requirements) do
		if state.CraftedReceipts[requiredReceiptId] == nil then
			return true
		end
	end

	return false
end

function UCU.isLimitReached(state: UFOState, receiptId: string, config: ReceiptConfig): boolean
	if not config.CraftLimit then
		return false
	end

	local currentCount = state.CraftedReceipts[receiptId] or 0
	return currentCount >= config.CraftLimit
end

function UCU.enoughResources(snap: ResourceSnapshot, resources: Resources): boolean
	for name, value in pairs(resources) do
		if not snap:has(name, value) then
			return false
		end
	end
	return true
end

function UCU.createSnapshot(data: Resources): ResourceSnapshot
	return {
		get = function(_, name)
			return data[name] or 0
		end,
		has = function(snap, name, value)
			return snap:get(name) >= value
		end,
		hasAll = function(snap, resources)
			for k, v in pairs(resources) do
				if not snap:has(k, v) then
					return false
				end
			end
			return true
		end,
	}
end

return table.freeze(UCU)
