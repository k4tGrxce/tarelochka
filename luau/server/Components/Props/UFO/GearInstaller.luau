local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Effecter = require(ReplicatedStorage.Shared.Modules.Effecter)
local GearConfigs = require(ReplicatedStorage.Shared.Configs.GearConfigs)
local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local Scope = require(ReplicatedStorage.Shared.Packages.Scope)
local Table = require(ReplicatedStorage.Shared.Modules.Table)
local Templater = require(ReplicatedStorage.Shared.Packages.Templater)
local UFOStateService = require(ServerScriptService.Server.Services.Domains.UFO.UFOStateService)
local UFOUtils = require(ReplicatedStorage.Shared.Utils.UFOUtils)

local log = Logger.new(script.Name)
local templater = Templater.new(ReplicatedStorage.Assets.Gears, true)

local GI = {}
GI.__index = GI

type GearState = UFOUtils.GearState

export type GI = typeof(GI) & {
	_scope: Scope.Scope,
	-- [PathKey]: Slot
	_slotAttachments: { [string]: Attachment },
	-- [GearType]: { Slot }
	_installedGears: { [string]: { Attachment } },
	ufo: Model,
	ufoId: string,
}

local ATTACHABLE_CONSTRAINT_NAMES: { [string]: true } = Table.createSet({
	"AlignPosition",
	"AlignOrientation",
	"BallSocketConstraint",
})

--/ /-----------------------------------------------/ /--

local function extractSlotAttachments(parent: Instance?): { [string]: Attachment }
	if not parent then
		return {}
	end

	local slots = {}
	for _, inst in ipairs(parent:GetDescendants()) do
		if inst:IsA("Attachment") then
			local key = `{inst.Parent.Name}.{inst.Name}`
			slots[key] = inst
		end
	end
	return slots
end

--/ /-----------------------------------------------/ /--

local function removePreviousGear(slot: Attachment)
	local previousGear = slot:FindFirstChildOfClass("Model")
	if previousGear then
		previousGear:Destroy()
	end
end

local function pivotGear(model: Model, modelName: string, slot: Attachment)
	model.Name = modelName
	model.Parent = slot
	model:PivotTo(slot.WorldCFrame)
end

--/ /-----------------------------------------------/ /--

function GI.new(ufo: Model, scope: Scope.Scope): GI
	local self = setmetatable({}, GI)
	self._scope = scope
	self._slotAttachments = extractSlotAttachments(ufo.PrimaryPart)
	self._installedGears = {}
	self.ufo = ufo
	self.ufoId = ufo:GetAttribute("Id")
	return self :: GI
end

function GI.onStart(self: GI)
	self._scope:add(UFOStateService.StateChanged:Connect(function(ufoId, _, key, value)
		if ufoId ~= self.ufoId then
			return
		end

		if key == "Gears" then
			self:_updateGears(value)
		end
	end))
end

--/ /-----------------------------------------------/ /--

function GI._updateGears(self: GI, gears: { [string]: GearState })
	for gearType, gearState in gears do
		self:_uninstallGear(gearType)
		self:_installGear(gearType, gearState.GearId)
	end
end

function GI._uninstallGear(self: GI, gearType: string)
	local installedSlots = self._installedGears[gearType]
	if not installedSlots then
		return
	end

	for _, slot in ipairs(installedSlots) do
		removePreviousGear(slot)
	end
	self._installedGears[gearType] = nil
end

function GI._installGear(self: GI, gearType: string, gearId: string)
	local config = GearConfigs[gearId]
	if not config then
		log:warn(`Missing gear config of "{gearId}"!`)
		return
	end

	local installedSlots: { Attachment } = {}
	for _, slotName in ipairs(config.InstallSlots) do
		local slot = self._slotAttachments[slotName]
		if not slot then
			log:warn(`Unknown slot "{slotName}"!`)
			continue
		end

		self:_installToSlot(config.ModelName, slot)
		table.insert(installedSlots, slot)
	end

	self._installedGears[gearType] = installedSlots
end

function GI._installToSlot(self: GI, modelName: string, slot: Attachment)
	local model: Model? = templater:clone(`[{self.ufo.Name}] {modelName}`)
	if not model then
		return
	end

	removePreviousGear(slot)
	pivotGear(model, modelName, slot)

	Effecter.emitAtPosition("GearInstalling", slot.WorldPosition)
	self:_attachConstraints(model, slot)
end

function GI._attachConstraints(self: GI, gear: Model, slot: Attachment)
	if not gear.PrimaryPart then
		return
	end

	for _, inst in ipairs(gear.PrimaryPart:GetDescendants()) do
		if ATTACHABLE_CONSTRAINT_NAMES[inst.ClassName] then
			inst.Attachment1 = slot
			continue
		end
		if inst:IsA("WeldConstraint") then
			inst.Part1 = self.ufo.PrimaryPart
			continue
		end
		if inst:IsA("Motor6D") then
			-- yeah, Part0, because Part1 - main gear model part
			inst.Part0 = self.ufo.PrimaryPart
			inst.C0 = slot.CFrame

			local gearAttach = inst.Parent
			if gearAttach and gearAttach:IsA("Attachment") then
				inst.C1 = gearAttach.CFrame
			end
		end
	end
end

return table.freeze(GI) :: GI
