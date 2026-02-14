local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CraftReceipts = require(ReplicatedStorage.Shared.Configs.CraftReceipts)
local HandlerPipeline = require(script.HandlerPipeline)
local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)
local UFOConfigs = require(ReplicatedStorage.Shared.Configs.UFOConfigs)
local UFOCraftUtils = require(ReplicatedStorage.Shared.Utils.UFOCraftUtils)
local UFOResourceService = require(script.Parent.UFOResourceService)
local UFOService = require(script.Parent.UFOService)
local UFOStateService = require(script.Parent.UFOStateService)

local log = Logger.new(script.Name)

local UCS = {}
UCS.Crafted = Signal.new() :: Signal.Signal<Player, string, string>
UCS.ExecuteAction = Signal.new() :: Signal.Signal<Player, string, { Kind: string, [any]: any }>

type ReceiptConfig = CraftReceipts.ReceiptConfig

type CraftData = {
	Player: Player,
	UfoId: string,
	ReceiptId: string,
	UFOConfig: UFOConfigs.UFOConfig,
}

export type UCS = typeof(UCS) & {
	networker: Networker.Server,
}

--/ /-----------------------------------------------/ /--

local function isCanCraft(ufoId: string, receiptId: string, config: ReceiptConfig): (boolean, string?)
	local state = UFOStateService:getState(ufoId)
	if UFOCraftUtils.isReceiptLocked(state, config) then
		return false, "Craft is locked!"
	end

	if UFOCraftUtils.isLimitReached(state, receiptId, config) then
		return false, "Craft limit reached!"
	end

	if not UFOResourceService:enoughResources(ufoId, config.Resources) then
		return false, "Not enough resources!"
	end

	return true
end

--/ /-----------------------------------------------/ /--

function UCS.init(self: UCS)
	self.networker = Networker.Server.new(script.Name, self, {
		{
			Handler = self.craft,
			Debounce = 0.05,
		},
	})
end

--/ /-----------------------------------------------/ /--

function UCS.craft(self: UCS, player: Player, ufoId: string, receiptId: string): (boolean, string?)
	local ufo = UFOService:get(ufoId)
	local ufoConfig = ufo and UFOConfigs[ufo.Name]
	if not ufoConfig then
		log:warn(`Missing UFO config of "{ufo and ufo.Name}"!`)
		return false, "Internal error!"
	end

	local receiptConfig = CraftReceipts[receiptId]
	if not receiptConfig then
		log:warn(`Missing receipt config of "{receiptId}"!`)
		return false, "Internal error!"
	end

	local canCraft, why = isCanCraft(ufoId, receiptId, receiptConfig)
	if not canCraft then
		return false, why
	end

	local data: CraftData = {
		Player = player,
		UfoId = ufoId,
		ReceiptId = receiptId,
		UFOConfig = ufoConfig,
	}
	self:_incrementCraftInState(ufoId, receiptId)
	self:_consumeResources(ufoId, receiptConfig.Resources)
	self:_handleActions(receiptConfig, data)
	self:_executeActions(receiptConfig, data)

	return true, "Success"
end

function UCS._incrementCraftInState(_: UCS, ufoId: string, receiptId: string)
	local state = UFOStateService:getState(ufoId)
	local currentCount = state.CraftedReceipts[receiptId] or 0
	state.CraftedReceipts[receiptId] = currentCount + 1
end

function UCS._consumeResources(_: UCS, ufoId: string, resources: { [string]: number })
	UFOResourceService:consumeResources(ufoId, resources)
end

function UCS._handleActions(_: UCS, config: ReceiptConfig, data: CraftData)
	local state = UFOStateService:getState(data.UfoId)
	for _, action in ipairs(config.Actions) do
		HandlerPipeline:apply({
			Player = data.Player,
			UfoId = data.UfoId,
			ReceiptId = data.ReceiptId,
			UFOConfig = data.UFOConfig,
			State = state,
			Action = action,
		})
	end
end

function UCS._executeActions(self: UCS, config: ReceiptConfig, data: CraftData)
	for _, action in ipairs(config.Actions) do
		self.ExecuteAction:Fire(data.Player, data.UfoId, action)
	end
	self.Crafted:Fire(data.Player, data.UfoId, data.ReceiptId)
end

return Service(script.Name, UCS) :: UCS
