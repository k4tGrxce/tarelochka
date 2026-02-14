local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local ActiveReceiptContext = require(StarterPlayer.StarterPlayerScripts.Client.Contexts.ActiveReceiptContext)
local ActiveReceiptsContext = require(StarterPlayer.StarterPlayerScripts.Client.Contexts.ActiveReceiptsContext)
local CraftReceipts = require(ReplicatedStorage.Shared.Configs.CraftReceipts)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local UFOCraftUtils = require(ReplicatedStorage.Shared.Utils.UFOCraftUtils)
local UFOResourceService = require(script.Parent.UFOResourceService)
local UFOStateService = require(script.Parent.UFOStateService)
local UFOUtils = require(ReplicatedStorage.Shared.Utils.UFOUtils)

local URS = {}

type ReceiptState = UFOUtils.ReceiptState

type ReceiptConfig = CraftReceipts.ReceiptConfig

type CraftContext = {
	UfoId: string,
	State: UFOStateService.UFOState,
	ResourceSnapshot: UFOResourceService.ResourceSnapshot,
}

export type URS = typeof(URS) & {}

--/ /-----------------------------------------------/ /--

local function createContext(ufoId: string): CraftContext
	return {
		UfoId = ufoId,
		State = UFOStateService:getState(ufoId),
		ResourceSnapshot = UFOResourceService:getSnapshot(ufoId),
	}
end

local function evaluateCraftEligibility(ctx: CraftContext, receiptId: string, config): boolean
	if UFOCraftUtils.isReceiptLocked(ctx.State, config) then
		return false
	end
	if UFOCraftUtils.isLimitReached(ctx.State, receiptId, config) then
		return false
	end
	if not ctx.ResourceSnapshot:hasAll(config.Resources) then
		return false
	end
	return true
end

local function getRequiredReceiptStatus(ctx: CraftContext, config): { [string]: boolean }
	local requirements = config.Requirements
	if not requirements then
		return {}
	end

	local crafted = ctx.State.CraftedReceipts
	local result: { [string]: boolean } = {}

	for _, receiptName in ipairs(requirements) do
		result[receiptName] = crafted[receiptName] ~= nil
	end

	return result
end

local function getResourceAvailability(ctx: CraftContext, config): { [string]: boolean }
	local result: { [string]: boolean } = {}

	for resourceName, amount in pairs(config.Resources) do
		result[resourceName] = ctx.ResourceSnapshot:has(resourceName, amount)
	end

	return result
end

--/ /-----------------------------------------------/ /--

local function collectReceiptState(ctx: CraftContext, receiptId: string, config: ReceiptConfig): ReceiptState
	return {
		IsUnlocked = not UFOCraftUtils.isReceiptLocked(ctx.State, config),
		IsCraftable = evaluateCraftEligibility(ctx, receiptId, config),
		CraftedCount = ctx.State.CraftedReceipts[receiptId] or 0,
		HasRequiredCrafts = getRequiredReceiptStatus(ctx, config),
		HasRequiredResources = getResourceAvailability(ctx, config),
	}
end

--/ /-----------------------------------------------/ /--

function URS.start(self: URS)
	local function onChanged(ufoId)
		local receiptsCtx = ActiveReceiptsContext:get()
		if receiptsCtx and receiptsCtx.UfoId == ufoId then
			self:setActiveReceiptsOf(ufoId)
		end

		local receiptCtx = ActiveReceiptContext:get()
		if receiptCtx then
			self:selectReceipt(receiptCtx.Id)
		end
	end

	UFOResourceService.Changed:Connect(onChanged)
	UFOStateService.StateChanged:Connect(onChanged)
end

--/ /-----------------------------------------------/ /--

function URS.collectSingleReceiptState(_: URS, ufoId: string, receiptId: string): ReceiptState?
	local config = CraftReceipts[receiptId]
	if not config then
		return nil
	end

	local ctx = createContext(ufoId)
	return collectReceiptState(ctx, receiptId, config)
end

function URS.collectReceiptStates(_: URS, ufoId: string): { [string]: ReceiptState }
	local ctx = createContext(ufoId)
	local states: { [string]: ReceiptState } = {}

	for receiptId, config in pairs(CraftReceipts) do
		states[receiptId] = collectReceiptState(ctx, receiptId, config)
	end

	return states
end

--/ /-----------------------------------------------/ /--

function URS.selectReceipt(_: URS, receiptId: string?)
	if not receiptId then
		ActiveReceiptContext:set()
		return
	end

	local activeReceipts = ActiveReceiptsContext:get()
	if not activeReceipts then
		return
	end

	ActiveReceiptContext:set({
		Id = receiptId,
		State = activeReceipts.States[receiptId],
	})
end

function URS.setActiveReceiptsOf(self: URS, ufoId: string)
	ActiveReceiptsContext:set({
		UfoId = ufoId,
		States = self:collectReceiptStates(ufoId),
	})
end

return Service(script.Name, URS) :: URS
