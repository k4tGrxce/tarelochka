local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Scanner = require(ReplicatedStorage.Shared.Modules.Scanner)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)

export type InputState = {
	Ascend: boolean,
	Descend: boolean,
	Forward: number, -- -1..1
	Turn: number, -- -1..1
	Boost: boolean,
}

export type GearState = {
	GearId: string,
}

export type ActiveUFOData = {
	Id: string,
	Model: Model,
	Input: InputState,
}

export type UFOState = {
	Fuel: number,
	Stamina: number,

	-- [ReceiptId]: CraftedCount
	CraftedReceipts: { [string]: number },
	-- [GearType]: GearState
	Gears: { [string]: GearState },
}

export type UFOContext = {
	State: UFOState,
	Resources: { [string]: number },
	ReceiptStates: { [string]: ReceiptState },
}

export type ReceiptState = {
	IsUnlocked: boolean,
	IsCraftable: boolean,
	CraftedCount: number,
	HasRequiredCrafts: { [string]: boolean },
	HasRequiredResources: { [string]: boolean },
}

local UU = {}

function UU.findUfoOwner(child: Instance): Model?
	local model = Scanner.getTopCarrier(child)
	if not model or not model:HasTag(Tags.UFO) then
		return nil
	end
	return model
end

function UU.findUfoId(child: Instance): string
	local model = UU.findUfoOwner(child)
	local id = model and model:GetAttribute("Id")
	if model and not id then
		id = HttpService:GenerateGUID(false)
		model:SetAttribute("Id", id)
	end
	return id
end

return table.freeze(UU)
