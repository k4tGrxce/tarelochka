local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local CraftReceipts = require(ReplicatedStorage.Shared.Configs.CraftReceipts)
local PlacementService = require(ServerScriptService.Server.Services.Gameplay.PlacementService)
local UFOConfigs = require(ReplicatedStorage.Shared.Configs.UFOConfigs)
local UFOFuelAccessor = require(ServerScriptService.Server.Services.Domains.UFO.Accessors.UFOFuelAccessor)
local UFOUtils = require(ReplicatedStorage.Shared.Utils.UFOUtils)

type ReceiptConfig = CraftReceipts.ReceiptConfig

type CraftAction = CraftReceipts.CraftAction

type UFOState = UFOUtils.UFOState

type UFOConfig = UFOConfigs.UFOConfig

export type CraftActionData = {
	Player: Player,
	UfoId: string,
	ReceiptId: string,
	UFOConfig: UFOConfig,
	State: UFOState,
	Action: CraftAction,
}

export type HandlerConfig = {
	AppliesTo: (data: CraftActionData) -> boolean,
	Apply: (data: CraftActionData) -> (),
}

local CraftHandlers: { [string]: HandlerConfig } = {
	InstallGear = {
		AppliesTo = function(data)
			return data.Action.Kind == "InstallGear"
		end,

		Apply = function(data)
			if not data.Action.GearType then
				error(`Missing "GearType" in action from "{data.ReceiptId}" receipt!`)
			end
			if not data.Action.GearId then
				error(`Missing "GearId" in action from "{data.ReceiptId}" receipt!`)
			end

			data.State.Gears[data.Action.GearType] = {
				GearId = data.Action.GearId,
			}
		end,
	},

	AddFuel = {
		AppliesTo = function(data)
			return data.Action.Kind == "Fuel"
		end,

		Apply = function(data)
			if not data.Action.FuelValue then
				error(`Missing "FuelValue" in Fuel action from "{data.ReceiptId}" receipt!`)
			end

			UFOFuelAccessor.add(data.State, data.UFOConfig, data.Action.FuelValue)
		end,
	},

	PlaceBuilding = {
		AppliesTo = function(data)
			return data.Action.Kind == "Placement"
		end,

		Apply = function(data)
			if not data.Action.ModelName then
				error(`Missing "ModelName" in Placement action from "{data.ReceiptId}" receipt!`)
			end

			PlacementService:startPlacement(data.Player, data.Action.ModelName)
		end,
	},
}

return table.freeze(CraftHandlers)
