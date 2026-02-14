local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")

local Action = require(ReplicatedStorage.Shared.Packages.Action)
local AlertService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Core.AlertService)
local Effecter = require(ReplicatedStorage.Shared.Modules.Effecter)
local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local PanelService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Core.PanelService)
local PlacementConfigs = require(ReplicatedStorage.Shared.Configs.PlacementConfigs)
local PlacementUtils = require(ReplicatedStorage.Shared.Utils.Game.PlacementUtils)
local Raycaster = require(ReplicatedStorage.Shared.Packages.Raycaster)
local Scope = require(ReplicatedStorage.Shared.Packages.Scope)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Templater = require(ReplicatedStorage.Shared.Packages.Templater)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)
local Utils = require(ReplicatedStorage.Shared.Modules.Utils)

local log = Logger.new(script.Name)
local templater = Templater.new(ReplicatedStorage.Assets.Buildings, true)

local player = Players.LocalPlayer
local preview = workspace.Game.Runtime.Preview

local PS = {}

type PlacementConfig = PlacementConfigs.PlacementConfig

type ModelData = {
	ModelName: string,
	ModelSize: Vector3,
	TargetCFrame: CFrame,
	Parts: { BasePart },
	Placeable: { Can: boolean, Why: string? },
}

export type PS = typeof(PS) & {
	_actionsBinded: boolean,
	_rotation: number,
	_previewModel: Model?,
	_previousCFrame: CFrame?,
	_previousCanPlace: boolean,
	_placementConfig: PlacementConfig?,
	_modelData: ModelData?,

	networker: Networker.Client,
	raycaster: Raycaster.Raycaster,
	scope: Scope.Scope,
}

local MAX_DISTANCE = 80
local ROTATION_DEGREES = 45

local PLACE_ACTION_NAME = "Place"
local PLACE_ACTION_KEYCODE = Enum.UserInputType.MouseButton1
local PLACE_ACTION_GAMEPAD = Enum.KeyCode.ButtonX

local ROTATE_ACTION_NAME = "Rotate"
local ROTATE_ACTION_KEYCODE = Enum.KeyCode.R
local ROTATE_ACTION_GAMEPAD = Enum.KeyCode.ButtonA

local CANCEL_ACTION_NAME = "Cancel"
local CANCEL_ACTION_KEYCODE = Enum.KeyCode.Q
local CANCEL_ACTION_GAMEPAD = Enum.KeyCode.ButtonB

local RAYCAST_PARAMS = RaycastParams.new()
RAYCAST_PARAMS.CollisionGroup = "RaycastPlacement"
RAYCAST_PARAMS.RespectCanCollide = true
RAYCAST_PARAMS.IgnoreWater = true

local PHATOM_MODEL_PARAMS = {
	Transparency = 0.5,
	Material = Enum.Material.SmoothPlastic,
	Anchored = true,
	CanCollide = false,
	CanQuery = false,
	CanTouch = false,
}
local PHATOM_MODEL_COLOR = {
	CanPlace = Color3.fromRGB(0, 140, 255),
	NotPlace = Color3.fromRGB(255, 0, 0),
}

--/ /-----------------------------------------------/ /--

local function applyPhantomParams(part: BasePart)
	for param, value in pairs(PHATOM_MODEL_PARAMS) do
		if part[param] ~= nil and typeof(part[param]) == typeof(value) then
			part[param] = value
		end
	end
end

local function updatePhatomModel(modelData: ModelData)
	local canPlace = modelData.Placeable.Can
	local color = canPlace and PHATOM_MODEL_COLOR.CanPlace or PHATOM_MODEL_COLOR.NotPlace
	for _, part in ipairs(modelData.Parts) do
		Tween.tween(part, { Color = color }, { time = 0.1 })
	end
end

local function makePhantomModel(parts: { BasePart })
	for _, part in ipairs(parts) do
		applyPhantomParams(part)
	end
end

local function clonePreviewModel(modelName: string): Model?
	local model: Model? = templater:clone(modelName)
	if not model then
		return
	end

	model.Parent = preview
	return model
end

--/ /-----------------------------------------------/ /--

function PS.init(self: PS)
	self._actionsBinded = false
	self._rotation = 0
	self._previewModel = nil
	self._previousCanPlace = false
	self._placementConfig = nil
	self._modelData = nil

	self.networker = Networker.Client.new(script.Name, self, {
		{ Handler = self.startPlacement },
	})
	self.raycaster = Raycaster.new(RAYCAST_PARAMS)
	self.scope = Scope.new()
end

--/ /-----------------------------------------------/ /--

function PS.startPlacement(self: PS, modelName: string)
	PanelService:hideAll()
	self:stopPlacement()

	local previewModel = clonePreviewModel(modelName)
	if not previewModel then
		return
	end

	local _, modelSize = previewModel:GetBoundingBox()
	local modelData: ModelData = {
		ModelName = modelName,
		ModelSize = modelSize,
		Parts = Utils.extractBaseParts(previewModel, false),
		TargetCFrame = CFrame.identity,
		Placeable = { Can = false },
	}

	local placementConfig = PlacementConfigs[modelName]
	if not placementConfig then
		log:warn(`Missing placement config of: {modelName}`)
		return
	end

	self._previewModel = previewModel
	self._placementConfig = placementConfig
	self._modelData = modelData
	self.scope:add(previewModel)

	makePhantomModel(modelData.Parts)
	self:_updateRaycastParams()
	self:_bindUpdating()
	self:_bindActions()
end

function PS.stopPlacement(self: PS)
	self:_unbindActions()
	self.scope:cleanup()
	self._rotation = 0
	self._placementConfig = nil
	self._previewModel = nil
	self._modelData = nil
end

function PS.cancelPlacement(self: PS)
	self:stopPlacement()
	self.networker:fire("cancelPlacement")
end

function PS.placeBuilding(self: PS)
	local data = self._modelData
	if not data then
		return
	end

	if not data.Placeable.Can then
		AlertService:warn(data.Placeable.Why)
		log:warn(data.Placeable.Why)
		return
	end

	local ok, why = self.networker:fetch("placeBuilding", data.TargetCFrame)
	if not ok then
		if why ~= nil then
			AlertService:error(why)
		end
		return
	end

	Effecter.emitAtCFrame("GearInstalling", data.TargetCFrame)
	self:stopPlacement()
end

--/ /-----------------------------------------------/ /--

function PS._bindUpdating(self: PS)
	self.scope:add(RunService.RenderStepped:Connect(function()
		self:_updateModelData()
		self:_updatePreviewModel()
	end))
end

function PS._updateModelData(self: PS)
	local data, previewModel, placementConfig = self._modelData, self._previewModel, self._placementConfig
	if not data or not previewModel or not placementConfig then
		return
	end

	local result = self.raycaster:performRaycast(MAX_DISTANCE)
	if not result or not result.Position then
		return
	end

	local bottomOffset = data.ModelSize * Vector3.new(0, 0.5, 0)
	local rotation = CFrame.Angles(0, math.rad(self._rotation), 0)

	local rowCFrame = CFrame.new(result.Position) * rotation
	local targetCFrame = rowCFrame + bottomOffset
	data.TargetCFrame = rowCFrame

	local success, why = PlacementUtils.validatePlacement(player, rowCFrame, placementConfig)
	data.Placeable.Can = success
	data.Placeable.Why = why

	local previousCFrame = previewModel:GetPivot()
	local lerpedCFrame = previousCFrame:Lerp(targetCFrame, 0.4)
	previewModel:PivotTo(lerpedCFrame)
end

function PS._updatePreviewModel(self: PS)
	local data, previewModel = self._modelData, self._previewModel
	if not data or not previewModel then
		return
	end

	if self._previousCanPlace == data.Placeable.Can then
		return
	end
	self._previousCanPlace = data.Placeable.Can

	updatePhatomModel(data)
end

--/ /-----------------------------------------------/ /--

function PS._bindActions(self: PS)
	if self._actionsBinded then
		return
	end
	self._actionsBinded = true

	Action:bind(PLACE_ACTION_NAME, function()
		self:placeBuilding()
	end, PLACE_ACTION_KEYCODE, PLACE_ACTION_GAMEPAD)

	Action:bind(ROTATE_ACTION_NAME, function()
		self._rotation = (self._rotation + ROTATION_DEGREES) % 360
	end, ROTATE_ACTION_KEYCODE, ROTATE_ACTION_GAMEPAD)

	Action:bind(CANCEL_ACTION_NAME, function()
		self:cancelPlacement()
	end, CANCEL_ACTION_KEYCODE, CANCEL_ACTION_GAMEPAD)
end

function PS._unbindActions(self: PS)
	if not self._actionsBinded then
		return
	end
	self._actionsBinded = false

	Action:unbind(PLACE_ACTION_NAME)
	Action:unbind(ROTATE_ACTION_NAME)
	Action:unbind(CANCEL_ACTION_NAME)
end

--/ /-----------------------------------------------/ /--

function PS._updateRaycastParams(self: PS)
	RAYCAST_PARAMS.FilterType = Enum.RaycastFilterType.Exclude
	RAYCAST_PARAMS.FilterDescendantsInstances = { self._previewModel, player.Character }
	self.raycaster:updateParams(RAYCAST_PARAMS)
end

return Service(script.Name, PS) :: PS
