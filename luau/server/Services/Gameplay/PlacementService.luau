local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local AlertService = require(ServerScriptService.Server.Services.Core.AlertService)
local Creator = require(ReplicatedStorage.Shared.Modules.Creator)
local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local LootService = require(ServerScriptService.Server.Services.Core.LootService)
local Math = require(ReplicatedStorage.Shared.Modules.Math)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local PlacementConfigs = require(ReplicatedStorage.Shared.Configs.PlacementConfigs)
local PlacementUtils = require(ReplicatedStorage.Shared.Utils.Game.PlacementUtils)
local Scanner = require(ReplicatedStorage.Shared.Modules.Scanner)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)
local Templater = require(ReplicatedStorage.Shared.Packages.Templater)
local t = require(ReplicatedStorage.Packages.t)

local log = Logger.new(script.Name)
local templater = Templater.new(ReplicatedStorage.Assets.Buildings, true)

local buldings = workspace.Game.Runtime.Buildings

local PS = {}
PS._activePlacements = {} :: { [Player]: string }

export type PS = typeof(PS) & {
	networker: Networker.Server,
}

local FIND_SUPPORT_PART_RAY_LENGTH = 100

--/ /-----------------------------------------------/ /--

local function findSupportPart(model: Model, targetCFrame: CFrame): BasePart?
	local primary = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
	if not primary then
		return nil
	end

	local origin = targetCFrame.Position + Vector3.new(0, 5, 0)
	local direction = Vector3.new(0, -FIND_SUPPORT_PART_RAY_LENGTH, 0)

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { model }
	params.IgnoreWater = true

	local result = workspace:Raycast(origin, direction, params)
	if not result then
		return nil
	end

	local inst = result.Instance
	if inst and inst:IsA("BasePart") then
		return inst
	end

	return nil
end

local function weldModelToPart(model: Model, support: BasePart)
	local root = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
	if not root then
		return
	end
	model.PrimaryPart = root

	root.Anchored = false
	support.Anchored = false

	Creator.createWeld(root, support)
end

local function setModelAnchored(model: Model, anchored: boolean)
	Scanner.forEachBasePart(model, function(p)
		p.Anchored = anchored
	end)
end

local function dropBlueprintModel(player: Player, model: Model)
	local char = player.Character or player.CharacterAdded:Wait()
	local dropCFrame = Math.getForwardCFrame(char)
	LootService:drop(model, dropCFrame)
end

--/ /-----------------------------------------------/ /--

function PS.init(self: PS)
	self.networker = Networker.Server.new(script.Name, self, {
		{ Handler = self.placeBuilding },
		{ Handler = self.cancelPlacement },
	})
end

function PS.start(self: PS)
	Players.PlayerRemoving:Connect(function(player)
		self:cancelPlacement(player)
	end)
end

--/ /-----------------------------------------------/ /--

function PS.dropBlueprint(_: PS, player: Player, modelName: string)
	local model: Model? = templater:clone(modelName)
	if not model or not model:HasTag(Tags.Placeable) then
		return
	end

	dropBlueprintModel(player, model)
end

function PS.startPlacement(self: PS, player: Player, modelName: string): boolean
	if self._activePlacements[player] then
		AlertService:error(player, "You are already building!")
		return false
	end
	self._activePlacements[player] = modelName

	self.networker:fire(player, "startPlacement", modelName)
	return true
end

function PS.cancelPlacement(self: PS, player: Player)
	local modelName = self._activePlacements[player]
	if not modelName then
		return
	end
	self._activePlacements[player] = nil

	self:dropBlueprint(player, modelName)
end

function PS.placeBuilding(self: PS, player: Player, cframe: CFrame): (boolean, string?)
	local modelName = self._activePlacements[player]
	if not modelName then
		return false, "Placement not started"
	end

	if not t.string(modelName) or not t.CFrame(cframe) then
		return false, "Invalid arguments"
	end

	local placementConfig = PlacementConfigs[modelName]
	if not placementConfig then
		return false, "Internal error"
	end

	local success, why = PlacementUtils.validatePlacement(player, cframe, placementConfig)
	if not success then
		return false, why
	end

	local model: Model? = templater:clone(modelName)
	if not model or not model:HasTag(Tags.Placeable) then
		if model then
			log:warn(`Model "{modelName}" missing "{Tags.Placeable}" tag!`)
		end
		return false, "Internal error"
	end

	local _, modelSize = model:GetBoundingBox()
	local bottomOffset = modelSize * Vector3.new(0, 0.5, 0)
	local targetCFrame = cframe + bottomOffset

	model:RemoveTag(Tags.Placeable)
	model:PivotTo(targetCFrame)
	model.Parent = buldings

	if placementConfig.AttachmentMode == "Anchored" then
		setModelAnchored(model, true)
	elseif placementConfig.AttachmentMode == "WeldToNearestPart" then
		local support = findSupportPart(model, targetCFrame)
		setModelAnchored(model, false)
		weldModelToPart(model, support)
	else
		log:warn(`Unknown placement attachment mode: {placementConfig.AttachmentMode}`)
	end

	self._activePlacements[player] = nil
	AlertService:infoAll(`@{player.Name} builded a {modelName}!`)
	return true
end

return Service(script.Name, PS) :: PS
